import 'dart:io';

import 'package:flutter/services.dart';

import '../../models/edit_request.dart';
import '../model_manager.dart';
import '../output_paths.dart';

/// How the raw float output of a graph should be read.
enum LitertOutput {
  /// The graph already emits 0..1 (most LiteRT image models document this).
  unit,

  /// The graph emits -1..1.
  signed,

  /// Normalise by the observed min/max. Use only when the range is unknown:
  /// rescaling a colour image by its own extrema shifts white balance.
  auto,

  /// Single channel; keep it as a matte and apply it to the source resolution.
  alpha,

  /// Single channel kept in RGB as a readable greyscale map (depth, heat).
  gray,
}

/// One `.tflite` artifact's calling convention.
///
/// Everything a graph needs in order to be run correctly lives here: the exact
/// input and output shapes, the memory layout, how the output maps to pixels.
/// Shapes have to be declared rather than read from the graph because
/// `CompiledModel` exposes only `getInputTensorType(name)` — and neither the
/// model nor `TensorBuffer` will tell you the tensor *names*, so there is no way
/// to enumerate them. Declaring the shape once, next to the preprocessing that
/// has to match it, is also the only way the two stay in agreement.
class LitertGraph {
  /// Stable id used to address the loaded session on the native side.
  final String id;

  /// The artifact that holds the weights.
  final ModelSpec spec;

  /// `[1, C, H, W]`.
  final List<int> inputShape;

  /// `[1, C, H, W]`. May be larger than the input (an upscaler returns 4x).
  final List<int> outputShape;

  /// `nchw` for LiteRT's own conversions, `nhwc` for TFLite-native exports.
  final String inputLayout;

  final LitertOutput output;

  /// Resize the output back to the source resolution. Leave false for
  /// upscalers, whose whole point is to return a bigger image.
  final bool restoreSize;

  /// Force FP32 GPU compute.
  ///
  /// Mandatory for graphs whose intermediate activations exceed the FP16 range:
  /// the Mali delegate computes in FP16 regardless of the model's dtype, and a
  /// graph with wide activations then produces a grid artifact instead of an
  /// error. NAFNet needs this (its residual stream reaches ~175).
  final bool requireFp32;

  /// Per-channel normalisation applied after the 0..1 rescale.
  ///
  /// Depth-Anything and the PP-OCR graphs are trained on ImageNet statistics.
  /// Feeding them raw 0..1 values still runs — the graph returns a smooth,
  /// plausible-looking map that is simply wrong — so this is a correctness
  /// field, not a tuning knob.
  final List<double>? inputMean;
  final List<double>? inputStd;

  const LitertGraph({
    required this.id,
    required this.spec,
    required this.inputShape,
    required this.outputShape,
    this.inputLayout = 'nchw',
    this.output = LitertOutput.unit,
    this.restoreSize = false,
    this.requireFp32 = false,
    this.inputMean,
    this.inputStd,
  });
}

/// Dart client for the single native LiteRT bridge.
///
/// One channel serves every `.tflite` artifact. A model is loaded on first use
/// and kept loaded, because compiling a graph costs far more than running it —
/// reloading per call would make a 30ms inference take seconds.
class LitertService {
  static const MethodChannel _channel = MethodChannel('com.productchat/litert');

  final ModelManager _models;

  /// Ids this process has asked the native side to load, so the model file is
  /// only verified once per session instead of on every call.
  final Set<String> _loaded = <String>{};

  LitertService({ModelManager? models}) : _models = models ?? ModelManager();

  /// Loads [graph] if it is not already loaded.
  ///
  /// Returns null on success, or a human-readable reason on failure.
  Future<String?> _ensureLoaded(LitertGraph graph) async {
    if (_loaded.contains(graph.id)) return null;

    final spec = graph.spec;
    final path = await _models.readyPath(spec);
    if (path == null) return 'MODEL_NOT_READY';

    try {
      final result = await _channel.invokeMapMethod<String, dynamic>(
        'loadModel',
        {
          'modelId': graph.id,
          'path': path,
          'accelerator': 'gpu',
          'precision': graph.requireFp32 ? 'accurate' : 'auto',
          'inputShape': graph.inputShape,
          'outputShape': graph.outputShape,
        },
      );
      if (result == null || result['ok'] != true) {
        return result?['error']?.toString() ?? 'MODEL_LOAD_FAILED';
      }
      _loaded.add(graph.id);
      return null;
    } on PlatformException catch (e) {
      return '${e.code}: ${e.message ?? 'load failed'}';
    }
  }

  /// Runs [graph] over [inputPath] and writes the result next to it.
  ///
  /// [suffix] names the output (`_deblur`, `_x4`, …); the caller gets a path,
  /// never a model or a session.
  Future<EditResult> run(
    LitertGraph graph,
    String inputPath, {
    String suffix = '_litert',
  }) async {
    final sw = Stopwatch()..start();

    if (inputPath.trim().isEmpty) {
      return const EditResult.failure('Invalid image path');
    }
    final input = File(inputPath);
    if (!await input.exists() || await input.length() <= 0) {
      return const EditResult.failure('Input image does not exist');
    }

    final loadError = await _ensureLoaded(graph);
    if (loadError != null) {
      return EditResult(ok: false, error: loadError, duration: sw.elapsed);
    }

    final outputPath = nextOutputPath(inputPath, suffix);

    try {
      final result = await _channel.invokeMapMethod<String, dynamic>(
        'runImage',
        {
          'modelId': graph.id,
          'path': inputPath,
          'outputPath': outputPath,
          'inputLayout': graph.inputLayout,
          'outputMode': _modeName(graph.output),
          'restoreSize': graph.restoreSize,
          'alphaFromLuma': graph.output == LitertOutput.alpha,
          'inputMean': graph.inputMean,
          'inputStd': graph.inputStd,
        },
      );

      if (result == null || result['ok'] != true) {
        return EditResult(
          ok: false,
          error: result?['error']?.toString() ?? 'INFERENCE_FAILED',
          duration: sw.elapsed,
        );
      }

      final written = result['outputPath']?.toString();
      if (written == null || written.isEmpty) {
        return EditResult(
          ok: false,
          error: 'OUTPUT_INVALID',
          duration: sw.elapsed,
        );
      }
      final file = File(written);
      if (!await file.exists() || await file.length() <= 0) {
        return EditResult(
          ok: false,
          error: 'OUTPUT_INVALID',
          duration: sw.elapsed,
        );
      }

      return EditResult(
        ok: true,
        outputPath: written,
        creditsUsed: 1,
        duration: sw.elapsed,
      );
    } on PlatformException catch (e) {
      // A session that failed natively is no longer loaded; drop it so the next
      // call retries instead of reusing a dead id.
      _loaded.remove(graph.id);
      return EditResult(
        ok: false,
        error: '${e.code}: ${e.message ?? 'inference failed'}',
        duration: sw.elapsed,
      );
    } catch (e) {
      _loaded.remove(graph.id);
      return EditResult(
        ok: false,
        error: 'INFERENCE_FAILED: $e',
        duration: sw.elapsed,
      );
    }
  }

  /// Runs a graph whose output is a mask, returning the matte path.
  ///
  /// Identical to [run] with `output: alpha`; named separately because a matte
  /// is not a finished picture and callers should be able to tell them apart.
  Future<EditResult> runMask(
    LitertGraph graph,
    String inputPath, {
    String suffix = '_mask',
  }) =>
      run(graph, inputPath, suffix: suffix);

  /// Releases every loaded graph. Call when the editor closes: a 38MB graph
  /// pinned in a background isolate is memory the next photo does not get.
  Future<void> unloadAll() async {
    _loaded.clear();
    try {
      await _channel.invokeMethod('unloadModel');
    } catch (_) {
      // Best effort: the engine going away releases the native session anyway.
    }
  }

  /// Releases one graph.
  Future<void> unload(LitertGraph graph) async {
    _loaded.remove(graph.id);
    try {
      await _channel.invokeMethod('unloadModel', {'modelId': graph.id});
    } catch (_) {
      // Best effort.
    }
  }

  static String _modeName(LitertOutput output) => switch (output) {
        LitertOutput.unit => 'unit',
        LitertOutput.signed => 'signed',
        LitertOutput.auto => 'auto',
        LitertOutput.alpha => 'alpha',
        LitertOutput.gray => 'gray',
      };
}
