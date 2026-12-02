package com.productchat.studio.native

import ai.onnxruntime.*
import com.productchat.studio.native.PatchMatchRemover
import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Paint
import android.util.Log
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.FileOutputStream
import java.nio.FloatBuffer
import kotlin.math.max
import kotlin.math.min

/**
 * SeikaChannel — native bridge for the fast PatchMatch cut-out and Real-ESRGAN
 * upscaling.
 *
 * Inpainting no longer lives here. LaMa was retired twice over: its Places2
 * provenance is unresolved for commercial distribution, and MI-GAN does the
 * same job at 16.3MB instead of 107.8MB under an MIT licence. Keeping a second
 * inpaint implementation behind a dead `loadModel("lama")` branch meant two
 * different results for the same mask depending on which screen asked.
 */
class SeikaChannel(private val context: Context) : MethodChannel.MethodCallHandler {

    companion object {
        const val CHANNEL = "com.productchat/seika"
        private const val ESRGAN_MAX_DIM = 1024
        private const val TAG = "SeikaChannel"
    }

    private var esrganSession: OrtSession? = null
    private val env: OrtEnvironment by lazy(LazyThreadSafetyMode.SYNCHRONIZED) {
        OrtEnvironment.getEnvironment()
    }
    private val lock = Any()

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "removeBg"    -> handleRemoveBg(call, result)
            "upscale"     -> handleUpscale(call, result)
            "loadModel"   -> handleLoadModel(call, result)
            "unloadModel" -> handleUnload(result)
            "isLoaded"    -> synchronized(lock) {
                result.success(esrganSession != null)
            }
            else -> result.notImplemented()
        }
    }

    private fun handleRemoveBg(call: MethodCall, result: MethodChannel.Result) {
        val path = call.argument<String>("path")
        val quality = call.argument<String>("quality") ?: "fast"

        if (path.isNullOrBlank()) {
            result.error("INVALID_ARGS", "path is required", null)
            return
        }

        val inputFile = java.io.File(path)
        if (!inputFile.exists() || inputFile.length() <= 0L) {
            result.error("FILE_NOT_FOUND", "Input image does not exist", null)
            return
        }

        // Seika handles the fast PatchMatch bridge and Real-ESRGAN only.
        // Balanced/Best background removal is owned by BiRefNetChannel.
        if (quality == "balanced" || quality == "best") {
            result.error(
                "MODEL_NOT_READY",
                "BiRefNet is required for balanced/best background removal.",
                null
            )
            return
        }

        val outputPath = derivedOutputPath(
            path,
            "_nobg_${System.currentTimeMillis()}"
        )

        // Run heavy processing on background thread to avoid ANR
        Thread {
            var input: Bitmap? = null
            var output: Bitmap? = null

            try {
                input = decodeBitmap(path)
                    ?: run {
                        android.os.Handler(android.os.Looper.getMainLooper()).post {
                            result.error(
                                "DECODE_FAIL",
                                "Unable to decode input image",
                                null
                            )
                        }
                        return@Thread
                    }

                // Check image size before processing
                if (input.width <= 2 || input.height <= 2) {
                    android.os.Handler(android.os.Looper.getMainLooper()).post {
                        result.error(
                            "IMAGE_TOO_SMALL",
                            "Image is too small for background removal (minimum 3x3 pixels)",
                            null
                        )
                    }
                    input.recycle()
                    return@Thread
                }

                val processed = PatchMatchRemover().remove(input)
                output = processed

                FileOutputStream(outputPath).use { stream ->
                    if (!processed.compress(
                            Bitmap.CompressFormat.PNG,
                            100,
                            stream
                        )
                    ) {
                        android.os.Handler(android.os.Looper.getMainLooper()).post {
                            result.error(
                                "EXPORT_FAIL",
                                "Unable to write output image",
                                null
                            )
                        }
                        return@Thread
                    }
                }

                val outputFile = java.io.File(outputPath)

                if (!outputFile.exists() || outputFile.length() <= 0L) {
                    android.os.Handler(android.os.Looper.getMainLooper()).post {
                        result.error(
                            "EXPORT_FAIL",
                            "Output image was not created",
                            null
                        )
                    }
                    return@Thread
                }

                val finalWidth = processed.width
                val finalHeight = processed.height

                android.os.Handler(android.os.Looper.getMainLooper()).post {
                    result.success(
                        mapOf(
                            "ok" to true,
                            "outputPath" to outputPath,
                            "width" to finalWidth,
                            "height" to finalHeight,
                            "quality" to quality
                        )
                    )
                }
            } catch (e: IllegalArgumentException) {
                Log.e(TAG, "removeBg failed - invalid image", e)
                android.os.Handler(android.os.Looper.getMainLooper()).post {
                    result.error(
                        "INVALID_IMAGE",
                        e.message ?: "Image is not suitable for background removal",
                        null
                    )
                }
            } catch (e: Throwable) {
                Log.e(TAG, "removeBg failed", e)
                android.os.Handler(android.os.Looper.getMainLooper()).post {
                    result.error(
                        "PROCESSING_ERROR",
                        e.message ?: "Background removal failed",
                        null
                    )
                }
            } finally {
                try {
                    input?.recycle()
                } catch (_: Throwable) {}

                try {
                    output?.recycle()
                } catch (_: Throwable) {}
            }
        }.start()
    }


    private fun handleUpscale(call: MethodCall, result: MethodChannel.Result) {
        val path = call.argument<String>("path")
        val factor = call.argument<Int>("factor") ?: 2

        if (factor != 2 && factor != 4) {
            result.error(
                "INVALID_FACTOR",
                "factor must be 2 or 4",
                null
            )
            return
        }

        if (path == null) {
            result.error("INVALID_ARGS", "path required", null); return
        }

        // Check if Real-ESRGAN model is loaded before processing
        synchronized(lock) {
            if (esrganSession == null) {
                result.error(
                    "MODEL_NOT_LOADED",
                    "Real-ESRGAN model is not loaded. Please download models from Settings > Models first.",
                    null
                )
                return
            }
        }

        val outputPath =
            derivedOutputPath(path, "_${factor}x_${System.currentTimeMillis()}")

        // Run heavy inference on background thread to avoid ANR
        Thread {
            try {
                val bmp = decodeBitmap(path)
                    ?: run {
                        android.os.Handler(android.os.Looper.getMainLooper()).post {
                            result.error("DECODE_FAIL", "Cannot decode", null)
                        }
                        return@Thread
                    }

                val output = synchronized(lock) { runEsrgan(bmp, factor) }
                    ?: run {
                        android.os.Handler(android.os.Looper.getMainLooper()).post {
                            result.error("INFERENCE_FAIL", "Real-ESRGAN inference failed", null)
                        }
                        return@Thread
                    }

                FileOutputStream(outputPath).use {
                    output.compress(Bitmap.CompressFormat.PNG, 100, it)
                }

                val finalWidth = output.width
                val finalHeight = output.height

                android.os.Handler(android.os.Looper.getMainLooper()).post {
                    result.success(mapOf(
                        "ok" to true,
                        "outputPath" to outputPath,
                        "width" to finalWidth,
                        "height" to finalHeight,
                        "factor" to factor
                    ))
                }
            } catch (e: Throwable) {
                Log.e(TAG, "upscale failed", e)
                android.os.Handler(android.os.Looper.getMainLooper()).post {
                    result.error("UPSCALE_ERROR", e.message, null)
                }
            }
        }.start()
    }

    private fun handleLoadModel(call: MethodCall, result: MethodChannel.Result) {
        val modelType = call.argument<String>("modelType")
        val modelPath = call.argument<String>("modelPath")
        if (modelPath == null) {
            result.error("NO_MODEL", "modelPath is required", null); return
        }

        try {
            val opts = OrtSession.SessionOptions().apply {
                setIntraOpNumThreads(Runtime.getRuntime().availableProcessors().coerceAtMost(4))
                setInterOpNumThreads(1)
                setOptimizationLevel(OrtSession.SessionOptions.OptLevel.ALL_OPT)
                try {
                    addConfigEntry("session.intra_op.allow_spinning", "0")
                } catch (_: Throwable) {}
                try { addNnapi() } catch (t: Throwable) {
                    Log.w(TAG, "NNAPI unavailable, using CPU")
                }
            }

            synchronized(lock) {
                when (modelType) {
                    "esrgan" -> {
                        esrganSession?.close()
                        esrganSession = env.createSession(modelPath, opts)
                    }
                    else -> {
                        result.error("UNKNOWN_MODEL", "modelType must be esrgan", null)
                        return
                    }
                }
            }
            result.success(mapOf("ok" to true, "modelType" to modelType))
        } catch (e: Throwable) {
            Log.e(TAG, "loadModel failed", e)
            result.error("LOAD_ERROR", e.message, null)
        }
    }

    private fun handleUnload(result: MethodChannel.Result) {
        try {
            synchronized(lock) {
                esrganSession?.close(); esrganSession = null
            }
            result.success(true)
        } catch (e: Throwable) {
            result.error("UNLOAD_ERROR", e.message, null)
        }
    }


    private fun runEsrgan(image: Bitmap, factor: Int): Bitmap? {
        val session = esrganSession ?: return null

        var input: OnnxTensor? = null
        var output: OrtSession.Result? = null

        try {
            var w = image.width
            var h = image.height
            if (w > ESRGAN_MAX_DIM || h > ESRGAN_MAX_DIM) {
                val s = min(ESRGAN_MAX_DIM.toFloat() / w, ESRGAN_MAX_DIM.toFloat() / h)
                w = (w * s).toInt()
                h = (h * s).toInt()
            }
            w = ((w / 32) * 32).coerceAtLeast(32)
            h = ((h / 32) * 32).coerceAtLeast(32)

            val resized = safeResize(image, w, h)
            val plane = w * h
            val px = IntArray(plane)
            resized.getPixels(px, 0, w, 0, 0, w, h)

            val arr = FloatArray(3 * plane)
            for (i in 0 until plane) {
                val p = px[i]
                arr[0 * plane + i] = ((p shr 16) and 0xFF) / 255f
                arr[1 * plane + i] = ((p shr 8) and 0xFF) / 255f
                arr[2 * plane + i] = (p and 0xFF) / 255f
            }

            input = OnnxTensor.createTensor(
                env, FloatBuffer.wrap(arr),
                longArrayOf(1, 3, h.toLong(), w.toLong())
            )

            val inputName = session.inputNames.first()
            output = session.run(mapOf(inputName to input!!))
            val outTensor = output[0] as OnnxTensor
            val outShape = outTensor.info.shape
            val outH = outShape[2].toInt()
            val outW = outShape[3].toInt()
            val outPlane = outH * outW
            val total = 3 * outPlane

            val floats = FloatArray(total)
            outTensor.floatBuffer.rewind()
            outTensor.floatBuffer.get(floats)

            var minV = Float.MAX_VALUE
            for (v in floats) if (v < minV) minV = v
            val needsRescale = minV < -0.1f

            val outBmp = Bitmap.createBitmap(outW, outH, Bitmap.Config.ARGB_8888)
            val outPx = IntArray(outPlane)
            for (i in 0 until outPlane) {
                fun ch(c: Int): Int {
                    val raw = floats[c * outPlane + i]
                    val n = if (needsRescale) (raw + 1f) / 2f else raw
                    return (n * 255f).toInt().coerceIn(0, 255)
                }
                outPx[i] = (255 shl 24) or (ch(0) shl 16) or (ch(1) shl 8) or ch(2)
            }
            outBmp.setPixels(outPx, 0, outW, 0, 0, outW, outH)

            // The session is a fixed x4 network. A caller that asked for x2
            // used to receive a 4x image silently, so any memory budget or
            // size check computed for x2 was wrong. Downsample to the factor
            // that was actually requested and report the real size.
            val requestedScale = if (factor == 4) 4 else 2
            if (outW == w * requestedScale && outH == h * requestedScale) {
                return outBmp
            }
            val targetW = w * requestedScale
            val targetH = h * requestedScale
            if (targetW <= 0 || targetH <= 0) {
                outBmp.recycle()
                return null
            }
            val scaled = Bitmap.createScaledBitmap(outBmp, targetW, targetH, true)
            if (scaled !== outBmp) outBmp.recycle()
            return scaled
        } catch (e: Throwable) {
            Log.e(TAG, "runEsrgan failed", e)
            return null
        } finally {
            try { output?.close() } catch (_: Throwable) {}
            try { input?.close() } catch (_: Throwable) {}
        }
    }

    private fun decodeBitmap(path: String): Bitmap? {
        return try {
            val opts = BitmapFactory.Options().apply { inJustDecodeBounds = true }
            BitmapFactory.decodeFile(path, opts)
            val maxDim = 4096
            var sample = 1
            while (opts.outWidth / sample > maxDim || opts.outHeight / sample > maxDim) {
                sample *= 2
            }
            val opts2 = BitmapFactory.Options().apply { inSampleSize = sample }
            BitmapFactory.decodeFile(path, opts2)
        } catch (e: Throwable) {
            Log.e(TAG, "decodeBitmap failed", e)
            null
        }
    }

    private fun safeResize(src: Bitmap, w: Int, h: Int): Bitmap {
        return try {
            if (src.width == w && src.height == h) src
            else Bitmap.createScaledBitmap(src, w, h, true)
        } catch (e: Throwable) {
            val out = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
            val canvas = Canvas(out)
            val paint = Paint().apply {
                isFilterBitmap = true
                isAntiAlias = true
            }
            canvas.drawBitmap(src, null, android.graphics.Rect(0, 0, w, h), paint)
            out
        }
    }

}
