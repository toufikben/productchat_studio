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

/**
 * MODNetChannel - Portrait/product matting via MODNet.
 *
 * MODNet extracts an alpha matte with softer edges than a hard segmentation
 * mask, which is what matters for hair, glass, and sheer fabric.
 *
 * Model: https://huggingface.co/Xenova/modnet (Apache-2.0)
 * Size: 25.9 MB ONNX fp32
 * Input: [1, 3, 512, 512], normalized to [-1, 1] (mean 0.5, std 0.5)
 * Output: [1, 1, 512, 512], alpha in [0, 1]
 *
 * The matte is upsampled and applied to the full-resolution source, so the
 * returned cut-out keeps the original pixel count.
 */
class MODNetChannel(private val context: Context)
    : MethodChannel.MethodCallHandler {

    companion object {
        const val CHANNEL = "com.productchat/modnet"
        private const val INPUT_SIZE = 512
        private const val TAG = "MODNetChannel"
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
                setOptimizationLevel(OrtSession.SessionOptions.OptLevel.ALL_OPT)
                try { addNnapi() } catch (_: Throwable) {}
            }

            synchronized(lock) {
                session?.close()
                session = env.createSession(modelPath, opts)
            }
            result.success(mapOf("ok" to true, "modelType" to "modnet"))
        } catch (e: Throwable) {
            Log.e(TAG, "loadModel failed", e)
            result.error("LOAD_ERROR", e.message, null)
        }
    }

    private fun handleExtractAlpha(call: MethodCall, result: MethodChannel.Result) {
        val path = call.argument<String>("path")
            ?: return result.error("INVALID_ARGS", "path required", null)
        val outputPath = derivedOutputPath(path, "_modnet")

        // Inference runs on a worker thread. ONNX at 512x512 on the
        // MethodChannel thread blocked the platform UI thread and froze the app.
        Thread {
            try {
                val bmp = decodeBitmap(path)
                    ?: run {
                        postError(result, "DECODE_FAIL", "Cannot decode")
                        return@Thread
                    }

                val output = synchronized(lock) { runInference(bmp) }
                    ?: run {
                        postError(result, "INFERENCE_FAIL", "MODNet inference failed")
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
                        "mode" to "modnet_onnx",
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

        // 1. Resize to the graph's fixed 512x512 input.
        val resized = Bitmap.createScaledBitmap(
            image, INPUT_SIZE, INPUT_SIZE, true
        )
        val plane = INPUT_SIZE * INPUT_SIZE
        val pixels = IntArray(plane)
        resized.getPixels(pixels, 0, INPUT_SIZE, 0, 0, INPUT_SIZE, INPUT_SIZE)

        // 2. Normalize to [-1, 1].
        //
        // The graph shipped by Xenova/modnet carries
        // image_mean=[0.5,0.5,0.5] and image_std=[0.5,0.5,0.5], so the input the
        // model was trained and exported against is `pixel/255 - 1`, not
        // `pixel/255`. Feeding [0,1] shifted every activation and produced a
        // washed-out, over-eroded matte â€” visibly wrong on hair and on light
        // products against light backgrounds.
        val input = FloatArray(3 * plane)
        for (i in 0 until plane) {
            val p = pixels[i]
            input[0 * plane + i] = (((p shr 16) and 0xFF) / 255f) * 2f - 1f
            input[1 * plane + i] = (((p shr 8) and 0xFF) / 255f) * 2f - 1f
            input[2 * plane + i] = ((p and 0xFF) / 255f) * 2f - 1f
        }

        val tensor = OnnxTensor.createTensor(
            env,
            FloatBuffer.wrap(input),
            longArrayOf(1, 3, INPUT_SIZE.toLong(), INPUT_SIZE.toLong()),
        )

        var result: OrtSession.Result? = null
        try {
            // 3. Run.
            result = s.run(mapOf(s.inputNames.first() to tensor))
            val outTensor = result[0] as OnnxTensor
            val outBuffer = outTensor.floatBuffer
            outBuffer.rewind()

            val floats = FloatArray(plane)
            outBuffer.get(floats)

            // 4. Alpha matte at input resolution.
            //
            // The previous version composited the *512x512 downsample* with its
            // alpha and scaled the result back up, so every cut-out was returned
            // at roughly a quarter of the source resolution â€” a 2000px product
            // photo came back as a blurry 512px one. Only the matte is kept here;
            // the full-resolution original supplies the colour.
            val matte = Bitmap.createBitmap(
                INPUT_SIZE, INPUT_SIZE, Bitmap.Config.ARGB_8888
            )
            val mattePx = IntArray(plane)
            for (i in 0 until plane) {
                val a = (floats[i].coerceIn(0f, 1f) * 255f).toInt()
                mattePx[i] = (a shl 24) or 0x00FFFFFF
            }
            matte.setPixels(
                mattePx, 0, INPUT_SIZE, 0, 0, INPUT_SIZE, INPUT_SIZE
            )

            // 5. Recombine at full resolution.
            //
            // The alpha channel is resampled with filtering, which is what makes
            // the edge soft instead of stair-stepped. On a 4096px image this is a
            // 16MP bitmap pair, so the caller keeps the decode sample at 4096.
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

            // Apply the upscaled matte as a DST_IN so only the alpha channel of
            // the full-resolution image is modified and its colour is untouched.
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
