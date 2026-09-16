package com.productchat.studio.native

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
 * MI-GAN ONNX bridge.
 *
 * Responsibilities:
 * - Load and validate model
 * - Run background-removal inference
 * - Always release ONNX resources
 * - Never silently fall back to another algorithm
 */
class MIGanChannel(private val context: Context) : MethodChannel.MethodCallHandler {

    companion object {
        const val CHANNEL = "com.productchat/migan"

        private const val INPUT_SIZE = 512
        private const val MAX_IMAGE_DIM = 4096
        private const val TAG = "MIGanChannel"
    }

    private val lock = Any()

    private val env: OrtEnvironment by lazy(LazyThreadSafetyMode.SYNCHRONIZED) {
        OrtEnvironment.getEnvironment()
    }

    private var session: OrtSession? = null
    private var inputName: String? = null

    override fun onMethodCall(
        call: MethodCall,
        result: MethodChannel.Result
    ) {
        when (call.method) {
            "loadModel" -> handleLoadModel(call, result)
            "removeBg" -> handleRemoveBg(call, result)
            "inspectContract" -> handleInspectContract(result)
            "unloadModel" -> handleUnload(result)
            "isLoaded" -> {
                synchronized(lock) {
                    result.success(session != null)
                }
            }
            else -> result.notImplemented()
        }
    }

    private fun handleLoadModel(
        call: MethodCall,
        result: MethodChannel.Result
    ) {
        val modelPath = call.argument<String>("modelPath")

        if (modelPath.isNullOrBlank()) {
            result.error(
                "NO_MODEL",
                "modelPath is required",
                null
            )
            return
        }

        try {
            val modelFile = java.io.File(modelPath)

            if (!modelFile.exists() || modelFile.length() == 0L) {
                result.error(
                    "MODEL_NOT_FOUND",
                    "MI-GAN model does not exist: $modelPath",
                    null
                )
                return
            }

            val options = OrtSession.SessionOptions().apply {
                setIntraOpNumThreads(
                    Runtime.getRuntime()
                        .availableProcessors()
                        .coerceAtMost(4)
                )
                setInterOpNumThreads(1)

                setOptimizationLevel(
                    OrtSession.SessionOptions.OptLevel.ALL_OPT
                )

                try {
                    addConfigEntry(
                        "session.intra_op.allow_spinning",
                        "0"
                    )
                } catch (_: Throwable) {
                }

                try {
                    addNnapi()
                } catch (t: Throwable) {
                    Log.w(
                        TAG,
                        "NNAPI unavailable, CPU execution will be used"
                    )
                }
            }

            synchronized(lock) {
                session?.close()
                session = null
                inputName = null

                val newSession = env.createSession(
                    modelPath,
                    options
                )

                val names = newSession.inputNames.toList()

                if (names.isEmpty()) {
                    newSession.close()

                    result.error(
                        "INVALID_MODEL",
                        "MI-GAN model has no input tensor",
                        null
                    )
                    return
                }

                val discoveredInput = names.first()

                val info = newSession.inputInfo[discoveredInput]?.info

                val tensorInfo = info as? TensorInfo

                if (tensorInfo == null) {
                    newSession.close()

                    result.error(
                        "INVALID_INPUT",
                        "MI-GAN input is not a tensor",
                        null
                    )
                    return
                }

                val shape = tensorInfo.shape

                if (shape.size != 4) {
                    newSession.close()

                    result.error(
                        "INVALID_SHAPE",
                        "Expected NCHW tensor, got ${shape.contentToString()}",
                        null
                    )
                    return
                }

                if (shape[0] != 1L ||
                    shape[1] != 3L
                ) {
                    newSession.close()

                    result.error(
                        "UNSUPPORTED_SHAPE",
                        "Expected [1,3,H,W], got ${shape.contentToString()}",
                        null
                    )
                    return
                }

                inputName = discoveredInput
                session = newSession

                Log.i(
                    TAG,
                    "MI-GAN loaded: input=$inputName shape=${shape.contentToString()}"
                )

                result.success(
                    mapOf(
                        "ok" to true,
                        "inputName" to discoveredInput,
                        "inputShape" to shape.toList(),
                        "outputs" to newSession.outputNames.toList()
                    )
                )
            }
        } catch (t: Throwable) {
            Log.e(TAG, "loadModel failed", t)

            synchronized(lock) {
                session?.close()
                session = null
                inputName = null
            }

            result.error(
                "LOAD_ERROR",
                t.message ?: "Unknown ONNX loading error",
                null
            )
        }
    }

    private fun handleInspectContract(
        result: MethodChannel.Result
    ) {
        synchronized(lock) {
            val current = session
                ?: run {
                    result.error(
                        "NO_SESSION",
                        "MI-GAN model is not loaded",
                        null
                    )
                    return
                }

            try {
                val contract = mutableMapOf<String, Any>()

                for (name in current.inputNames) {
                    val info = current.inputInfo[name]?.info as? TensorInfo

                    contract["input_$name"] = mapOf(
                        "shape" to (
                            info?.shape?.toList()
                                ?: emptyList<Long>()
                            ),
                        "type" to (
                            info?.type?.toString()
                                ?: "unknown"
                            )
                    )
                }

                for (name in current.outputNames) {
                    val info = current.outputInfo[name]?.info as? TensorInfo

                    contract["output_$name"] = mapOf(
                        "shape" to (
                            info?.shape?.toList()
                                ?: emptyList<Long>()
                            ),
                        "type" to (
                            info?.type?.toString()
                                ?: "unknown"
                            )
                    )
                }

                result.success(contract)
            } catch (t: Throwable) {
                result.error(
                    "INSPECT_ERROR",
                    t.message ?: "Unable to inspect model",
                    null
                )
            }
        }
    }

    private fun handleRemoveBg(
        call: MethodCall,
        result: MethodChannel.Result
    ) {
        val path = call.argument<String>("path")

        if (path.isNullOrBlank()) {
            result.error(
                "INVALID_ARGS",
                "path is required",
                null
            )
            return
        }

        try {
            val inputFile = java.io.File(path)

            if (!inputFile.exists()) {
                result.error(
                    "FILE_NOT_FOUND",
                    "Input image does not exist",
                    null
                )
                return
            }

            val bitmap = decodeBitmap(path)

            if (bitmap == null) {
                result.error(
                    "DECODE_FAIL",
                    "Unable to decode input image",
                    null
                )
                return
            }

            val output = synchronized(lock) {
                runInference(bitmap)
            }

            bitmap.recycle()

            if (output == null) {
                result.error(
                    "INFERENCE_FAIL",
                    "MI-GAN inference failed",
                    null
                )
                return
            }

            val outputPath = path.replace(
                Regex("\\.[^.]+$"),
                "_migan.png"
            )

            FileOutputStream(outputPath).use { stream ->
                if (!output.compress(
                        Bitmap.CompressFormat.PNG,
                        100,
                        stream
                    )
                ) {
                    output.recycle()

                    result.error(
                        "EXPORT_FAIL",
                        "Unable to write PNG output",
                        null
                    )
                    return
                }
            }

            val width = output.width
            val height = output.height

            output.recycle()

            result.success(
                mapOf(
                    "ok" to true,
                    "outputPath" to outputPath,
                    "width" to width,
                    "height" to height,
                    "mode" to "migan_onnx"
                )
            )
        } catch (t: Throwable) {
            Log.e(TAG, "removeBg failed", t)

            result.error(
                "PROCESSING_ERROR",
                t.message ?: "MI-GAN processing failed",
                null
            )
        }
    }

    private fun runInference(
        image: Bitmap
    ): Bitmap? {

        val currentSession: OrtSession
        val currentInputName: String

        synchronized(lock) {
            currentSession = session
                ?: return null

            currentInputName = inputName
                ?: return null
        }

        var tensor: OnnxTensor? = null
        var ortResult: OrtSession.Result? = null

        try {
            val resized = Bitmap.createScaledBitmap(
                image,
                INPUT_SIZE,
                INPUT_SIZE,
                true
            )

            val plane = INPUT_SIZE * INPUT_SIZE
            val pixels = IntArray(plane)

            resized.getPixels(
                pixels,
                0,
                INPUT_SIZE,
                0,
                0,
                INPUT_SIZE,
                INPUT_SIZE
            )

            val input = FloatArray(3 * plane)

            for (i in 0 until plane) {
                val pixel = pixels[i]

                val r = (pixel shr 16) and 0xFF
                val g = (pixel shr 8) and 0xFF
                val b = pixel and 0xFF

                // MI-GAN: [-1, 1]
                input[i] =
                    r / 127.5f - 1f

                input[plane + i] =
                    g / 127.5f - 1f

                input[2 * plane + i] =
                    b / 127.5f - 1f
            }

            tensor = OnnxTensor.createTensor(
                env,
                FloatBuffer.wrap(input),
                longArrayOf(
                    1,
                    3,
                    INPUT_SIZE.toLong(),
                    INPUT_SIZE.toLong()
                )
            )

            ortResult = currentSession.run(
                mapOf(
                    currentInputName to tensor
                )
            )

            if (ortResult.size == 0) {
                return null
            }

            val value = ortResult[0]

            if (value !is OnnxTensor) {
                return null
            }

            val shape = value.info.shape

            if (shape.size != 4) {
                Log.e(
                    TAG,
                    "Unexpected output shape: ${shape.contentToString()}"
                )
                return null
            }

            val channels = shape[1].toInt()
            val height = shape[2].toInt()
            val width = shape[3].toInt()

            if (height <= 0 || width <= 0) {
                return null
            }

            if (channels != 1 && channels < 4) {
                Log.e(
                    TAG,
                    "Unsupported MI-GAN output channels=$channels"
                )
                return null
            }

            val outputPlane = width * height

            val buffer = value.floatBuffer
                ?: return null

            buffer.rewind()

            val floats = FloatArray(
                channels * outputPlane
            )

            if (buffer.remaining() < floats.size) {
                Log.e(
                    TAG,
                    "Output tensor is smaller than expected"
                )
                return null
            }

            buffer.get(floats)

            val outBitmap = Bitmap.createBitmap(
                width,
                height,
                Bitmap.Config.ARGB_8888
            )

            val outPixels = IntArray(outputPlane)

            for (i in 0 until outputPlane) {

                val alphaRaw =
                    if (channels == 1) {
                        floats[i]
                    } else {
                        floats[
                            3 * outputPlane + i
                        ]
                    }

                val alpha =
                    (alphaRaw.coerceIn(0f, 1f) * 255f)
                        .toInt()

                val sourceIndex =
                    (i * plane / outputPlane)
                        .coerceIn(
                            0,
                            pixels.lastIndex
                        )

                val source =
                    pixels[sourceIndex]

                val r =
                    (source shr 16) and 0xFF

                val g =
                    (source shr 8) and 0xFF

                val b =
                    source and 0xFF

                outPixels[i] =
                    (alpha shl 24) or
                    (r shl 16) or
                    (g shl 8) or
                    b
            }

            outBitmap.setPixels(
                outPixels,
                0,
                width,
                0,
                0,
                width,
                height
            )

            if (resized !== image) {
                resized.recycle()
            }

            return Bitmap.createScaledBitmap(
                outBitmap,
                image.width,
                image.height,
                true
            ).also {
                outBitmap.recycle()
            }

        } catch (t: Throwable) {
            Log.e(TAG, "MI-GAN inference failed", t)
            return null
        } finally {
            try {
                ortResult?.close()
            } catch (_: Throwable) {
            }

            try {
                tensor?.close()
            } catch (_: Throwable) {
            }
        }
    }

    private fun decodeBitmap(
        path: String
    ): Bitmap? {

        return try {

            val bounds =
                BitmapFactory.Options().apply {
                    inJustDecodeBounds = true
                }

            BitmapFactory.decodeFile(
                path,
                bounds
            )

            if (bounds.outWidth <= 0 ||
                bounds.outHeight <= 0
            ) {
                return null
            }

            var sample = 1

            while (
                bounds.outWidth / sample > MAX_IMAGE_DIM ||
                bounds.outHeight / sample > MAX_IMAGE_DIM
            ) {
                sample *= 2
            }

            val options =
                BitmapFactory.Options().apply {
                    inSampleSize = sample
                    inPreferredConfig =
                        Bitmap.Config.ARGB_8888
                }

            BitmapFactory.decodeFile(
                path,
                options
            )
        } catch (t: Throwable) {
            Log.e(TAG, "decodeBitmap failed", t)
            null
        }
    }

    private fun handleUnload(
        result: MethodChannel.Result
    ) {
        synchronized(lock) {
            try {
                session?.close()
            } catch (_: Throwable) {
            }

            session = null
            inputName = null
        }

        result.success(true)
    }
}