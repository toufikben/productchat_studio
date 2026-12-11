package com.productchat.studio.native

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.util.Log
import com.google.ai.edge.litert.Accelerator
import com.google.ai.edge.litert.CompiledModel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.util.zip.ZipInputStream

/**
 * Magic Touch interactive segmentation - the "tap the product" cut-out.
 *
 * ## Why this is not LitertChannel
 *
 * Every other model in this app is a single `.tflite` graph that
 * `CompiledModel.create` can compile directly. Magic Touch is a MediaPipe
 * `.task` bundle, which is a zip holding **two** graphs that must run in
 * sequence:
 *
 *   encoder: [1,768,768,3] -> five feature maps
 *                         [1,384,384,16]  [1,192,192,24]  [1,96,96,40]
 *                         [1,48,48,80]    [1,24,24,192]
 *   decoder: [1,768,768,3] + those five maps -> [1,768,768,1] mask
 *
 * `CompiledModel` takes one model file and runs it. It cannot unzip, and it
 * cannot carry five intermediate tensors from one compilation into another, so
 * the two stages are driven from here and the Dart side receives a finished
 * mask. LiteRT addresses tensors positionally - there is no name lookup on the
 * Dart side and `getInputTensorType` is the only name-based call - so the
 * buffers are created in declaration order and the bundle's own order is what
 * makes that safe. The order was confirmed against the shipped graphs with the
 * interpreter before this file was written, not assumed from the metadata.
 *
 * Until this existed the artifact was downloaded, counted in the pack size and
 * advertised under `tapToSelect`, and the load failed every time because
 * `CompiledModel.create` was handed a zip.
 *
 * ## How the tap is delivered
 *
 * The decoder's first input is **not the image**. It is a prompt canvas: a
 * black 768x768 RGB image where the channels encode the strokes, and the
 * encoder's five feature maps carry the picture. Feeding the photo into that
 * slot - the obvious reading of a `[1,768,768,3]` tensor sitting next to five
 * feature maps - produces a mask that covers most of the frame no matter where
 * the user tapped, because the model is being asked to segment an image it
 * never saw.
 *
 * The channel roles were measured, not assumed:
 *
 *   R = positive stroke   a disc here selects the object under it
 *   G = negative stroke   a disc here removes that region from the selection
 *   B = lasso             not used by this app
 *
 * With an all-black canvas the mask comes back all zero, which is the control
 * that proves the canvas is the prompt and not the picture: a photo would never
 * yield an empty mask.
 *
 * The image itself goes to the encoder only, normalised to -1..1 as the model
 * card specifies.
 */
class MagicTouchChannel : MethodChannel.MethodCallHandler {

    companion object {
        const val CHANNEL = "com.productchat/magictouch"

        private const val TAG = "MagicTouchChannel"

        /** The graphs' fixed input edge, from the shipped bundle. */
        private const val EDGE = 768

        private const val ENCODER = "interactive_segmentation_encoder.int8.tflite"
        private const val DECODER = "interactive_segmentation_decoder.int8.tflite"

        /** Encoder output sizes, in the bundle's own declaration order. */
        private val FEATURE_FLOATS = intArrayOf(
            384 * 384 * 16,
            192 * 192 * 24,
            96 * 96 * 40,
            48 * 48 * 80,
            24 * 24 * 192,
        )
    }

    private class Session(
        val encoder: CompiledModel,
        val decoder: CompiledModel,
    ) {
        fun close() {
            try {
                encoder.close()
            } catch (_: Throwable) {
            }
            try {
                decoder.close()
            } catch (_: Throwable) {
            }
        }
    }

    private val lock = Any()
    private var session: Session? = null

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "loadModel" -> handleLoad(call, result)
            "segment" -> handleSegment(call, result)
            "unloadModel" -> handleUnload(result)
            "isLoaded" -> synchronized(lock) { result.success(session != null) }
            else -> result.notImplemented()
        }
    }

    /**
     * Unpacks the bundle and compiles both stages.
     *
     * The graphs are extracted to the app's files directory rather than compiled
     * from inside the zip: `CompiledModel.create` wants a real file and maps it,
     * and the zip entries are deflated.
     */
    private fun handleLoad(call: MethodCall, result: MethodChannel.Result) {
        val path = call.argument<String>("path")
        if (path.isNullOrBlank()) {
            result.error("INVALID_ARGS", "path is required", null)
            return
        }
        val bundle = File(path)
        if (!bundle.exists() || bundle.length() <= 0L) {
            result.error("FILE_NOT_FOUND", "Model bundle does not exist", null)
            return
        }

        val workDir = File(bundle.parentFile, "magictouch").apply { mkdirs() }

        Thread {
            try {
                val encoderFile = unzip(bundle, ENCODER, workDir)
                val decoderFile = unzip(bundle, DECODER, workDir)

                // CPU, not GPU: this is two int8 graphs of 28MB and 2MB, and the
                // only accelerator that has been verified to accept a two-stage
                // hand-off through Dart-side buffers is the CPU one. A GPU
                // delegate would need both graphs to share a device allocation
                // arena, which is not something this call can promise.
                val options = CompiledModel.Options(Accelerator.CPU)
                val encoder = CompiledModel.create(encoderFile.absolutePath, options)
                val decoder = CompiledModel.create(decoderFile.absolutePath, options)

                synchronized(lock) {
                    session?.close()
                    session = Session(encoder, decoder)
                }

                post { result.success(mapOf("ok" to true, "edge" to EDGE)) }
            } catch (t: Throwable) {
                Log.e(TAG, "load failed", t)
                post { result.error("LOAD_ERROR", t.message ?: "load failed", null) }
            }
        }.start()
    }

    /**
     * Segments the object under a tap.
     *
     * Arguments: `path` (source image), `x` and `y` (tap in source pixels),
     * `radius` (tap radius in source pixels), `output` (where to write the mask
     * PNG).
     *
     * Returns the output path and the coverage fraction. The fraction matters:
     * a tap that selects the entire frame usually means the user missed the
     * product, and telling them "that selected 99% of the picture" is a far more
     * useful answer than a cut-out that looks unchanged.
     */
    private fun handleSegment(call: MethodCall, result: MethodChannel.Result) {
        val path = call.argument<String>("path")
        val px = call.argument<Double>("x")
        val py = call.argument<Double>("y")
        val radius = call.argument<Double>("radius") ?: 24.0
        val output = call.argument<String>("output")

        val current = synchronized(lock) { session }
        if (current == null) {
            result.error("MODEL_NOT_LOADED", "Load the model first", null)
            return
        }
        if (path.isNullOrBlank() || px == null || py == null || output.isNullOrBlank()) {
            result.error("INVALID_ARGS", "path, x, y and output are required", null)
            return
        }

        Thread {
            var source: Bitmap? = null
            var scaled: Bitmap? = null
            try {
                val decoded = BitmapFactory.decodeFile(path)
                if (decoded == null) {
                    post { result.error("DECODE_FAIL", "Cannot decode image", null) }
                    return@Thread
                }
                source = decoded

                val resized = Bitmap.createScaledBitmap(decoded, EDGE, EDGE, true)
                if (resized !== decoded) scaled = resized

                // Both axes are rescaled separately rather than through one
                // factor: a portrait photo squashed to a square would otherwise
                // put the tap in the wrong place vertically.
                val sx = (px / decoded.width) * EDGE
                val sy = (py / decoded.height) * EDGE
                // The canvas is square while the photo need not be, so there is
                // no single radius that is correct on both axes. The mean keeps
                // the stroke round in canvas space and close enough to round in
                // the photo's - a stroke sized off one axis alone comes out
                // visibly oval on the other.
                val sr = (radius * (EDGE / decoded.width + EDGE / decoded.height) / 2.0)

                val imageFloats = normaliseImage(resized)
                val promptFloats = strokeCanvas(sx, sy, sr)

                // Stage one - the image, and only the image. Input and output
                // buffers are created positionally: LiteRT exposes no tensor
                // names here.
                val featureParts = FloatArray(FEATURE_FLOATS.sum())
                current.encoder.createInputBuffers().let { inputs ->
                    val outputs = current.encoder.createOutputBuffers()
                    try {
                        inputs[0].writeFloat(imageFloats)
                        current.encoder.run(inputs, outputs)
                        var at = 0
                        for (i in outputs.indices) {
                            val part = outputs[i].readFloat()
                            val want = FEATURE_FLOATS[i]
                            val take = minOf(want, part.size)
                            System.arraycopy(part, 0, featureParts, at, take)
                            at += want
                        }
                    } finally {
                        inputs.forEach { it.close() }
                        outputs.forEach { it.close() }
                    }
                }

                // Stage two: the prompt canvas first, then the five feature
                // maps in order.
                var coverage = 0.0
                val mask = FloatArray(EDGE * EDGE)
                current.decoder.createInputBuffers().let { inputs ->
                    val outputs = current.decoder.createOutputBuffers()
                    try {
                        if (inputs.size < 6) {
                            throw IllegalStateException(
                                "decoder has ${inputs.size} inputs, expected 6",
                            )
                        }
                        inputs[0].writeFloat(promptFloats)
                        var at = 0
                        for (i in 1..5) {
                            val n = FEATURE_FLOATS[i - 1]
                            inputs[i].writeFloat(
                                featureParts.copyOfRange(at, at + n),
                            )
                            at += n
                        }

                        current.decoder.run(inputs, outputs)

                        val raw = outputs[0].readFloat()
                        val take = minOf(raw.size, mask.size)
                        System.arraycopy(raw, 0, mask, 0, take)

                        var on = 0
                        for (v in mask) if (v > 0.5f) on++
                        coverage = on.toDouble() / mask.size
                    } finally {
                        inputs.forEach { it.close() }
                        outputs.forEach { it.close() }
                    }
                }

                writeMask(mask, output)

                post {
                    result.success(
                        mapOf(
                            "ok" to true,
                            "outputPath" to output,
                            "coverage" to coverage,
                        ),
                    )
                }
            } catch (t: Throwable) {
                Log.e(TAG, "segment failed", t)
                post { result.error("INFERENCE_ERROR", t.message ?: "segment failed", null) }
            } finally {
                if (scaled != null && scaled !== source) scaled.recycle()
                source?.recycle()
            }
        }.start()
    }

    private fun handleUnload(result: MethodChannel.Result) {
        Thread {
            synchronized(lock) {
                session?.close()
                session = null
            }
            post { result.success(true) }
        }.start()
    }

    /**
     * The encoder's input: the photo, normalised to -1..1, NHWC.
     *
     * No mean or std beyond that - the model card gives `[-1, 768, 768, 3]` and
     * nothing else, and adding ImageNet normalisation on top shifts every
     * channel and degrades the mask.
     */
    private fun normaliseImage(bmp: Bitmap): FloatArray {
        val pixels = IntArray(EDGE * EDGE)
        bmp.getPixels(pixels, 0, EDGE, 0, 0, EDGE, EDGE)

        val out = FloatArray(EDGE * EDGE * 3)
        for (i in pixels.indices) {
            val p = pixels[i]
            out[i * 3] = (((p shr 16) and 0xFF) / 127.5 - 1.0).toFloat()
            out[i * 3 + 1] = (((p shr 8) and 0xFF) / 127.5 - 1.0).toFloat()
            out[i * 3 + 2] = ((p and 0xFF) / 127.5 - 1.0).toFloat()
        }
        return out
    }

    /**
     * The decoder's prompt: a black canvas with the tap drawn into red.
     *
     * An empty canvas is a legitimate prompt - it returns an empty mask, which
     * is the right answer to "nothing was selected" and the reason the coverage
     * check downstream is meaningful.
     */
    private fun strokeCanvas(cx: Double, cy: Double, r: Double): FloatArray {
        val out = FloatArray(EDGE * EDGE * 3)
        val radius = r.coerceAtLeast(1.0)
        val r2 = radius * radius

        val x0 = (cx - radius).toInt().coerceAtLeast(0)
        val x1 = (cx + radius).toInt().coerceAtMost(EDGE - 1)
        val y0 = (cy - radius).toInt().coerceAtLeast(0)
        val y1 = (cy + radius).toInt().coerceAtMost(EDGE - 1)

        for (y in y0..y1) {
            for (x in x0..x1) {
                val dx = x - cx
                val dy = y - cy
                // A disc, not a gaussian. The reference draws a filled circle
                // for a tap and a line for a drag; a soft falloff is the shape
                // the model was not trained on, and it under-selects.
                if (dx * dx + dy * dy <= r2) {
                    out[(y * EDGE + x) * 3] = 1f
                }
            }
        }
        return out
    }

    /** Writes the mask as a greyscale PNG, readable like any other matte. */
    private fun writeMask(raw: FloatArray, outputPath: String) {
        val bmp = Bitmap.createBitmap(EDGE, EDGE, Bitmap.Config.ARGB_8888)
        val argb = IntArray(EDGE * EDGE)
        for (i in argb.indices) {
            val v = (raw[i].coerceIn(0f, 1f) * 255f).toInt()
            argb[i] = (0xFF shl 24) or (v shl 16) or (v shl 8) or v
        }
        bmp.setPixels(argb, 0, EDGE, 0, 0, EDGE, EDGE)

        val file = File(outputPath)
        file.parentFile?.mkdirs()
        FileOutputStream(file).use { bmp.compress(Bitmap.CompressFormat.PNG, 100, it) }
        bmp.recycle()
    }

    private fun unzip(bundle: File, entry: String, into: File): File {
        val target = File(into, entry)
        // The bundle is immutable, so a graph extracted by a previous load is
        // still valid. Re-extracting 28MB on every load would add a second to
        // each session for nothing.
        if (target.exists() && target.length() > 0) return target

        // The .task bundle is not a plain zip: it starts with two zero bytes
        // before the first local-file-header signature (measured on the
        // shipped artifact: 00 00 50 4B 03 04...). ZipFile rejects that
        // prefix outright on current Android ("Entry at offset zero has
        // invalid LFH signature 4b500000", physical-device logcat) while
        // older libcore tolerated it via the end-of-central-directory search
        // - which is why this worked on the API 34 emulator and failed on
        // the phone. Scan to the first LFH signature and stream from there.
        bundle.inputStream().use { raw ->
            val header = ByteArray(4)
            var matched = false
            var prev = -1
            var b: Int
            var scanned = 0L
            val limit = 64L * 1024
            while (raw.read().also { b = it } != -1 && scanned <= limit) {
                scanned++
                if (prev == 0x50 && b == 0x4B) {
                    val n1 = raw.read()
                    val n2 = raw.read()
                    if (n1 == 0x03 && n2 == 0x04) {
                        matched = true
                        header[0] = 0x50; header[1] = 0x4B
                        header[2] = 0x03; header[3] = 0x04
                        break
                    }
                }
                prev = b
            }
            check(matched) { "no zip local-file-header in the first 64KB of ${bundle.name}" }
            val joined = java.io.SequenceInputStream(
                java.io.ByteArrayInputStream(header), raw
            )
            ZipInputStream(joined).use { zip ->
                var found = false
                var e = zip.nextEntry
                while (e != null) {
                    if (e.name == entry) {
                        FileOutputStream(target).use { out -> zip.copyTo(out) }
                        found = true
                        break
                    }
                    e = zip.nextEntry
                }
                check(found) { "$entry missing from the bundle" }
            }
        }
        return target
    }

    private fun post(block: () -> Unit) {
        android.os.Handler(android.os.Looper.getMainLooper()).post(block)
    }
}
