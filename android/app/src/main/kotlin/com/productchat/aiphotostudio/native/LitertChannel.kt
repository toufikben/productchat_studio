package com.productchat.aiphotostudio.native

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.PorterDuff
import android.graphics.PorterDuffXfermode
import android.os.Handler
import android.os.Looper
import android.util.Log
import com.google.ai.edge.litert.Accelerator
import com.google.ai.edge.litert.CompiledModel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import kotlin.math.exp
import kotlin.math.roundToInt

/**
 * LitertChannel - one bridge for every `.tflite` model in the app.
 *
 * A single bridge rather than one per model, because a LiteRT `CompiledModel`
 * exposes the same contract for all of them: float32 in, float32 out, shape
 * fixed by the graph. What differs between NAFNet, EDSR, M-LSD, UniSal, depth
 * and the OCR pair is the tensor shape and the meaning of the output, not the
 * calling convention. Twelve near-identical Kotlin classes would be twelve
 * places for a threading or recycle bug to hide.
 *
 * ## Why the caller declares the shapes
 *
 * `CompiledModel` can report a tensor's type only by name
 * (`getInputTensorType(name)`), and neither it nor `TensorBuffer` exposes the
 * input or output *names*. There is therefore no way to enumerate shapes from
 * the graph alone. The Dart `LitertService` passes `inputShape`/`outputShape`
 * from the same registry that knows the preprocessing, so the shape is declared
 * once, next to the code that has to match it.
 *
 * ## Threading
 *
 * Inference runs on a worker thread and every result is posted back to the main
 * looper. `CompiledModel.run` blocks for tens to hundreds of milliseconds;
 * calling it on the MethodChannel thread froze the platform UI in every earlier
 * ONNX bridge in this app, and that mistake is not repeated here.
 *
 * ## Accelerators
 *
 * GPU first, CPU as the fallback. A device whose driver cannot compile the
 * graph must still produce a picture: CPU is slower, and a slow feature beats a
 * broken one. NPU is only used when the caller asks, because a vendor NPU
 * compiler that fails costs a long compile attempt before the same fallback.
 */
class LitertChannel : MethodChannel.MethodCallHandler {

    companion object {
        const val CHANNEL = "com.productchat/litert"
        private const val TAG = "LitertChannel"
    }

    /** A compiled graph plus the buffers it was allocated for. */
    private class Loaded(
        val model: CompiledModel,
        val inputShape: IntArray,
        val outputShape: IntArray,
        /** `nchw` or `nhwc` - which axis of [inputShape] holds the channels. */
        val inputLayout: String,
    ) {
        val nchw: Boolean
            get() = !inputLayout.equals("nhwc", ignoreCase = true)

        /**
         * Input geometry, read from whichever axis the layout says.
         *
         * This used to be read as `[1,C,H,W]` unconditionally, which is correct
         * for every LiteRT-converted graph and wrong for the TFLite-native ones.
         * Real-ESRGAN is declared `[1,128,128,3]` NHWC, so the bridge resized the
         * photo to 3x128 and fed the graph 128 "channels" of nonsense - a 128px
         * sliver of the photo stretched into the model's input. It failed, but
         * it could as easily have produced a plausible wrong image, and that is
         * worse.
         */
        val inputChannels: Int
            get() = (if (nchw) inputShape.getOrNull(1) else inputShape.getOrNull(3)) ?: 3

        val inputHeight: Int
            get() = (if (nchw) inputShape.getOrNull(2) else inputShape.getOrNull(1)) ?: 0

        val inputWidth: Int
            get() = (if (nchw) inputShape.getOrNull(3) else inputShape.getOrNull(2)) ?: 0

        /**
         * Output geometry as (channels, height, width), decided by the measured
         * float count rather than by assumption.
         *
         * The output layout is independent of the input's: Real-ESRGAN takes
         * NHWC and returns NCHW, so a session cannot carry one layout for both.
         * The truth is also knowable - the buffer has a fixed number of floats -
         * so both readings are tried and the one that matches is kept. A graph
         * whose output is not an image at all (`[10]`, a CTC sequence) reports
         * zero height and zero width, which the caller treats as "read it as a
         * tensor".
         */
        fun outputGeometry(floatCount: Int): Triple<Int, Int, Int> {
            // A two-axis declaration `[1,N]` is not an image at all - it is a
            // vector (a classifier's distribution). Zero height tells the caller
            // to read it as numbers, and the caller already has the float count.
            if (outputShape.size < 3) return Triple(1, 0, 0)
            if (outputShape.size == 3) {
                // `[1,H,W]`: a single-channel map.
                return Triple(1, outputShape[1], outputShape[2])
            }
            // Only planar placements are accepted: [buildBitmap] reads channel
            // c at offset c*plane, so an interleaved output would be decoded as
            // three ghost images rather than rejected. Every artifact in this
            // app returns NCHW or [1,H,W]; a future NHWC-output model must add
            // interleaved decoding here rather than silently pass this check.
            val candidates = listOf(
                Triple(outputShape[1], outputShape[2], outputShape[3]),
                Triple(outputShape[1], outputShape[2] * outputShape[3], 1),
            )
            for ((c, h, w) in candidates) {
                if (c > 0 && h > 0 && w > 0 && c.toLong() * h * w == floatCount.toLong()) {
                    return Triple(c, h, w)
                }
            }
            // Nothing fits: fall back to the declared NCHW reading so the caller
            // gets a size mismatch error rather than a silently wrong picture.
            return Triple(outputShape[1], outputShape[2], outputShape[3])
        }

        fun close() {
            try {
                model.close()
            } catch (t: Throwable) {
                Log.w(TAG, "close failed", t)
            }
        }
    }

    private val loaded = HashMap<String, Loaded>()
    private val lock = Any()

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "loadModel" -> handleLoad(call, result)
            "runImage" -> handleRunImage(call, result)
            "runTensor" -> handleRunTensor(call, result)
            "unloadModel" -> handleUnload(call, result)
            "isLoaded" -> {
                val id = call.argument<String>("modelId")
                synchronized(lock) {
                    result.success(id != null && loaded.containsKey(id))
                }
            }
            else -> result.notImplemented()
        }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // Load
    // ─────────────────────────────────────────────────────────────────────────

    private fun handleLoad(call: MethodCall, result: MethodChannel.Result) {
        val modelId = call.argument<String>("modelId")
        val path = call.argument<String>("path")
        val accelerator = call.argument<String>("accelerator") ?: "gpu"
        val precision = call.argument<String>("precision") ?: "auto"
        val inputShape = call.argument<List<Int>>("inputShape")
        val outputShape = call.argument<List<Int>>("outputShape")

        if (modelId.isNullOrBlank() || path.isNullOrBlank()) {
            result.error("INVALID_ARGS", "modelId and path are required", null)
            return
        }
        if (inputShape.isNullOrEmpty() || outputShape.isNullOrEmpty()) {
            result.error("INVALID_ARGS", "inputShape and outputShape are required", null)
            return
        }
        val file = File(path)
        if (!file.exists() || file.length() <= 0L) {
            result.error("FILE_NOT_FOUND", "Model file does not exist", null)
            return
        }

        val inShape = inputShape.toIntArray()
        val outShape = outputShape.toIntArray()
        // The layout decides how the shape is read, so it has to be stored with
        // the session rather than passed per call: the two call sites would
        // otherwise each have to know it, and one of them would drift.
        val layout = call.argument<String>("inputLayout") ?: "nchw"

        Thread {
            try {
                synchronized(lock) {
                    loaded.remove(modelId)?.close()
                }

                val model = compile(file, accelerator, precision)

                synchronized(lock) {
                    loaded[modelId] = Loaded(model, inShape, outShape, layout)
                }

                post {
                    result.success(
                        mapOf(
                            "ok" to true,
                            "modelId" to modelId,
                            "inputShape" to inShape.toList(),
                            "outputShape" to outShape.toList(),
                        ),
                    )
                }
            } catch (t: Throwable) {
                Log.e(TAG, "loadModel $modelId failed", t)
                post { result.error("LOAD_ERROR", t.message ?: "load failed", null) }
            }
        }.start()
    }

    /**
     * Compiles [file] for the requested accelerator, falling back to CPU.
     *
     * `precision=accurate` forces FP32 compute. It is mandatory for graphs whose
     * intermediate values exceed the FP16 range: the Mali delegate computes in
     * FP16 regardless of the model's own dtype, so a FP16 graph with wide
     * activations silently produces garbage rather than failing loudly.
     */
    private fun compile(
        file: File,
        accelerator: String,
        precision: String,
    ): CompiledModel {
        fun optionsFor(accel: Accelerator): CompiledModel.Options {
            val options = CompiledModel.Options(accel)
            // GPU options only on a GPU session: setting them on CPU
            // options makes LiteRT 2.4 reject the compile, which silently
            // killed every CPU fallback/retry for accurate-precision
            // graphs (measured: the deblur tile-sanity CPU rerun never
            // produced a pixel - output byte-identical to the GPU run).
            val gpuPrecision = if (accel == Accelerator.GPU) when (precision.lowercase()) {
                "accurate" -> CompiledModel.GpuOptions.Precision.FP32
                "fast" -> CompiledModel.GpuOptions.Precision.FP16
                else -> null
            } else null
            if (gpuPrecision != null) {
                options.gpuOptions = CompiledModel.GpuOptions(precision = gpuPrecision)
            }
            return options
        }

        val requested = when (accelerator.lowercase()) {
            "npu" -> Accelerator.NPU
            "cpu" -> Accelerator.CPU
            else -> Accelerator.GPU
        }

        return try {
            CompiledModel.create(file.absolutePath, optionsFor(requested))
        } catch (t: Throwable) {
            if (requested == Accelerator.CPU) throw t
            Log.w(TAG, "compile on $requested failed, retrying CPU", t)
            CompiledModel.create(file.absolutePath, optionsFor(Accelerator.CPU))
        }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // Run: image in, image (or mask) out
    // ─────────────────────────────────────────────────────────────────────────

    private fun handleRunImage(call: MethodCall, result: MethodChannel.Result) {
        val modelId = call.argument<String>("modelId")
        val inputPath = call.argument<String>("path")
        val outputPath = call.argument<String>("outputPath")
        val inputLayout = call.argument<String>("inputLayout") ?: "nchw"
        // How to map raw output floats to 8-bit pixels:
        //   "unit"   - the graph already emits 0..1 (most LiteRT image models)
        //   "signed" - the graph emits -1..1
        //   "auto"   - normalise by the observed min/max
        //   "alpha"  - single channel, keep it as a matte
        val outputMode = call.argument<String>("outputMode") ?: "unit"
        // Skip the resize back to source resolution for models whose output is a
        // full-resolution replacement image (upscalers return a LARGER image).
        val restoreSize = call.argument<Boolean>("restoreSize") ?: false
        val alphaSuffix = call.argument<Boolean>("alphaFromLuma") ?: false
        // Per-channel normalisation applied after the 0..1 rescale. Depth and
        // the OCR graphs are trained on ImageNet statistics, so feeding them
        // raw 0..1 values shifts every activation; the graph still runs and
        // returns a plausible-looking but wrong map, which is worse than an
        // error because nothing flags it.
        val inputMean = call.argument<List<Double>>("inputMean")
        val inputStd = call.argument<List<Double>>("inputStd")
        // Channel order and input range, both of which differ per model.
        //
        // Everything in the catalogue until now was RGB on 0..1, so the bridge
        // hardcoded both. YuNet is not: it was trained on BGR byte values, and
        // feeding it RGB 0..1 does not error - it produces confident but wrong
        // face boxes, which is the worst failure mode because nothing flags it.
        //
        // `inputColor` is "rgb" or "bgr"; `inputScale` is the multiplier applied
        // to the 0..255 byte before any mean/std, so 1/255 for a 0..1 graph (the
        // default) and 1 for one that expects raw bytes.
        val inputColor = (call.argument<String>("inputColor") ?: "rgb").lowercase()
        val inputScale = call.argument<Double>("inputScale") ?: (1.0 / 255.0)

        if (modelId.isNullOrBlank() || inputPath.isNullOrBlank() || outputPath.isNullOrBlank()) {
            result.error("INVALID_ARGS", "modelId, path and outputPath are required", null)
            return
        }
        val inputFile = File(inputPath)
        if (!inputFile.exists() || inputFile.length() <= 0L) {
            result.error("FILE_NOT_FOUND", "Input image does not exist", null)
            return
        }

        Thread {
            var source: Bitmap? = null
            var scaled: Bitmap? = null
            var produced: Bitmap? = null
            var written: Bitmap? = null
            try {
                val entry = synchronized(lock) { loaded[modelId] }
                    ?: run {
                        post { result.error("MODEL_NOT_LOADED", "Load the model first", null) }
                        return@Thread
                    }

                val inC = entry.inputChannels
                val h = entry.inputHeight
                val w = entry.inputWidth
                if (h <= 0 || w <= 0) {
                    post {
                        result.error(
                            "BAD_SHAPE",
                            "inputShape must be [1,C,H,W] or [1,H,W,C], " +
                                "got ${entry.inputShape.toList()}",
                            null,
                        )
                    }
                    return@Thread
                }

                // Decode no smaller than the graph input: decoding a 4000px photo
                // to feed a 256px graph wastes time and memory, and decoding
                // *below* the graph size then upscaling throws away the detail
                // the model is meant to restore.
                val bmp = decodeBitmap(inputPath, maxOf(w, h))
                    ?: run {
                        post { result.error("DECODE_FAIL", "Cannot decode image", null) }
                        return@Thread
                    }
                source = bmp

                // A fixed-shape graph needs an exact size. Resize with filtering
                // so the resample does not add aliasing the model would then
                // "restore" as false detail.
                val resized = if (bmp.width == w && bmp.height == h) {
                    bmp
                } else {
                    Bitmap.createScaledBitmap(bmp, w, h, true)
                }
                if (resized !== bmp) scaled = resized

                val floats = toFloatArray(
                    resized, w, h, inC, inputLayout, inputMean, inputStd,
                    inputColor, inputScale.toFloat(),
                )
                val outFloats = runFloatAll(entry, floats).data

                // The output layout is decided by the buffer's real size, not by
                // the input's: Real-ESRGAN takes NHWC and returns NCHW.
                val (outC, outH, outW) = entry.outputGeometry(outFloats.size)
                if (outH <= 0 || outW <= 0) {
                    post {
                        result.error(
                            "BAD_SHAPE",
                            "outputShape must be [1,C,H,W] or [1,H,W], " +
                                "got ${entry.outputShape.toList()}",
                            null,
                        )
                    }
                    return@Thread
                }
                val expected = outC * outH * outW
                if (outFloats.size < expected) {
                    post {
                        result.error(
                            "SHAPE_MISMATCH",
                            "Expected $expected floats, got ${outFloats.size}",
                            null,
                        )
                    }
                    return@Thread
                }

                produced = buildBitmap(outFloats, outC, outH, outW, outputMode)
                if (produced == null) {
                    post { result.error("OUTPUT_MODE", "Unknown outputMode $outputMode", null) }
                    return@Thread
                }

                // Single-channel output is either a matte to composite or a map
                // to hand back as data, and only `alphaSuffix` distinguishes
                // them. `outC == 1` alone is not enough: depth, saliency and the
                // OCR detector are all single-channel and all are data.
                written = when {
                    outC == 1 && alphaSuffix -> applyMatteToSource(bmp, produced)
                    // A single-channel map is data, not a matte. Compositing it
                    // back onto the source destroys it: the map carries its
                    // value in RGB (greyscale modes) with alpha at 255, so
                    // DST_IN keeps every pixel and the caller gets the
                    // *original photo* instead of the map. That failure is
                    // silent - the file is a valid image and the size is
                    // right - and it made depth and saliency read the photo's
                    // red channel as if it were model output. Scale the
                    // geometry and leave the values alone.
                    restoreSize && (produced.width != bmp.width || produced.height != bmp.height) ->
                        Bitmap.createScaledBitmap(
                            produced, bmp.width, bmp.height, true,
                        )
                    else -> produced
                }

                FileOutputStream(outputPath).use { stream ->
                    if (!written.compress(Bitmap.CompressFormat.PNG, 100, stream)) {
                        post { result.error("EXPORT_FAIL", "Cannot write output", null) }
                        return@Thread
                    }
                }

                val outFile = File(outputPath)
                if (!outFile.exists() || outFile.length() <= 0L) {
                    post { result.error("EXPORT_FAIL", "Output was not created", null) }
                    return@Thread
                }

                val fw = written.width
                val fh = written.height
                post {
                    result.success(
                        mapOf(
                            "ok" to true,
                            "outputPath" to outputPath,
                            "width" to fw,
                            "height" to fh,
                        ),
                    )
                }
            } catch (t: Throwable) {
                Log.e(TAG, "runImage $modelId failed", t)
                post { result.error("INFERENCE_ERROR", t.message ?: "inference failed", null) }
            } finally {
                // Recycle only what this method created. `source` is re-read from
                // disk per call, so it is ours; the guards keep a shared bitmap
                // from being recycled twice.
                if (written != null && written !== produced) written.recycleSafely()
                if (produced != null) produced.recycleSafely()
                if (scaled != null) scaled.recycleSafely()
                if (source != null) source.recycleSafely()
            }
        }.start()
    }

    // ─────────────────────────────────────────────────────────────────────────
    // Run: image in, raw float tensor out
    // ─────────────────────────────────────────────────────────────────────────

    /**
     * Runs an image through a graph and returns the raw output tensor.
     *
     * [handleRunImage] exists to turn a graph's output back into a picture. Some
     * graphs do not produce a picture at all: a text recogniser emits a
     * probability distribution over an alphabet for each of a sequence of
     * columns, and squashing that into a bitmap would throw away the only thing
     * it says. The alternative was a second channel per model family, which
     * would have put the OCR decoding rules in Kotlin and split the shape
     * knowledge this bridge already owns across two languages.
     *
     * The tensor is returned as a flat `FloatArray` plus its shape; the caller
     * interprets it. Nothing here knows what a character is.
     */
    private fun handleRunTensor(call: MethodCall, result: MethodChannel.Result) {
        val modelId = call.argument<String>("modelId")
        val inputPath = call.argument<String>("path")
        val inputLayout = call.argument<String>("inputLayout") ?: "nchw"
        val inputMean = call.argument<List<Double>>("inputMean")
        val inputStd = call.argument<List<Double>>("inputStd")
        // Same two knobs as `runTensor`. Both paths must honour them: a model
        // run through this one would otherwise silently receive RGB 0..1 when it
        // expects BGR bytes, and produce confident, wrong numbers.
        val inputColor = (call.argument<String>("inputColor") ?: "rgb").lowercase()
        val inputScale = call.argument<Double>("inputScale") ?: (1.0 / 255.0)
        // Optional exact output geometry. A CTC recogniser's width depends on
        // the input's aspect ratio, so the caller computes the resize and states
        // it rather than letting the graph's declared shape decide.
        val overrideHeight = call.argument<Int>("height")
        val overrideWidth = call.argument<Int>("width")

        if (modelId.isNullOrBlank() || inputPath.isNullOrBlank()) {
            result.error("INVALID_ARGS", "modelId and path are required", null)
            return
        }
        val inputFile = File(inputPath)
        if (!inputFile.exists() || inputFile.length() <= 0L) {
            result.error("FILE_NOT_FOUND", "Input image does not exist", null)
            return
        }

        Thread {
            var source: Bitmap? = null
            var scaled: Bitmap? = null
            try {
                val entry = synchronized(lock) { loaded[modelId] }
                    ?: run {
                        post { result.error("MODEL_NOT_LOADED", "Load the model first", null) }
                        return@Thread
                    }

                val inC = entry.inputChannels
                val h = overrideHeight ?: entry.inputHeight
                val w = overrideWidth ?: entry.inputWidth
                if (h <= 0 || w <= 0) {
                    post {
                        result.error("BAD_SHAPE", "Cannot determine input size", null)
                    }
                    return@Thread
                }

                val bmp = decodeBitmap(inputPath, maxOf(w, h))
                    ?: run {
                        post { result.error("DECODE_FAIL", "Cannot decode image", null) }
                        return@Thread
                    }
                source = bmp

                val resized = if (bmp.width == w && bmp.height == h) {
                    bmp
                } else {
                    Bitmap.createScaledBitmap(bmp, w, h, true)
                }
                if (resized !== bmp) scaled = resized

                val floats = toFloatArray(
                    resized, w, h, inC, inputLayout, inputMean, inputStd,
                    inputColor, inputScale.toFloat(),
                )
                val out = runFloatAll(entry, floats)

                post {
                    result.success(
                        mapOf(
                            "ok" to true,
                            "data" to out.data,
                            // One entry per output buffer. A single-output graph
                            // reports one size, which the Dart side ignores; a
                            // multi-output graph like YuNet uses them to find its
                            // twelve heads, because LiteRT exposes no names or
                            // shapes and position in the list is not a stable
                            // contract.
                            "sizes" to out.sizes,
                            "shape" to entry.outputShape.toList(),
                        ),
                    )
                }
            } catch (t: Throwable) {
                Log.e(TAG, "runTensor $modelId failed", t)
                post { result.error("INFERENCE_ERROR", t.message ?: "inference failed", null) }
            } finally {
                if (scaled != null) scaled.recycleSafely()
                if (source != null) source.recycleSafely()
            }
        }.start()
    }

    private fun handleUnload(call: MethodCall, result: MethodChannel.Result) {
        val modelId = call.argument<String>("modelId")
        try {
            synchronized(lock) {
                if (modelId.isNullOrBlank()) {
                    loaded.values.forEach { it.close() }
                    loaded.clear()
                } else {
                    loaded.remove(modelId)?.close()
                }
            }
            result.success(true)
        } catch (t: Throwable) {
            result.error("UNLOAD_ERROR", t.message, null)
        }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // Tensor plumbing
    // ─────────────────────────────────────────────────────────────────────────

    /// A concatenated output plus the size of each buffer it was built from.
    ///
    /// The sizes are the only structure LiteRT exposes: no shape enumeration, no
    /// tensor names. A caller with a multi-output graph recovers its heads from
    /// them, and a caller with one output ignores them.
    private class TensorOut(val data: FloatArray, val sizes: List<Int>)

    private fun runFloatAll(entry: Loaded, input: FloatArray): TensorOut {
        val expected = entry.inputShape.fold(1) { a, b -> a * b }
        if (input.size != expected) {
            throw IllegalStateException(
                "Input has ${input.size} floats, graph expects $expected",
            )
        }
        val inputs = entry.model.createInputBuffers()
        val outputs = entry.model.createOutputBuffers()
        try {
            inputs[0].writeFloat(input)
            entry.model.run(inputs, outputs)
            val parts = outputs.map { it.readFloat() }
            if (parts.isEmpty()) {
                throw IllegalStateException("Graph produced no output buffers")
            }
            if (parts.size == 1) {
                return TensorOut(parts[0], listOf(parts[0].size))
            }
            val total = parts.sumOf { it.size }
            val joined = FloatArray(total)
            var at = 0
            for (part in parts) {
                part.copyInto(joined, at)
                at += part.size
            }
            return TensorOut(joined, parts.map { it.size })
        } finally {
            // Buffers are per-call: holding them across calls would pin a second
            // copy of the graph's activations and double the peak memory.
            inputs.forEach { runCatching { it.close() } }
            outputs.forEach { runCatching { it.close() } }
        }
    }

    private fun toFloatArray(
        bmp: Bitmap,
        w: Int,
        h: Int,
        channels: Int,
        layout: String,
        mean: List<Double>?,
        std: List<Double>?,
        color: String = "rgb",
        scale: Float = 1f / 255f,
    ): FloatArray {
        val plane = w * h
        val px = IntArray(plane)
        bmp.getPixels(px, 0, w, 0, 0, w, h)
        val out = FloatArray(channels * plane)
        val nchw = layout.equals("nchw", ignoreCase = true)
        val bgr = color.equals("bgr", ignoreCase = true)

        // M-LSD takes a constant fourth "ones" channel, scaled the same way as
        // RGB so it lands on the value the reference implementation uses. It is
        // derived from `scale` rather than hardcoded: a graph expecting raw
        // bytes needs 1 here, not (1/127.5)-1.
        val fourth = (scale * 255f / 127.5f) - 1f

        // When mean/std are supplied the graph expects ImageNet-style
        // normalisation: rescale to 0..1, then (v - mean) / std per channel.
        // When they are absent the graph expects raw 0..1 (NAFNet, EDSR, the
        // MediaPipe models).
        val normalise = mean != null && std != null && mean.size >= 3 &&
            std.size >= 3
        val m0 = mean?.getOrNull(0)?.toFloat() ?: 0f
        val m1 = mean?.getOrNull(1)?.toFloat() ?: 0f
        val m2 = mean?.getOrNull(2)?.toFloat() ?: 0f
        val s0 = std?.getOrNull(0)?.toFloat()?.takeIf { it != 0f } ?: 1f
        val s1 = std?.getOrNull(1)?.toFloat()?.takeIf { it != 0f } ?: 1f
        val s2 = std?.getOrNull(2)?.toFloat()?.takeIf { it != 0f } ?: 1f

        for (i in 0 until plane) {
            val p = px[i]
            // Bytes first, then `scale`. Splitting it this way means a graph
            // that expects raw 0..255 (YuNet) and one that expects 0..1 (every
            // other model here) use the same code path with a different scale,
            // rather than a boolean that changes the arithmetic.
            var r = ((p shr 16) and 0xFF) * scale
            var g = ((p shr 8) and 0xFF) * scale
            var b = (p and 0xFF) * scale
            if (normalise) {
                r = (r - m0) / s0
                g = (g - m1) / s1
                b = (b - m2) / s2
            }
            // BGR graphs read channel 0 as blue. Swapping the values rather than
            // the write order keeps the branch out of the inner loop's hot part.
            if (bgr) {
                val t = r
                r = b
                b = t
            }
            if (nchw) {
                out[i] = r
                out[plane + i] = g
                out[2 * plane + i] = b
                if (channels > 3) out[3 * plane + i] = fourth
            } else {
                out[channels * i] = r
                out[channels * i + 1] = g
                out[channels * i + 2] = b
                if (channels > 3) out[channels * i + 3] = fourth
            }
        }
        return out
    }

    /**
     * Logistic squash of a raw logit into 0..1.
     *
     * Written with an explicit branch rather than `exp()` alone because the
     * graphs here emit values as low as -900 (MLSD) and `exp(900)` overflows a
     * Float to infinity: `1/(1+inf)` is the right answer (0) but `exp()` raising
     * a floating-point exception on the way is not worth relying on. Both tails
     * saturate, which is exactly what a sigmoid is for.
     */
    private fun sigmoid(x: Float): Float = when {
        x >= 20f -> 1f
        x <= -20f -> 0f
        else -> 1f / (1f + exp(-x))
    }

    /**
     * Turns raw graph output into a bitmap.
     *
     * A 1-channel output becomes a white image carrying the value in its alpha
     * channel, so [applyMatteToSource] can reuse the same smoothing path as the
     * ONNX matting bridges instead of inventing a second one.
     */
    private fun buildBitmap(
        floats: FloatArray,
        channels: Int,
        h: Int,
        w: Int,
        mode: String,
    ): Bitmap? {
        val plane = h * w
        val out = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
        val px = IntArray(plane)

        if (channels == 1) {
            var lo = Float.MAX_VALUE
            var hi = -Float.MAX_VALUE
            for (i in 0 until plane) {
                val v = floats[i]
                if (v < lo) lo = v
                if (v > hi) hi = v
            }
            val span = hi - lo
            val useRange = mode == "auto" && span > 1e-6f
            // "gray" keeps the value in RGB so the PNG is a readable depth map
            // and any consumer can sample it as a normal greyscale image.
            //
            // "auto" is grey too, but min-max scaled. A single-channel map
            // whose range is unknown must not be range-clamped: depth runs
            // 1.8..4.9 and clamping would collapse the whole map to one value.
            //
            // "logit" is grey as well, but sigmoided. A BCE-trained map
            // (saliency) is unbounded in both directions yet has a real zero at
            // the decision boundary, so min-max scaling is wrong for it: the
            // background logits near -16 rescale into the middle of the range
            // and the map reads as uniform. Measured on UniSal: min-max cropped
            // the whole frame, sigmoid put the box on the subject.
            val asGray = mode == "gray" || mode == "auto" || mode == "logit"
            for (i in 0 until plane) {
                val raw = floats[i]
                val n = when {
                    useRange -> (raw - lo) / span
                    mode == "logit" -> sigmoid(raw)
                    mode == "signed" -> (raw + 1f) / 2f
                    else -> raw
                }
                val v = (n.coerceIn(0f, 1f) * 255f).roundToInt()
                px[i] = if (asGray) {
                    (255 shl 24) or (v shl 16) or (v shl 8) or v
                } else {
                    (v shl 24) or 0x00FFFFFF
                }
            }
            out.setPixels(px, 0, w, 0, 0, w, h)
            return out
        }

        if (channels < 3) return null

        // Colour output. Per-channel normalisation is deliberately avoided when
        // the range is known ("unit", "signed"), because rescaling channels
        // independently shifts white balance — a restored product photo would
        // come back with a colour cast.
        var globalMin = 0f
        var globalMax = 1f
        val useRange = mode == "auto"
        if (useRange) {
            globalMin = Float.MAX_VALUE
            globalMax = -Float.MAX_VALUE
            for (c in 0 until 3) {
                for (i in 0 until plane) {
                    val v = floats[c * plane + i]
                    if (v < globalMin) globalMin = v
                    if (v > globalMax) globalMax = v
                }
            }
        }
        val span = globalMax - globalMin

        fun channel(c: Int, i: Int): Int {
            val raw = floats[c * plane + i]
            val n = when {
                useRange && span > 1e-6f -> (raw - globalMin) / span
                mode == "signed" -> (raw + 1f) / 2f
                else -> raw
            }
            return (n.coerceIn(0f, 1f) * 255f).roundToInt()
        }

        for (i in 0 until plane) {
            px[i] = (255 shl 24) or
                (channel(0, i) shl 16) or
                (channel(1, i) shl 8) or
                channel(2, i)
        }
        out.setPixels(px, 0, w, 0, 0, w, h)
        return out
    }

    /**
     * Applies a single-channel matte, stored in [matte]'s alpha, to the
     * full-resolution [source] and returns an RGBA bitmap.
     */
    private fun applyMatteToSource(source: Bitmap, matte: Bitmap): Bitmap {
        val w = source.width
        val h = source.height
        val out = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)

        val canvas = Canvas(out)
        val paint = Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG)
        canvas.drawBitmap(source, 0f, 0f, paint)

        val scaled = Bitmap.createScaledBitmap(matte, w, h, true)
        paint.xfermode = PorterDuffXfermode(PorterDuff.Mode.DST_IN)
        canvas.drawBitmap(scaled, 0f, 0f, paint)
        if (scaled !== matte) scaled.recycleSafely()

        return out
    }

    private fun decodeBitmap(path: String, atLeast: Int): Bitmap? {
        return try {
            val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
            BitmapFactory.decodeFile(path, bounds)
            if (bounds.outWidth <= 0 || bounds.outHeight <= 0) return null

            var sample = 1
            while (bounds.outWidth / (sample * 2) >= atLeast &&
                bounds.outHeight / (sample * 2) >= atLeast
            ) {
                sample *= 2
            }
            val opts = BitmapFactory.Options().apply { inSampleSize = sample }
            BitmapFactory.decodeFile(path, opts)
        } catch (t: Throwable) {
            Log.e(TAG, "decodeBitmap failed", t)
            null
        }
    }

    private fun Bitmap.recycleSafely() {
        try {
            if (!isRecycled) recycle()
        } catch (t: Throwable) {
            Log.w(TAG, "recycle failed", t)
        }
    }

    private fun post(block: () -> Unit) {
        Handler(Looper.getMainLooper()).post(block)
    }
}
