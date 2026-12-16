package com.productchat.aiphotostudio.native

import ai.onnxruntime.OnnxJavaType
import ai.onnxruntime.OnnxTensor
import ai.onnxruntime.OrtEnvironment
import ai.onnxruntime.OrtSession
import ai.onnxruntime.TensorInfo
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.util.Log
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.nio.FloatBuffer
import kotlin.math.exp
import kotlin.math.roundToInt

/**
 * BiRefNet lite foreground/background removal bridge.
 *
 * Contract verified against onnx-community/BiRefNet_lite-ONNX:
 * float32 [1, 3, 1024, 1024] image -> float32 [1, 1, 1024, 1024] mask.
 */
class BiRefNetChannel(
    private val context: android.content.Context,
) : MethodChannel.MethodCallHandler {
    companion object {
        const val CHANNEL = "com.productchat/birefnet"
        private const val TAG = "BiRefNetChannel"
        private const val MAX_IMAGE_DIM = 4096
        private const val DEFAULT_SIZE = 1024
    }

    private val lock = Any()
    private val env: OrtEnvironment by lazy(LazyThreadSafetyMode.SYNCHRONIZED) {
        OrtEnvironment.getEnvironment()
    }
    private var session: OrtSession? = null
    private var inputName: String? = null
    private var outputName: String? = null
    private var inputWidth = DEFAULT_SIZE
    private var inputHeight = DEFAULT_SIZE

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "loadModel" -> handleLoadModel(call, result)
            "unloadModel" -> handleUnload(result)
            "isLoaded" -> synchronized(lock) {
                result.success(session != null && inputName != null && outputName != null)
            }
            "inspectContract" -> handleInspectContract(result)
            "removeBg" -> handleRemoveBg(call, result)
            else -> result.notImplemented()
        }
    }

    private fun handleLoadModel(call: MethodCall, result: MethodChannel.Result) {
        val modelPath = call.argument<String>("modelPath")
        if (modelPath.isNullOrBlank()) {
            result.error("MODEL_LOAD_FAILED", "modelPath is required", null)
            return
        }

        val file = File(modelPath)
        if (!file.exists() || file.length() <= 0L) {
            result.error("MODEL_NOT_READY", "BiRefNet model does not exist", null)
            return
        }

        try {
            val options = OrtSession.SessionOptions().apply {
                setIntraOpNumThreads(Runtime.getRuntime().availableProcessors().coerceAtMost(4))
                setInterOpNumThreads(1)
                // BASIC_OPT, not ALL_OPT: this is the largest graph in the app
                // (114MB fp16) and full optimisation materialises it several
                // times over at load. On the 4GB CI emulator the process died
                // outright during the backdrop cut-out (launcher on screen, no
                // error surface) - consistent with the optimiser arena being
                // killed, not with an inference exception, which this code
                // catches and reports. MODNet (25MB) keeps ALL_OPT; it is
                // proven on both device classes.
                setOptimizationLevel(OrtSession.SessionOptions.OptLevel.BASIC_OPT)
                try {
                    addConfigEntry("session.intra_op.allow_spinning", "0")
                } catch (_: Throwable) {
                }
                // No NNAPI EP here. The graph is fp16, which NNAPI does not
                // execute, so the EP only adds a second compile attempt and a
                // partitioning fallback; on the emulator its reference driver
                // is a CPU with extra steps. MODNet keeps NNAPI (fp32 graph,
                // proven working).
            }

            synchronized(lock) {
                val newSession = env.createSession(modelPath, options)
                try {
                    val names = newSession.inputNames.toList()
                    if (names.isEmpty()) {
                        throw ContractException("BiRefNet has no input tensor")
                    }

                    val discoveredInput = names.firstOrNull { name ->
                        newSession.inputInfo[name]?.info is TensorInfo
                    } ?: throw ContractException("BiRefNet input is not a tensor")

                    val inputInfo = newSession.inputInfo[discoveredInput]?.info as? TensorInfo
                        ?: throw ContractException("BiRefNet input is not a tensor")
                    validateImageContract(inputInfo, "input")

                    val outputs = newSession.outputNames.toList()
                    if (outputs.isEmpty()) {
                        throw ContractException("BiRefNet has no output tensor")
                    }
                    val discoveredOutput = outputs.first()
                    val outputInfo = newSession.outputInfo[discoveredOutput]?.info as? TensorInfo
                        ?: throw ContractException("BiRefNet output is not a tensor")
                    validateMaskContract(outputInfo)

                    session?.close()
                    session = newSession
                    inputName = discoveredInput
                    outputName = discoveredOutput
                    inputWidth = dimensionOrDefault(inputInfo.shape[3])
                    inputHeight = dimensionOrDefault(inputInfo.shape[2])

                    result.success(
                        mapOf(
                            "ok" to true,
                            "inputName" to discoveredInput,
                            "outputName" to discoveredOutput,
                            "inputShape" to inputInfo.shape.toList(),
                            "inputType" to inputInfo.type.toString(),
                            "outputShape" to outputInfo.shape.toList(),
                            "outputType" to outputInfo.type.toString(),
                        )
                    )
                } catch (t: Throwable) {
                    newSession.close()
                    throw t
                }
            }
        } catch (t: ContractException) {
            Log.e(TAG, "BiRefNet contract rejected", t)
            result.error("MODEL_CONTRACT_ERROR", t.message, null)
        } catch (t: Throwable) {
            Log.e(TAG, "BiRefNet model loading failed", t)
            result.error("MODEL_LOAD_FAILED", t.message ?: "Unable to load BiRefNet", null)
        }
    }

    private fun validateImageContract(info: TensorInfo, label: String) {
        val shape = info.shape
        if (info.type != OnnxJavaType.FLOAT) {
            throw ContractException("$label tensor must be FLOAT, got ${info.type}")
        }
        if (shape.size != 4) {
            throw ContractException("$label tensor must be 4D, got ${shape.contentToString()}")
        }
        if (shape[0] > 0L && shape[0] != 1L) {
            throw ContractException("$label batch must be 1, got ${shape[0]}")
        }
        if (shape[1] > 0L && shape[1] != 3L) {
            throw ContractException("$label tensor must have 3 channels, got ${shape[1]}")
        }
    }

    private fun validateMaskContract(info: TensorInfo) {
        val shape = info.shape
        if (info.type != OnnxJavaType.FLOAT) {
            throw ContractException("Output tensor must be FLOAT, got ${info.type}")
        }
        if (shape.size != 4) {
            throw ContractException("Output tensor must be 4D, got ${shape.contentToString()}")
        }
        if (shape[0] > 0L && shape[0] != 1L) {
            throw ContractException("Output batch must be 1, got ${shape[0]}")
        }
        if (shape[1] > 0L && shape[1] != 1L) {
            throw ContractException("Output must have one mask channel, got ${shape[1]}")
        }
    }

    private fun handleInspectContract(result: MethodChannel.Result) {
        synchronized(lock) {
            val current = session
            if (current == null) {
                result.error("MODEL_NOT_READY", "BiRefNet model is not loaded", null)
                return
            }
            try {
                val inputs = current.inputNames.associateWith { name ->
                    val info = current.inputInfo[name]?.info as? TensorInfo
                    mapOf(
                        "shape" to (info?.shape?.toList() ?: emptyList<Long>()),
                        "type" to (info?.type?.toString() ?: "unknown"),
                    )
                }
                val outputs = current.outputNames.associateWith { name ->
                    val info = current.outputInfo[name]?.info as? TensorInfo
                    mapOf(
                        "shape" to (info?.shape?.toList() ?: emptyList<Long>()),
                        "type" to (info?.type?.toString() ?: "unknown"),
                    )
                }
                result.success(
                    mapOf(
                        "ok" to true,
                        "inputName" to inputName,
                        "outputName" to outputName,
                        "inputs" to inputs,
                        "outputs" to outputs,
                    )
                )
            } catch (t: Throwable) {
                result.error("MODEL_CONTRACT_ERROR", t.message ?: "Inspection failed", null)
            }
        }
    }

    /**
     * Background removal.
     *
     * The ONNX session, the 1024x1024 pre-processing and the PNG encode all run
     * on a worker thread. Running them on the MethodChannel thread blocked the
     * platform UI thread for the whole inference and froze the app on its most
     * used action. Every callback is posted back to the main looper because
     * MethodChannel.Result is only safe to touch from there.
     */
    private fun handleRemoveBg(call: MethodCall, result: MethodChannel.Result) {
        val path = call.argument<String>("path")
        if (path.isNullOrBlank()) {
            result.error("INVALID_ARGS", "path is required", null)
            return
        }
        val inputFile = File(path)
        if (!inputFile.exists() || inputFile.length() <= 0L) {
            result.error("FILE_NOT_FOUND", "Input image does not exist", null)
            return
        }

        Thread {
            var image: Bitmap? = null
            var output: Bitmap? = null
            try {
                val source = decodeBitmap(path)
                if (source == null) {
                    postError(result, "DECODE_FAILED", "Unable to decode input image")
                    return@Thread
                }
                image = source

                val processed = synchronized(lock) { runInference(source) }
                if (processed == null) {
                    postError(result, "INFERENCE_FAILED", "BiRefNet inference failed")
                    return@Thread
                }
                output = processed

                val outputPath =
                    derivedOutputPath(path, "_nobg_${System.currentTimeMillis()}")
                FileOutputStream(outputPath).use { stream ->
                    if (!processed.compress(Bitmap.CompressFormat.PNG, 100, stream)) {
                        postError(result, "OUTPUT_INVALID", "Unable to encode BiRefNet output")
                        return@Thread
                    }
                }

                val outputFile = File(outputPath)
                val verified = BitmapFactory.decodeFile(outputPath)
                val valid = outputFile.exists() && outputFile.length() > 0L &&
                    verified != null && verified.width > 0 && verified.height > 0 &&
                    verified.hasAlpha()
                verified?.recycle()
                if (!valid) {
                    postError(result, "OUTPUT_INVALID", "BiRefNet output is invalid")
                    return@Thread
                }

                val width = processed.width
                val height = processed.height
                postSuccess(
                    result,
                    mapOf(
                        "ok" to true,
                        "outputPath" to outputPath,
                        "width" to width,
                        "height" to height,
                        "mode" to "birefnet_alpha_matting",
                    ),
                )
            } catch (t: Throwable) {
                Log.e(TAG, "BiRefNet removeBg failed", t)
                postError(
                    result,
                    "INFERENCE_FAILED",
                    t.message ?: "BiRefNet processing failed",
                )
            } finally {
                try { image?.recycle() } catch (_: Throwable) { }
                try { output?.recycle() } catch (_: Throwable) { }
            }
        }.start()
    }

    private fun postSuccess(result: MethodChannel.Result, value: Any?) {
        android.os.Handler(android.os.Looper.getMainLooper()).post {
            result.success(value)
        }
    }

    private fun postError(result: MethodChannel.Result, code: String, message: String?) {
        android.os.Handler(android.os.Looper.getMainLooper()).post {
            result.error(code, message, null)
        }
    }

    private fun runInference(image: Bitmap): Bitmap? {
        val current = session ?: return null
        val name = inputName ?: return null
        val outName = outputName ?: return null
        var tensor: OnnxTensor? = null
        var ortResult: OrtSession.Result? = null
        var resized: Bitmap? = null
        try {
            val width = inputWidth.coerceIn(1, MAX_IMAGE_DIM)
            val height = inputHeight.coerceIn(1, MAX_IMAGE_DIM)
            resized = Bitmap.createScaledBitmap(image, width, height, true)
            val pixels = IntArray(width * height)
            resized!!.getPixels(pixels, 0, width, 0, 0, width, height)
            val values = FloatArray(3 * width * height)
            val plane = width * height
            for (i in pixels.indices) {
                val red = ((pixels[i] shr 16) and 0xFF) / 255f
                val green = ((pixels[i] shr 8) and 0xFF) / 255f
                val blue = (pixels[i] and 0xFF) / 255f
                values[i] = (red - 0.485f) / 0.229f
                values[plane + i] = (green - 0.456f) / 0.224f
                values[2 * plane + i] = (blue - 0.406f) / 0.225f
            }
            tensor = OnnxTensor.createTensor(
                env,
                FloatBuffer.wrap(values),
                longArrayOf(1L, 3L, height.toLong(), width.toLong()),
            )
            ortResult = current.run(mapOf(name to tensor))
            val outputTensor = ortResult?.get(outName) as? OnnxTensor ?: return null
            val shape = outputTensor.info.shape
            validateMaskContract(outputTensor.info as TensorInfo)
            val outHeight = shape[2].toInt()
            val outWidth = shape[3].toInt()
            if (outWidth <= 0 || outHeight <= 0 || outWidth * outHeight > MAX_IMAGE_DIM * MAX_IMAGE_DIM) {
                return null
            }
            val buffer = outputTensor.floatBuffer ?: return null
            buffer.rewind()
            val count = outWidth * outHeight
            if (buffer.remaining() < count) return null
            val raw = FloatArray(count)
            buffer.get(raw)
            val finite = raw.filter { it.isFinite() }
            if (finite.size != raw.size) return null
            val mask = Bitmap.createBitmap(outWidth, outHeight, Bitmap.Config.ARGB_8888)
            try {
                val maskPixels = IntArray(count)
                for (i in raw.indices) {
                    // The official BiRefNet pipeline applies sigmoid to output_image.
                    val probability = sigmoid(raw[i])
                    val alpha = (probability * 255f).roundToInt().coerceIn(0, 255)
                    maskPixels[i] = alpha shl 24
                }
                mask.setPixels(maskPixels, 0, outWidth, 0, 0, outWidth, outHeight)
                val result = Bitmap.createBitmap(image.width, image.height, Bitmap.Config.ARGB_8888)
                val maskScaled = Bitmap.createScaledBitmap(mask, image.width, image.height, true)
                try {
                    val scaledMaskPixels = IntArray(image.width * image.height)
                    val imagePixels = IntArray(image.width * image.height)
                    image.getPixels(imagePixels, 0, image.width, 0, 0, image.width, image.height)
                    maskScaled.getPixels(
                        scaledMaskPixels,
                        0,
                        image.width,
                        0,
                        0,
                        image.width,
                        image.height,
                    )
                    for (i in imagePixels.indices) {
                        imagePixels[i] = (((scaledMaskPixels[i] ushr 24) and 0xFF) shl 24) or
                            (imagePixels[i] and 0x00FFFFFF)
                    }
                    result.setPixels(imagePixels, 0, image.width, 0, 0, image.width, image.height)
                    return result
                } catch (t: Throwable) {
                    result.recycle()
                    throw t
                } finally {
                    if (maskScaled !== mask) maskScaled.recycle()
                }
            } finally {
                mask.recycle()
            }
        } finally {
            try { ortResult?.close() } catch (_: Throwable) { }
            try { tensor?.close() } catch (_: Throwable) { }
            try { resized?.recycle() } catch (_: Throwable) { }
        }
    }

    private fun decodeBitmap(path: String): Bitmap? {
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeFile(path, bounds)
        if (bounds.outWidth <= 0 || bounds.outHeight <= 0) return null
        var sample = 1
        while (bounds.outWidth / sample > MAX_IMAGE_DIM || bounds.outHeight / sample > MAX_IMAGE_DIM) {
            sample *= 2
        }
        return BitmapFactory.decodeFile(
            path,
            BitmapFactory.Options().apply {
                inSampleSize = sample
                inPreferredConfig = Bitmap.Config.ARGB_8888
            },
        )
    }

    private fun dimensionOrDefault(value: Long): Int =
        if (value > 0L) value.toInt() else DEFAULT_SIZE

    private fun sigmoid(value: Float): Float =
        (1.0 / (1.0 + exp(-value.toDouble()))).toFloat()

    private fun handleUnload(result: MethodChannel.Result) {
        synchronized(lock) {
            try { session?.close() } catch (_: Throwable) { }
            session = null
            inputName = null
            outputName = null
        }
        result.success(true)
    }

    private class ContractException(message: String) : IllegalStateException(message)
}
