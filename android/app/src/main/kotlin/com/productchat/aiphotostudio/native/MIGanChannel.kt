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
import java.nio.ByteBuffer
import java.nio.ByteOrder

/**
 * MI-GAN ONNX Pipeline bridge.
 *
 * IMPORTANT:
 * MI-GAN is an inpainting/object-removal model.
 * It is NOT an alpha-matting/background-removal model.
 *
 * Official ONNX pipeline contract:
 *   image -> uint8 RGB
 *   mask  -> uint8 grayscale/binary
 *   output -> processed RGB image
 */
class MIGanChannel(
    private val context: android.content.Context,
) : MethodChannel.MethodCallHandler {

    companion object {
        const val CHANNEL = "com.productchat/migan"

        private const val MAX_IMAGE_DIM = 4096
        private const val TAG = "MIGanChannel"
    }

    private val lock = Any()

    private val env: OrtEnvironment by lazy(
        LazyThreadSafetyMode.SYNCHRONIZED
    ) {
        OrtEnvironment.getEnvironment()
    }

    private var session: OrtSession? = null

    private var imageInputName: String? = null
    private var maskInputName: String? = null

    override fun onMethodCall(
        call: MethodCall,
        result: MethodChannel.Result,
    ) {
        when (call.method) {
            "loadModel" ->
                handleLoadModel(call, result)

            "inspectContract" ->
                handleInspectContract(result)

            "isLoaded" ->
                synchronized(lock) {
                    result.success(
                        session != null &&
                            imageInputName != null &&
                            maskInputName != null
                    )
                }

            "inpaint" ->
                handleInpaint(call, result)

            // Backward-compatible alias.
            // It still requires image + mask.
            "removeBg" ->
                handleInpaint(call, result)

            "unloadModel" ->
                handleUnload(result)

            else ->
                result.notImplemented()
        }
    }

    private fun handleLoadModel(
        call: MethodCall,
        result: MethodChannel.Result,
    ) {
        val modelPath =
            call.argument<String>("modelPath")

        if (modelPath.isNullOrBlank()) {
            result.error(
                "NO_MODEL",
                "modelPath is required",
                null,
            )
            return
        }

        val modelFile = File(modelPath)

        if (!modelFile.exists() ||
            modelFile.length() <= 0L
        ) {
            result.error(
                "MODEL_NOT_FOUND",
                "MI-GAN model does not exist: $modelPath",
                null,
            )
            return
        }

        try {
            val options =
                OrtSession.SessionOptions().apply {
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
                            "0",
                        )
                    } catch (_: Throwable) {
                    }

                    // Do not make NNAPI mandatory.
                    try {
                        addNnapi()
                    } catch (t: Throwable) {
                        Log.w(
                            TAG,
                            "NNAPI unavailable; CPU will be used",
                        )
                    }
                }

            synchronized(lock) {
                session?.close()

                session = null
                imageInputName = null
                maskInputName = null

                val newSession =
                    env.createSession(
                        modelPath,
                        options,
                    )

                val names =
                    newSession.inputNames.toList()

                if (names.size < 2) {
                    newSession.close()

                    result.error(
                        "INVALID_MODEL",
                        "MI-GAN ONNX Pipeline must expose image and mask inputs. Found ${names.size}.",
                        null,
                    )
                    return
                }

                val imageName =
                    findInputName(
                        names,
                        listOf("image", "img", "rgb"),
                    )

                val maskName =
                    findInputName(
                        names,
                        listOf("mask", "matte"),
                    )

                if (imageName == null ||
                    maskName == null ||
                    imageName == maskName
                ) {
                    newSession.close()

                    result.error(
                        "INVALID_MODEL_CONTRACT",
                        "Could not identify separate image and mask inputs. Inputs=$names",
                        null,
                    )
                    return
                }

                validateImageInput(
                    newSession,
                    imageName,
                )

                validateMaskInput(
                    newSession,
                    maskName,
                )

                val outputName = newSession.outputNames.firstOrNull()
                    ?: throw IllegalStateException(
                        "MI-GAN model has no output tensor"
                    )
                validateOutputContract(newSession, outputName)

                session = newSession
                imageInputName = imageName
                maskInputName = maskName

                result.success(
                    mapOf(
                        "ok" to true,
                        "imageInput" to imageName,
                        "maskInput" to maskName,
                        "inputs" to names,
                        "outputs" to
                            newSession.outputNames.toList(),
                    )
                )
            }
        } catch (t: Throwable) {
            Log.e(
                TAG,
                "MI-GAN model loading failed",
                t,
            )

            synchronized(lock) {
                session?.close()
                session = null
                imageInputName = null
                maskInputName = null
            }

            result.error(
                "LOAD_ERROR",
                t.message ?: "Unable to load MI-GAN",
                null,
            )
        }
    }

    private fun findInputName(
        names: List<String>,
        keywords: List<String>,
    ): String? {
        return names.firstOrNull { name ->
            val lower =
                name.lowercase()

            keywords.any {
                lower.contains(it)
            }
        }
    }

    private fun validateImageInput(
        current: OrtSession,
        name: String,
    ) {
        val info =
            current.inputInfo[name]?.info
                as? TensorInfo
                ?: throw IllegalStateException(
                    "Image input is not a tensor: $name"
                )

        if (info.type != OnnxJavaType.UINT8) {
            throw IllegalStateException(
                "Image input must be UINT8. Got ${info.type}"
            )
        }

        val shape = info.shape

        if (shape.size != 4) {
            throw IllegalStateException(
                "Image input must be 4D. Got ${shape.contentToString()}"
            )
        }

        if (shape[0] > 0 && shape[0] != 1L) {
            throw IllegalStateException(
                "Image batch must be 1. Got ${shape[0]}"
            )
        }

        if (shape[1] > 0 && shape[1] != 3L) {
            throw IllegalStateException(
                "Image input must have 3 channels. Got ${shape[1]}"
            )
        }
    }

    private fun validateMaskInput(
        current: OrtSession,
        name: String,
    ) {
        val info =
            current.inputInfo[name]?.info
                as? TensorInfo
                ?: throw IllegalStateException(
                    "Mask input is not a tensor: $name"
                )

        if (info.type != OnnxJavaType.UINT8) {
            throw IllegalStateException(
                "Mask input must be UINT8. Got ${info.type}"
            )
        }

        val shape = info.shape

        if (shape.size != 4) {
            throw IllegalStateException(
                "Mask input must be 4D. Got ${shape.contentToString()}"
            )
        }

        if (shape[0] > 0 && shape[0] != 1L) {
            throw IllegalStateException(
                "Mask batch must be 1. Got ${shape[0]}"
            )
        }

        if (shape[1] > 0 && shape[1] != 1L) {
            throw IllegalStateException(
                "Mask input must have one channel. Got ${shape[1]}"
            )
        }
    }

    private fun handleInspectContract(
        result: MethodChannel.Result,
    ) {
        synchronized(lock) {
            val current =
                session
                    ?: run {
                        result.error(
                            "NO_SESSION",
                            "MI-GAN model is not loaded",
                            null,
                        )
                        return
                    }

            try {
                val inputs =
                    current.inputNames.associateWith { name ->
                        val info =
                            current.inputInfo[name]
                                ?.info as? TensorInfo

                        mapOf(
                            "shape" to
                                (
                                    info?.shape
                                        ?.toList()
                                        ?: emptyList<Long>()
                                    ),
                            "type" to
                                (
                                    info?.type
                                        ?.toString()
                                        ?: "unknown"
                                    ),
                        )
                    }

                val outputs =
                    current.outputNames.associateWith { name ->
                        val info =
                            current.outputInfo[name]
                                ?.info as? TensorInfo

                        mapOf(
                            "shape" to
                                (
                                    info?.shape
                                        ?.toList()
                                        ?: emptyList<Long>()
                                    ),
                            "type" to
                                (
                                    info?.type
                                        ?.toString()
                                        ?: "unknown"
                                    ),
                        )
                    }

                result.success(
                    mapOf(
                        "ok" to true,
                        "imageInput" to imageInputName,
                        "maskInput" to maskInputName,
                        "inputs" to inputs,
                        "outputs" to outputs,
                    )
                )
            } catch (t: Throwable) {
                result.error(
                    "INSPECT_ERROR",
                    t.message ?: "Inspection failed",
                    null,
                )
            }
        }
    }

    private fun validateOutputContract(
        current: OrtSession,
        name: String,
    ) {
        val info = current.outputInfo[name]?.info as? TensorInfo
            ?: throw IllegalStateException(
                "MI-GAN output is not a tensor: $name"
            )
        val shape = info.shape
        if (info.type != OnnxJavaType.UINT8) {
            throw IllegalStateException(
                "MI-GAN output must be UINT8. Got ${info.type}"
            )
        }
        if (shape.size != 4 ||
            (shape[0] > 0L && shape[0] != 1L) ||
            (shape[1] > 0L && shape[1] != 3L)
        ) {
            throw IllegalStateException(
                "MI-GAN output must be [1,3,H,W]. Got ${shape.contentToString()}"
            )
        }
    }

    private fun handleInpaint(
        call: MethodCall,
        result: MethodChannel.Result,
    ) {
        val imagePath =
            call.argument<String>("imagePath")
                ?: call.argument<String>("path")

        val maskPath =
            call.argument<String>("maskPath")

        if (imagePath.isNullOrBlank() ||
            maskPath.isNullOrBlank()
        ) {
            result.error(
                "INVALID_ARGS",
                "imagePath and maskPath are required",
                null,
            )
            return
        }

        val imageFile =
            File(imagePath)

        val maskFile =
            File(maskPath)

        if (!imageFile.exists()) {
            result.error(
                "FILE_NOT_FOUND",
                "Input image does not exist",
                null,
            )
            return
        }

        if (!maskFile.exists()) {
            result.error(
                "MASK_NOT_FOUND",
                "Mask does not exist",
                null,
            )
            return
        }

        // Inference runs on a worker thread: ONNX at 512x512 on the
        // MethodChannel thread blocked the platform UI thread and froze the
        // app. Every result callback is posted back to the main looper.
        Thread {
            try {
                val image =
                    decodeBitmap(imagePath)
                        ?: throw IllegalStateException(
                            "Unable to decode image"
                        )

                val mask =
                    decodeBitmap(maskPath)
                        ?: throw IllegalStateException(
                            "Unable to decode mask"
                        )

                val output =
                    synchronized(lock) {
                        runInference(
                            image,
                            mask,
                        )
                    }

                image.recycle()
                mask.recycle()

                if (output == null) {
                    postError(result, "INFERENCE_FAIL", "MI-GAN inference failed")
                    return@Thread
                }

                val outputPath =
                    derivedOutputPath(imagePath, "_migan")

                FileOutputStream(
                    outputPath
                ).use { stream ->
                    if (!output.compress(
                            Bitmap.CompressFormat.PNG,
                            100,
                            stream,
                        )
                    ) {
                        output.recycle()

                        postError(
                            result,
                            "EXPORT_FAIL",
                            "Unable to write MI-GAN output",
                        )
                        return@Thread
                    }
                }

                val width =
                    output.width

                val height =
                    output.height

                output.recycle()

                postSuccess(
                    result,
                    mapOf(
                        "ok" to true,
                        "outputPath" to outputPath,
                        "width" to width,
                        "height" to height,
                        "mode" to "migan_inpaint",
                    ),
                )
            } catch (t: Throwable) {
                Log.e(
                    TAG,
                    "MI-GAN inpaint failed",
                    t,
                )

                postError(
                    result,
                    "PROCESSING_ERROR",
                    t.message ?: "MI-GAN processing failed",
                )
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

    private fun runInference(
        image: Bitmap,
        mask: Bitmap,
    ): Bitmap? {
        val currentSession =
            session ?: return null

        val imageName =
            imageInputName ?: return null

        val maskName =
            maskInputName ?: return null

        var imageTensor:
            OnnxTensor? = null

        var maskTensor:
            OnnxTensor? = null

        var ortResult:
            OrtSession.Result? = null

        try {
            val width =
                image.width

            val height =
                image.height

            val resizedImage =
                Bitmap.createScaledBitmap(
                    image,
                    width,
                    height,
                    true,
                )

            val resizedMask =
                Bitmap.createScaledBitmap(
                    mask,
                    width,
                    height,
                    false,
                )

            val imageBuffer =
                createRgbBuffer(
                    resizedImage,
                    width,
                    height,
                )

            val maskBuffer =
                createMaskBuffer(
                    resizedMask,
                    width,
                    height,
                )

            imageTensor =
                OnnxTensor.createTensor(
                    env,
                    imageBuffer,
                    longArrayOf(
                        1,
                        3,
                        height.toLong(),
                        width.toLong(),
                    ),
                    OnnxJavaType.UINT8,
                )

            maskTensor =
                OnnxTensor.createTensor(
                    env,
                    maskBuffer,
                    longArrayOf(
                        1,
                        1,
                        height.toLong(),
                        width.toLong(),
                    ),
                    OnnxJavaType.UINT8,
                )

            ortResult =
                currentSession.run(
                    mapOf(
                        imageName to imageTensor,
                        maskName to maskTensor,
                    )
                )

            if (ortResult.size() == 0) {
                return null
            }

            val outputTensor =
                ortResult[0] as? OnnxTensor
                    ?: return null

            val shape =
                outputTensor.info.shape

            if (outputTensor.info.type != OnnxJavaType.UINT8) {
                throw IllegalStateException(
                    "MI-GAN output must be UINT8. Got ${outputTensor.info.type}"
                )
            }

            if (shape.size != 4 ||
                (shape[0] > 0L && shape[0] != 1L)
            ) {
                throw IllegalStateException(
                    "Unexpected output shape: ${shape.contentToString()}"
                )
            }

            val channels =
                shape[1].toInt()

            val outHeight =
                shape[2].toInt()

            val outWidth =
                shape[3].toInt()

            if (channels != 3) {
                throw IllegalStateException(
                    "MI-GAN output must be RGB. Got channels=$channels"
                )
            }

            if (outWidth <= 0 ||
                outHeight <= 0
            ) {
                return null
            }

            val outputSize =
                outWidth * outHeight

            val buffer =
                outputTensor.byteBuffer
                    ?: return null

            buffer.rewind()

            val expected =
                outputSize * 3

            if (buffer.remaining() < expected) {
                throw IllegalStateException(
                    "Output tensor is smaller than expected"
                )
            }

            val bytes =
                ByteArray(expected)

            buffer.get(bytes)

            val out =
                Bitmap.createBitmap(
                    outWidth,
                    outHeight,
                    Bitmap.Config.ARGB_8888,
                )

            val pixels =
                IntArray(outputSize)

            for (i in 0 until outputSize) {
                val r =
                    bytes[i]
                        .toInt() and 0xFF

                val g =
                    bytes[outputSize + i]
                        .toInt() and 0xFF

                val b =
                    bytes[2 * outputSize + i]
                        .toInt() and 0xFF

                pixels[i] =
                    (255 shl 24) or
                        (r shl 16) or
                        (g shl 8) or
                        b
            }

            out.setPixels(
                pixels,
                0,
                outWidth,
                0,
                0,
                outWidth,
                outHeight,
            )

            if (resizedImage !== image) {
                resizedImage.recycle()
            }

            if (resizedMask !== mask) {
                resizedMask.recycle()
            }

            if (out.width == image.width && out.height == image.height) {
                return out
            }

            val restored = Bitmap.createScaledBitmap(
                out,
                image.width,
                image.height,
                true,
            )
            out.recycle()
            return restored
        } catch (t: Throwable) {
            Log.e(
                TAG,
                "runInference failed",
                t,
            )
            return null
        } finally {
            try {
                ortResult?.close()
            } catch (_: Throwable) {
            }

            try {
                imageTensor?.close()
            } catch (_: Throwable) {
            }

            try {
                maskTensor?.close()
            } catch (_: Throwable) {
            }
        }
    }

    private fun createRgbBuffer(
        bitmap: Bitmap,
        width: Int,
        height: Int,
    ): ByteBuffer {
        val buffer =
            ByteBuffer.allocateDirect(
                width * height * 3
            ).order(
                ByteOrder.nativeOrder()
            )

        val pixels =
            IntArray(
                width * height
            )

        bitmap.getPixels(
            pixels,
            0,
            width,
            0,
            0,
            width,
            height,
        )

        // NCHW: R plane, G plane, B plane.
        for (i in pixels.indices) {
            buffer.put(
                ((pixels[i] shr 16) and 0xFF)
                    .toByte()
            )
        }

        for (i in pixels.indices) {
            buffer.put(
                ((pixels[i] shr 8) and 0xFF)
                    .toByte()
            )
        }

        for (i in pixels.indices) {
            buffer.put(
                (pixels[i] and 0xFF)
                    .toByte()
            )
        }

        buffer.rewind()
        return buffer
    }

    private fun createMaskBuffer(
        bitmap: Bitmap,
        width: Int,
        height: Int,
    ): ByteBuffer {
        val buffer =
            ByteBuffer.allocateDirect(
                width * height
            ).order(
                ByteOrder.nativeOrder()
            )

        val pixels =
            IntArray(
                width * height
            )

        bitmap.getPixels(
            pixels,
            0,
            width,
            0,
            0,
            width,
            height,
        )

        for (pixel in pixels) {
            val r =
                (pixel shr 16) and 0xFF

            val g =
                (pixel shr 8) and 0xFF

            val b =
                pixel and 0xFF

            val gray =
                (
                    0.299 * r +
                        0.587 * g +
                        0.114 * b
                    ).toInt()

            // Binary mask, INVERTED.
            //
            // The graph's convention is measured, not assumed: a fully white
            // mask returns the input unchanged (all-white changed 0.0 of 255 on
            // a textured test image) and a fully black one rewrites everything
            // (changed 74.6). So MI-GAN reads white as KEEP and black as
            // PAINT - the opposite of the "white is the hole" convention every
            // other tool in this app uses, where the mask painter brushes white
            // strokes and the OCR pass fills text boxes white.
            //
            // Without this inversion the whole app worked backwards. "Remove
            // this" repainted everything except the thing pointed at, and the
            // user's subject came back intact while the rest of the photo was
            // replaced with generated content.
            //
            // The inversion lives here, at the single point where the app's
            // masks become the model's tensor, so the three mask producers can
            // all keep the natural white-is-the-hole reading.
            buffer.put(
                if (gray >= 128) {
                    0.toByte()
                } else {
                    255.toByte()
                }
            )
        }

        buffer.rewind()
        return buffer
    }

    private fun decodeBitmap(
        path: String,
    ): Bitmap? {
        return try {
            val bounds =
                BitmapFactory.Options().apply {
                    inJustDecodeBounds = true
                }

            BitmapFactory.decodeFile(
                path,
                bounds,
            )

            if (bounds.outWidth <= 0 ||
                bounds.outHeight <= 0
            ) {
                return null
            }

            var sample = 1

            while (
                bounds.outWidth / sample >
                    MAX_IMAGE_DIM ||
                bounds.outHeight / sample >
                    MAX_IMAGE_DIM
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
                options,
            )
        } catch (t: Throwable) {
            Log.e(
                TAG,
                "decodeBitmap failed",
                t,
            )
            null
        }
    }

    private fun handleUnload(
        result: MethodChannel.Result,
    ) {
        synchronized(lock) {
            try {
                session?.close()
            } catch (_: Throwable) {
            }

            session = null
            imageInputName = null
            maskInputName = null
        }

        result.success(true)
    }
}
