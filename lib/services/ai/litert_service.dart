import 'dart:async';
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
///
/// ## One instance, shared
///
/// Every service used to construct its own [LitertService], so the process held
/// several independent caches that each believed a graph was loaded, and each
/// would load it again into a native session keyed by the same id — the second
/// load replacing the first without the first cache noticing. A single shared
/// instance is the only arrangement where "is this loaded" has one answer.
class LitertService {
  static const MethodChannel _channel = MethodChannel('com.productchat/litert');

  /// The instance every service uses unless a test passes its own.
  static final LitertService shared = LitertService();

  /// How long a loaded graph is kept after its last use.
  ///
  /// Compiling NAFNet or BiRefNet takes seconds, so dropping a graph straight
  /// after one edit punishes a user who is making several. Keeping it until the
  /// app is backgrounded punishes the next app that needs the memory. A minute
  /// of idle is the point where both costs are small: a user who pauses that
  /// long is unlikely to run the same graph again immediately, and the phone
  /// has had time to need the RAM back.
  static const idleRelease = Duration(seconds: 60);

  final ModelManager _models;

  /// Ids this process has asked the native side to load, so the model file is
  /// only verified once per session instead of on every call.
  final Set<String> _loaded = <String>{};

  /// Fires [idleRelease] after the last inference, then releases everything.
  ///
  /// Held per instance rather than per graph: only one timer is needed, and a
  /// timer per graph would keep a 38MB graph alive because a *different* graph
  /// ran recently.
  Timer? _idleTimer;

  /// How many inferences are executing right now.
  ///
  /// The idle timer must not unload a graph that another call is in the middle
  /// of using. That is not hypothetical: a tiled restoration runs one inference
  /// per tile in sequence, and the timer is re-armed per inference, so a long
  /// tile loop on a slow phone could otherwise have its session destroyed
  /// between two tiles — the run would fail with a native error that looks like
  /// a corrupt model. The counter makes "nothing is running" a fact rather than
  /// an assumption.
  int _inFlight = 0;

  LitertService({ModelManager? models}) : _models = models ?? ModelManager();

  /// Loads [graph] if it is not already loaded.
  ///
  /// Returns null on success, or a human-readable reason on failure.
  Future<String?> _ensureLoaded(LitertGraph graph) async {
    if (_loaded.contains(graph.id)) return null;

    final spec = graph.spec;
    final path = await _models.readyPath(spec);
    if (path == null) {
      // Naming the pack, not just the failure. `MODEL_NOT_READY` was shown to
      // the user verbatim on a first run — every tool that needs a graph failed
      // with a string that looks like a crash and says nothing about what to do
      // next. The pack is the unit the user can actually download, so it is the
      // unit the message names.
      final pack = ModelSpec.packForFeature(spec.featureIds.first);
      final packName = pack?.title ?? 'the model packs';
      return 'MODEL_NOT_READY: download $packName in Settings → Model packs';
    }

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

    // Claimed for the whole call, compile included, so the idle release cannot
    // fire between compiling a graph and running it.
    _inFlight++;

    final loadError = await _ensureLoaded(graph);
    if (loadError != null) {
      _releaseInFlight();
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
    } finally {
      _releaseInFlight();
    }
  }

  /// Records that one inference finished, and starts the idle countdown only
  /// when none are left.
  ///
  /// Re-arming while another call is still running would schedule an unload
  /// that the running call cannot see; waiting for the count to reach zero
  /// means the countdown starts from the last actual completion.
  void _releaseInFlight() {
    if (_inFlight > 0) _inFlight--;
    if (_inFlight == 0) _armIdleRelease();
  }

  /// Starts (or restarts) the countdown to releasing every graph.
  void _armIdleRelease() {
    _idleTimer?.cancel();
    _idleTimer = Timer(idleRelease, () {
      // Nothing is running: the timer only fires when no `run` has completed for
      // the whole window, and `run` restarts it on entry to inference.
      unawaited(unloadAll());
    });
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
  ///
  /// Does nothing while an inference is in flight. The idle timer only fires
  /// when the count is zero, but the lifecycle hook can fire at any moment —
  /// a user backgrounding the app mid-tile would otherwise destroy the session
  /// the tile loop is about to use, on the one path where a partial result is
  /// most confusing.
  Future<void> unloadAll() async {
    _idleTimer?.cancel();
    _idleTimer = null;
    if (_inFlight > 0) return;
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
