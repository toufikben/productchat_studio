import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';

import '../../models/edit_request.dart';
import '../model_manager.dart';
import '../output_paths.dart';

/// A graph's output as raw floats.
///
/// [length] is measured and always right. [shape] is whatever the caller
/// declared at load time and can be wrong on a dynamic axis — see
/// `LitertService.runTensor`.
class LitertTensor {
  final Float32List data;
  final List<int> shape;

  /// The size of each output buffer the data was concatenated from.
  ///
  /// LiteRT exposes no output names and no shape enumeration, so for a
  /// multi-output graph (YuNet has twelve) the buffer sizes are the only
  /// structure available. Position in the list is not a contract — the graph's
  /// output order is an implementation detail — so callers index by size.
  ///
  /// A single-output graph reports one size equal to [data].length.
  final List<int> sizes;

  const LitertTensor({
    required this.data,
    required this.shape,
    this.sizes = const [],
  });

  int get length => data.length;

  @override
  String toString() => 'LitertTensor($shape, ${data.length} values)';
}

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
  ///
  /// Range-clamped, so only correct for a graph that already emits 0..1 (a
  /// probability map). For an unbounded map - depth in metres, saliency logits -
  /// use [auto] instead, or every pixel collapses to the same byte.
  gray,

  /// Single channel min-max scaled into RGB.
  ///
  /// The right reading for a map whose range is unknown and *unbounded on both
  /// sides*: depth regression output, which has no meaningful zero. Relative
  /// ordering is preserved, which is all a depth-ranked blur needs, and no value
  /// is lost to a clamp.
  ///
  /// Do not use this for a graph trained with a binary cross-entropy loss
  /// (saliency, segmentation). Its logits are unbounded but its zero *is*
  /// meaningful — it is the 0.5 decision boundary — and min-max scaling destroys
  /// that: a map running -16.6..+2.8 rescales to 0..1 and the empty background,
  /// whose logits sit near -16, lands at 0.0..0.9 instead of near zero. The
  /// distribution then looks nearly uniform and every consumer reads a flat map.
  /// Use [logit] there.
  logit,

  /// Single channel logits pushed through a sigmoid into RGB.
  ///
  /// The correct reading of a BCE-trained map. `sigmoid` has a fixed, meaningful
  /// zero and saturates far from it, so background that the graph scored at
  /// -16 comes back as 0 rather than as an arbitrary mid-grey, while the subject
  /// keeps its graded weights around 0.5..1.0. No observed range is needed, so
  /// nothing depends on the particular photo in front of the model.
  ///
  /// Measured on UniSal: min-max gave a crop of the whole frame; sigmoid gave a
  /// box on the subject. The difference is this enum case.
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

  /// Channel order the graph expects: `'rgb'` (default) or `'bgr'`.
  ///
  /// YuNet was trained on BGR byte values. Handing it RGB does not error — it
  /// returns confident boxes around the wrong places — so this is a correctness
  /// field like [inputMean], not a preference.
  final String inputColor;

  /// Multiplier applied to the 0..255 byte before mean/std.
  ///
  /// 1/255 for a graph expecting 0..1 (all of them except YuNet), 1 for one
  /// expecting raw bytes.
  final double inputScale;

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
    this.inputColor = 'rgb',
    this.inputScale = 1 / 255,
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
  Future<String?> _ensureLoaded(LitertGraph graph,
      {bool forceCpu = false}) async {
    if (!forceCpu && _loaded.contains(graph.id)) return null;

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
          // CPU on request: some GPU stacks (measured: SwiftShader FP32 on
          // the emulator) silently return confetti tiles for NAFNet instead
          // of erroring, so the caller can force a CPU recompile per tile.
          'accelerator': forceCpu ? 'cpu' : 'gpu',
          'precision': graph.requireFp32 ? 'accurate' : 'auto',
          'inputShape': graph.inputShape,
          'outputShape': graph.outputShape,
          // The bridge needs the layout at load time: it derives the input
          // geometry from the shape, and `[1,128,128,3]` means 3 channels only
          // when you know it is NHWC. Passing it per call was too late.
          'inputLayout': graph.inputLayout,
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
    bool forceCpu = false,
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

    final loadError = await _ensureLoaded(graph, forceCpu: forceCpu);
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
          'inputColor': graph.inputColor,
          'inputScale': graph.inputScale,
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

  /// Loads [graph] if needed, returning null on success or a reason on failure.
  ///
  /// Public because a caller that is about to run several inferences — a
  /// recogniser over twenty crops — should be able to pay the compile once and
  /// report the missing pack before doing any of the per-crop work, rather than
  /// discovering it on the first crop with the other nineteen already parsed.
  Future<String?> ensureLoaded(LitertGraph graph) => _ensureLoaded(graph);

  /// Runs [graph] over [inputPath] and returns the output as floats.
  ///
  /// ## Why this is not [run]
  ///
  /// [run] turns a graph's output back into pixels. A recogniser emits, for each
  /// of a run of columns, a score for every character in an alphabet; there is
  /// no colour to give those numbers, and mapping them to a bitmap would discard
  /// the only information the graph produces. So this path hands back the raw
  /// tensor and lets the caller — which is the only party that knows what an
  /// alphabet is — decode it.
  ///
  /// ## Why the shape can be wrong
  ///
  /// `CompiledModel` exposes no way to enumerate its output tensors: no names, no
  /// real shape. The shape returned here is the one the caller declared when it
  /// loaded the graph, and for a CTC recogniser the sequence length is a function
  /// of the input's aspect ratio, so the declaration cannot know it. The float
  /// count is measured and is therefore always right; a caller whose sequence
  /// axis is dynamic must derive it from [LitertTensor.length] rather than trust
  /// [LitertTensor.shape].
  Future<({bool ok, String? error, LitertTensor? tensor})> runTensor(
    LitertGraph graph,
    String inputPath, {
    List<double>? mean,
    List<double>? std,
    int? height,
    int? width,
  }) async {
    if (inputPath.trim().isEmpty) {
      return (ok: false, error: 'Invalid image path', tensor: null);
    }
    final input = File(inputPath);
    if (!await input.exists() || await input.length() <= 0) {
      return (ok: false, error: 'Input image does not exist', tensor: null);
    }

    _inFlight++;
    final loadError = await _ensureLoaded(graph);
    if (loadError != null) {
      _releaseInFlight();
      return (ok: false, error: loadError, tensor: null);
    }

    // Default geometry must respect the layout: an NHWC shape is
    // [1, H, W, C], so W is index 2 and index 3 is the channel count. Reading
    // [2]/[3] as H/W unconditionally fed the NIMA graphs (NHWC 224x224x3) a
    // 224x3 bitmap - "Input has 2016 floats, graph expects 150528" in the
    // native log, and a silent MODEL_NOT_READY in the UI. The callers that
    // worked either pass explicit sizes or declare NCHW shapes, which is why
    // only the quality check failed.
    final isNhwc = graph.inputLayout == 'nhwc';
    final effHeight =
        height ?? (isNhwc ? graph.inputShape[1] : graph.inputShape[2]);
    final effWidth =
        width ?? (isNhwc ? graph.inputShape[2] : graph.inputShape[3]);

    try {
      final result = await _channel.invokeMapMethod<String, dynamic>(
        'runTensor',
        {
          'modelId': graph.id,
          'path': inputPath,
          'inputLayout': graph.inputLayout,
          'inputMean': mean ?? graph.inputMean,
          'inputStd': std ?? graph.inputStd,
          'inputColor': graph.inputColor,
          'inputScale': graph.inputScale,
          'height': effHeight,
          'width': effWidth,
        },
      );

      if (result == null || result['ok'] != true) {
        return (
          ok: false,
          error: result?['error']?.toString() ?? 'INFERENCE_FAILED',
          tensor: null,
        );
      }

      final raw = result['data'];
      if (raw is! List || raw.isEmpty) {
        return (ok: false, error: 'OUTPUT_INVALID', tensor: null);
      }
      final data = raw is Float32List
          ? raw
          : Float32List.fromList(
              List<double>.generate(
                  raw.length, (i) => (raw[i] as num).toDouble()),
            );
      if (data.isEmpty) {
        return (ok: false, error: 'OUTPUT_INVALID', tensor: null);
      }

      final shape =
          (result['shape'] as List?)?.map((e) => (e as num).toInt()).toList() ??
              const <int>[];
      final sizes =
          (result['sizes'] as List?)?.map((e) => (e as num).toInt()).toList() ??
              const <int>[];
      return (
        ok: true,
        error: null,
        tensor: LitertTensor(data: data, shape: shape, sizes: sizes),
      );
    } on PlatformException catch (e) {
      _loaded.remove(graph.id);
      return (
        ok: false,
        error: '${e.code}: ${e.message ?? 'inference failed'}',
        tensor: null,
      );
    } catch (e) {
      _loaded.remove(graph.id);
      return (ok: false, error: 'INFERENCE_FAILED: $e', tensor: null);
    } finally {
      _releaseInFlight();
    }
  }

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
        LitertOutput.logit => 'logit',
        LitertOutput.alpha => 'alpha',
        LitertOutput.gray => 'gray',
      };
}
