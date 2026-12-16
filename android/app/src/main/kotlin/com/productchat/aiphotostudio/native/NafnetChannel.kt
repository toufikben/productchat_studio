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
 * NAFNet motion-deblur via ONNX Runtime â€” replaces the LiteRT tflite graph.
 *
 * Measured (Dec 2026): the identical weights (GoPro width32, fp16 storage)
 * are sane through desktop ai-edge-litert (MAD vs input 0.4â€“2.5 on night
 * tiles) but explode into confetti through Android LiteRT 2.4.1 â€” GPU,
 * CPU, ARM phone and x86_64 emulator alike â€” on dark/high-dynamic-range
 * tiles, while staying sane on low-contrast ones. ONNX Runtime's CPU
 * kernels compute the LayerNorm/SimpleGate activations in fp32 and do
 * not explode on those tiles (desktop-verified before integration; the
 * emulator matrix then verifies the Android build). The graph is the
 * tf2onnx conversion of the litert-community tflite (MIT), same weights.
 *
 * Input:  [1, 3, 256, 256] float32, pixels /255 (callers hand 256px tiles)
 * Output: [1, 3, 256, 256] float32, ~0..1 (clamped here)
 */
class NafnetChannel(private val context: Context)
    : MethodChannel.MethodCallHandler {

    companion object {
        const val CHANNEL = "com.productchat/nafnet"
        private const val TILE = 256
        private const val TAG = "NafnetChannel"
    }

    private var session: OrtSession? = null
    private val env: OrtEnvironment by lazy(LazyThreadSafetyMode.SYNCHRONIZED) {
        OrtEnvironment.getEnvironment()
    }
    private val lock = Any()

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "loadModel" -> handleLoadModel(call, result)
            "restoreTile" -> handleRestoreTile(call, result)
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
            result.success(mapOf("ok" to true, "modelType" to "nafnet_onnx"))
        } catch (e: Throwable) {
            Log.e(TAG, "loadModel failed", e)
            result.error("LOAD_ERROR", e.message, null)
        }
    }

    private fun handleRestoreTile(call: MethodCall, result: MethodChannel.Result) {
        val path = call.argument<String>("path")
            ?: return result.error("INVALID_ARGS", "path required", null)
        val outputPath = derivedOutputPath(path, "_nafnet")

        Thread {
            try {
                val bmp = decodeBitmap(path)
                    ?: run {
                        postError(result, "DECODE_FAIL", "Cannot decode")
                        return@Thread
                    }

                val output = synchronized(lock) { runInference(bmp) }
                    ?: run {
                        postError(result, "INFERENCE_FAIL", "NAFNet inference failed")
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
                    ))
                }
            } catch (e: Throwable) {
                Log.e(TAG, "restoreTile failed", e)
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

        val resized = if (image.width == TILE && image.height == TILE) {
            image
        } else {
            Bitmap.createScaledBitmap(image, TILE, TILE, true)
        }
        val plane = TILE * TILE
        val pixels = IntArray(plane)
        resized.getPixels(pixels, 0, TILE, 0, 0, TILE, TILE)

        val input = FloatArray(3 * plane)
        for (i in 0 until plane) {
            val p = pixels[i]
            input[i] = ((p shr 16) and 0xFF) / 255f
            input[plane + i] = ((p shr 8) and 0xFF) / 255f
            input[2 * plane + i] = (p and 0xFF) / 255f
        }

        val tensor = OnnxTensor.createTensor(
            env,
            FloatBuffer.wrap(input),
            longArrayOf(1, 3, TILE.toLong(), TILE.toLong()),
        )

        var result: OrtSession.Result? = null
        try {
            result = s.run(mapOf(s.inputNames.first() to tensor))
            val outTensor = result[0] as OnnxTensor
            val outBuffer = outTensor.floatBuffer
            outBuffer.rewind()

            val rgb = FloatArray(3 * plane)
            outBuffer.get(rgb)

            val outBitmap = Bitmap.createBitmap(
                TILE, TILE, Bitmap.Config.ARGB_8888
            )
            val outPx = IntArray(plane)
            for (i in 0 until plane) {
                val r = (rgb[i].coerceIn(0f, 1f) * 255f + 0.5f).toInt()
                val g = (rgb[plane + i].coerceIn(0f, 1f) * 255f + 0.5f).toInt()
                val b = (rgb[2 * plane + i].coerceIn(0f, 1f) * 255f + 0.5f).toInt()
                outPx[i] = (0xFF shl 24) or (r shl 16) or (g shl 8) or b
            }
            outBitmap.setPixels(outPx, 0, TILE, 0, 0, TILE, TILE)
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
            BitmapFactory.decodeFile(path)
        } catch (e: Throwable) {
            Log.e(TAG, "decodeBitmap failed", e)
            null
        }
    }
}
