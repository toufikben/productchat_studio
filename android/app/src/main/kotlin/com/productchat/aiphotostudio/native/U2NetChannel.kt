package com.productchat.aiphotostudio.native

import ai.onnxruntime.*
import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.util.Log
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.FileOutputStream
import java.nio.FloatBuffer
import kotlin.math.exp

/**
 * U2Netp salient-object cut-out â€” the fast tier's primary model.
 *
 * MODNet is a portrait-matting graph: measured on real product photos
 * (white bottle on light concrete, metal watch on beige) its matte comes
 * back degenerate â€” 99.7% transparent, the subject gone â€” because the
 * subject is not a person. U2Netp is a salient-object segmenter trained
 * for exactly this: measured locally against the same photos, its matte
 * covers the product cleanly where MODNet's collapses. At 4.6MB fp32 and
 * a 320x320 input it also fits the fast tier's budget better than the
 * 25.9MB MODNet it replaces here. MODNet remains in the catalogue for
 * portrait/hair work via the balanced fallback chain in AiService.
 *
 * Model: u2netp.onnx (rembg release mirror, U2-Net original weights)
 * Input: [1, 3, 320, 320], ImageNet mean/std normalisation
 * Output: seven tensors; [0] is the saliency logits map. Sigmoid +
 * min-max stretch (the rembg post-processing) gives the matte.
 */
class U2NetChannel(private val context: Context)
    : MethodChannel.MethodCallHandler {

    companion object {
        const val CHANNEL = "com.productchat/u2net"
        private const val INPUT_SIZE = 320
        private const val TAG = "U2NetChannel"
    }

    private var session: OrtSession? = null
    private val env: OrtEnvironment by lazy(LazyThreadSafetyMode.SYNCHRONIZED) {
        OrtEnvironment.getEnvironment()
    }
    private val lock = Any()

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "loadModel" -> handleLoadModel(call, result)
            "extractAlpha" -> handleExtractAlpha(call, result)
            "unloadModel" -> handleUnload(result)
            "isLoaded" -> synchronized(lock) { result.success(session != null) }
            else -> result.notImplemented()
        }
    }

    private fun handleLoadModel(call: MethodCall, result: MethodChannel.Result) {
        val modelPath = call.argument<String>("modelPath")
            ?: return result.error("NO_MODEL", "modelPath required", null)

        try {
            val opts = OrtSession.SessionOptions().apply {
                setIntraOpNumThreads(4)
                setInterOpNumThreads(1)
                setOptimizationLevel(OrtSession.SessionOptions.OptLevel.BASIC_OPT)
            }

            synchronized(lock) {
                session?.close()
                session = env.createSession(modelPath, opts)
            }
            result.success(mapOf("ok" to true, "modelType" to "u2netp"))
        } catch (e: Throwable) {
            Log.e(TAG, "loadModel failed", e)
            result.error("LOAD_ERROR", e.message, null)
        }
    }

    private fun handleExtractAlpha(call: MethodCall, result: MethodChannel.Result) {
        val path = call.argument<String>("path")
            ?: return result.error("INVALID_ARGS", "path required", null)
        val outputPath = derivedOutputPath(path, "_u2net")

        Thread {
            try {
                val bmp = decodeBitmap(path)
                    ?: run {
                        postError(result, "DECODE_FAIL", "Cannot decode")
                        return@Thread
                    }

                val output = synchronized(lock) { runInference(bmp) }
                    ?: run {
                        postError(result, "INFERENCE_FAIL", "U2Netp inference failed")
                        return@Thread
                    }

                FileOutputStream(outputPath).use {
                    output.compress(Bitmap.CompressFormat.PNG, 100, it)
                }

                val width = output.width
                val height = output.height
                output.recycle()

                android.os.Handler(android.os.Looper.getMainLooper()).post {
                    result.success(mapOf(
                        "ok" to true,
                        "outputPath" to outputPath,
                        "width" to width,
                        "height" to height,
                        "mode" to "u2netp_onnx",
                    ))
                }
            } catch (e: Throwable) {
                Log.e(TAG, "extractAlpha failed", e)
                postError(result, "PROCESSING_ERROR", e.message)
            }
        }.start()
    }

    private fun postError(result: MethodChannel.Result, code: String, message: String?) {
        android.os.Handler(android.os.Looper.getMainLooper()).post {
            result.error(code, message, null)
        }
    }

    private fun runInference(image: Bitmap): Bitmap? {
        val s = session ?: return null

        val resized = Bitmap.createScaledBitmap(
            image, INPUT_SIZE, INPUT_SIZE, true
        )
        val plane = INPUT_SIZE * INPUT_SIZE
        val pixels = IntArray(plane)
        resized.getPixels(pixels, 0, INPUT_SIZE, 0, 0, INPUT_SIZE, INPUT_SIZE)

        val mean = floatArrayOf(0.485f, 0.456f, 0.406f)
        val std = floatArrayOf(0.229f, 0.224f, 0.225f)
        val input = FloatArray(3 * plane)
        for (i in 0 until plane) {
            val p = pixels[i]
            input[i] = (((p shr 16) and 0xFF) / 255f - mean[0]) / std[0]
            input[plane + i] = (((p shr 8) and 0xFF) / 255f - mean[1]) / std[1]
            input[2 * plane + i] = ((p and 0xFF) / 255f - mean[2]) / std[2]
        }

        val tensor = OnnxTensor.createTensor(
            env,
            FloatBuffer.wrap(input),
            longArrayOf(1, 3, INPUT_SIZE.toLong(), INPUT_SIZE.toLong()),
        )

        var result: OrtSession.Result? = null
        try {
            result = s.run(mapOf(s.inputNames.first() to tensor))
            val outTensor = result[0] as OnnxTensor
            val outBuffer = outTensor.floatBuffer
            outBuffer.rewind()

            val logits = FloatArray(plane)
            outBuffer.get(logits)

            // Sigmoid, then min-max stretch (rembg post-processing): raw
            // sigmoid sits near 0.5 on background, so without the stretch
            // the matte is a grey wash instead of a cut-out.
            var mn = Float.POSITIVE_INFINITY
            var mx = Float.NEGATIVE_INFINITY
            val probs = FloatArray(plane)
            for (i in 0 until plane) {
                val p = 1f / (1f + exp(-logits[i]))
                probs[i] = p
                if (p < mn) mn = p
                if (p > mx) mx = p
            }
            val range = (mx - mn).takeIf { it > 1e-6f } ?: 1f

            val matte = Bitmap.createBitmap(
                INPUT_SIZE, INPUT_SIZE, Bitmap.Config.ARGB_8888
            )
            val mattePx = IntArray(plane)
            for (i in 0 until plane) {
                val a = (((probs[i] - mn) / range).coerceIn(0f, 1f) * 255f).toInt()
                mattePx[i] = (a shl 24) or 0x00FFFFFF
            }
            matte.setPixels(
                mattePx, 0, INPUT_SIZE, 0, 0, INPUT_SIZE, INPUT_SIZE
            )

            val outWidth = image.width
            val outHeight = image.height
            val outBitmap =
                Bitmap.createBitmap(outWidth, outHeight, Bitmap.Config.ARGB_8888)

            val canvas = android.graphics.Canvas(outBitmap)
            val paint = android.graphics.Paint(
                android.graphics.Paint.ANTI_ALIAS_FLAG or
                    android.graphics.Paint.FILTER_BITMAP_FLAG
            )
            canvas.drawBitmap(image, 0f, 0f, paint)

            val scaledMatte = Bitmap.createScaledBitmap(
                matte, outWidth, outHeight, true
            )
            paint.xfermode = android.graphics.PorterDuffXfermode(
                android.graphics.PorterDuff.Mode.DST_IN
            )
            canvas.drawBitmap(scaledMatte, 0f, 0f, paint)

            if (scaledMatte !== matte) scaledMatte.recycle()
            matte.recycle()

            return outBitmap
        } finally {
            tensor.close()
            result?.close()
        }
    }

    private fun handleUnload(result: MethodChannel.Result) {
        synchronized(lock) {
            session?.close()
            session = null
        }
        result.success(true)
    }

    private fun decodeBitmap(path: String): Bitmap? {
        return try {
            val opts = BitmapFactory.Options().apply {
                inJustDecodeBounds = true
            }
            BitmapFactory.decodeFile(path, opts)

            val maxDim = 4096
            var sample = 1
            while (opts.outWidth / sample > maxDim ||
                opts.outHeight / sample > maxDim
            ) {
                sample *= 2
            }

            val opts2 = BitmapFactory.Options().apply {
                inSampleSize = sample
            }
            BitmapFactory.decodeFile(path, opts2)
        } catch (e: Throwable) {
            Log.e(TAG, "decodeBitmap failed", e)
            null
        }
    }
}
