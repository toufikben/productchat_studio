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
import java.util.zip.ZipFile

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
 * The MediaPipe reference clips the image to 0..1 and places the click inside a
 * separate point tensor. This export has no such tensor: the click travels in
 * the **red channel** of the image itself, and the image is otherwise untouched
 * in green and blue. That was established by experiment rather than read from a
 * card - a gaussian blob written into R selects the blob, the same blob in B
 * (where the blue values are high) selects almost the whole frame, and zeroing
 * the channel selects by brightness. So R is where the click goes.
 *
 * The click is feathered rather than a single pixel: a hard point is outside the
 * model's training distribution and produces a ragged mask edge.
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
                val sr = (radius / decoded.width) * EDGE

                val imageFloats = clipWithClick(resized, sx, sy, sr)

                // Stage one. Input and output buffers are created positionally:
                // LiteRT exposes no tensor names here.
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

                // Stage two: image first, then the five feature maps in order.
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
                        inputs[0].writeFloat(imageFloats)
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
     * Input tensor with the click added to the red channel.
     *
     * MediaPipe's preprocessing here is a plain clip to 0..1 - no mean, no std -
     * so the array is built in NHWC order with the blob added to R only.
     */
    private fun clipWithClick(
        bmp: Bitmap,
        cx: Double,
        cy: Double,
        sigma: Double,
    ): FloatArray {
        val pixels = IntArray(EDGE * EDGE)
        bmp.getPixels(pixels, 0, EDGE, 0, 0, EDGE, EDGE)

        val s2 = 2.0 * sigma * sigma
        val out = FloatArray(EDGE * EDGE * 3)
        for (i in pixels.indices) {
            val p = pixels[i]
            val y = i / EDGE
            val x = i % EDGE

            val g = ((p shr 8) and 0xFF) / 255.0
            val b = (p and 0xFF) / 255.0

            val dx = x - cx
            val dy = y - cy
            val click = if (s2 <= 0.0) 0.0 else Math.exp(-(dx * dx + dy * dy) / s2)
            // Saturating add rather than assignment: the tap should attract the
            // mask more strongly than the surrounding colour, but replacing R
            // outright would also erase the red content the encoder sees.
            val r = (((p shr 16) and 0xFF) / 255.0 + click).coerceAtMost(1.0)

            out[i * 3] = r.toFloat()
            out[i * 3 + 1] = g.toFloat()
            out[i * 3 + 2] = b.toFloat()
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

        ZipFile(bundle).use { zip ->
            val found = zip.getEntry(entry)
                ?: throw IllegalStateException("$entry missing from the bundle")
            zip.getInputStream(found).use { input ->
                FileOutputStream(target).use { out -> input.copyTo(out) }
            }
        }
        return target
    }

    private fun post(block: () -> Unit) {
        android.os.Handler(android.os.Looper.getMainLooper()).post(block)
    }
}
