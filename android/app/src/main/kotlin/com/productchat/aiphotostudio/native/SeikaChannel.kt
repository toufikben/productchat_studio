package com.productchat.aiphotostudio.native

import com.productchat.aiphotostudio.native.PatchMatchRemover
import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.util.Log
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.FileOutputStream

/**
 * SeikaChannel â€” the fast PatchMatch cut-out, and nothing else.
 *
 * ## What used to be here
 *
 * An ONNX Real-ESRGAN session with `loadModel`/`upscale`/`isLoaded`/
 * `unloadModel` around it. Every one of those methods had zero Dart callers:
 * upscaling moved to `UpscaleService` on LiteRT, where the graph is tiled,
 * the factor is honoured per tile, and both EDSR and Real-ESRGAN run through
 * the same bridge as the rest of the catalogue. This class kept a second,
 * untiled upscaler that nothing could reach â€” an ONNX session held in memory
 * for a code path that could not be entered.
 *
 * It was deleted rather than left as a fallback because a second upscaler that
 * no test exercises is a second set of resize arithmetic to get wrong, and the
 * one here had already been wrong once (a fixed x4 network silently answering
 * an x2 request).
 *
 * Inpainting is not here either. LaMa was retired twice over: its Places2
 * provenance is unresolved for commercial distribution, and MI-GAN does the
 * same job at 16.3MB instead of 107.8MB under an MIT licence.
 */
class SeikaChannel(private val context: Context) : MethodChannel.MethodCallHandler {

    companion object {
        const val CHANNEL = "com.productchat/seika"
        private const val TAG = "SeikaChannel"
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "removeBg" -> handleRemoveBg(call, result)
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

        // Seika handles the fast PatchMatch bridge only.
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
}
