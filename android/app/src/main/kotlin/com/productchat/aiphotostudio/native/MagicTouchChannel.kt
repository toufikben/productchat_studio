package com.productchat.aiphotostudio.native

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.util.Log
import com.google.ai.edge.litert.Accelerator
import com.google.ai.edge.litert.CompiledModel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayInputStream
import java.io.File
import java.io.FileOutputStream
import java.util.zip.Inflater
import java.util.zip.InflaterInputStream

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

        // The .task bundle is not a plain zip, in two measured ways:
        //  1. It starts with two zero bytes before the first local-file-header
        //     signature (00 00 50 4B 03 04...). ZipFile rejects the prefix
        //     outright on current Android ("Entry at offset zero has invalid
        //     LFH signature 4b500000", physical-device logcat).
        //  2. ZipInputStream then stops after the first entry on this bundle
        //     (reproduced on desktop JDK 17: sequential LFH iteration ends
        //     after the 2.27MB stored decoder entry; the encoder entry is
        //     never yielded). Older libcore tolerated both quirks, which is
        //     why this worked on the API 34 emulator and failed on the phone.
        // So: parse local file headers by hand. Entries are walked in order
        // from the first LFH signature; stored data is copied, deflated data
        // is inflated raw. The bundle is 30MB, so reading it whole is fine.
        val bytes = bundle.readBytes()
        fun u16(off: Int) = (bytes[off].toInt() and 0xFF) or ((bytes[off + 1].toInt() and 0xFF) shl 8)
        fun u32(off: Int) = u16(off).toLong() or (u16(off + 2).toLong() shl 16)

        var pos = -1
        var i = 0
        val scanLimit = minOf(bytes.size - 4, 64 * 1024)
        while (i < scanLimit) {
            if (bytes[i] == 0x50.toByte() && bytes[i + 1] == 0x4B.toByte() &&
                bytes[i + 2] == 0x03.toByte() && bytes[i + 3] == 0x04.toByte()
            ) {
                // plain zip files start at 0; bundles are offset by a prefix.
                pos = i
                break
            }
            i++
        }
        check(pos >= 0) { "no zip local-file-header in the first 64KB of ${bundle.name}" }

        while (pos + 30 <= bytes.size &&
            bytes[pos] == 0x50.toByte() && bytes[pos + 1] == 0x4B.toByte() &&
            bytes[pos + 2] == 0x03.toByte() && bytes[pos + 3] == 0x04.toByte()
        ) {
            val method = u16(pos + 8)
            val compSize = u32(pos + 18)
            val nameLen = u16(pos + 26)
            val extraLen = u16(pos + 28)
            val nameStart = pos + 30
            val dataStart = nameStart + nameLen + extraLen
            val name = String(bytes, nameStart, nameLen, Charsets.UTF_8)
            check(dataStart + compSize <= bytes.size) { "entry $name overruns the bundle" }
            if (name == entry) {
                FileOutputStream(target).use { out ->
                    val slice = ByteArrayInputStream(bytes, dataStart, compSize.toInt())
                    when (method) {
                        0 -> slice.copyTo(out)
                        8 -> InflaterInputStream(slice, Inflater(true)).use { it.copyTo(out) }
                        else -> throw IllegalStateException("unsupported zip method $method for $entry")
                    }
                }
                return target
            }
            // Entries are not back-to-back: measured layout has two zero
            // bytes before every local header (first at offset 2, encoder
            // at 2268078 while decoder data ends at 2268076). Resync by
            // scanning for the next signature and validating the header
            // there (sane name length, in-bounds data) before trusting it.
            var next = dataStart + compSize.toInt()
            var found = -1
            while (next + 30 <= bytes.size) {
                if (bytes[next] == 0x50.toByte() && bytes[next + 1] == 0x4B.toByte() &&
                    bytes[next + 2] == 0x03.toByte() && bytes[next + 3] == 0x04.toByte()) {
                    val nLen = u16(next + 26)
                    val eLen = u16(next + 28)
                    val nComp = u32(next + 18)
                    val nMethod = u16(next + 8)
                    if (nLen in 1..512 && (nMethod == 0 || nMethod == 8) &&
                        next + 30L + nLen + eLen + nComp <= bytes.size) {
                        found = next
                        break
                    }
                }
                next++
            }
            if (found < 0) break
            pos = found
        }
        throw IllegalStateException("$entry missing from the bundle")
    }

    private fun post(block: () -> Unit) {
        android.os.Handler(android.os.Looper.getMainLooper()).post(block)
    }
}
