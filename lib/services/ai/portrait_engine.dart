import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

import '../../models/edit_request.dart';
import '../model_manager.dart';
import '../output_paths.dart';
import 'litert_service.dart';

/// Portrait cut-out and portrait lighting, from the MediaPipe multiclass
/// segmenter.
///
/// ## What this model is for
///
/// The catalogue has advertised `portraitCutout` since the packs were defined,
/// and nothing implemented it: two artifacts declared the feature, the Models
/// screen counted it, and no code path could produce one. This is that path.
///
/// `selfie_multiclass_256x256` is not a matte model. It classifies every pixel
/// into six component classes and leaves the caller to decide which ones are
/// "the person". That is a different job from BiRefNet's alpha edge, and it is
/// what makes the portrait operations possible at all: a product cut-out has no
/// concept of hair or skin, so anything that separates a person from their
/// clothing has to know which pixels are which.
///
/// ## The contract, measured not guessed
///
/// Read off the shipped artifact with the LiteRT interpreter rather than from a
/// model card:
///
///   input  `[1, 256, 256, 3]` NHWC float32, RGB in 0..1, no normalisation
///   output `[1, 256, 256, 6]` float32 **logits**
///
/// The output is logits, not probabilities: the channels sum to about -2.3 and
/// contain negative values. Applying softmax across the class axis is therefore
/// mandatory, and a decoder that thresholds the raw values at 0.5 would select
/// nothing at all. Classes, confirmed by running a portrait through the model
/// and comparing each class's spatial extent:
///
///   0 background   1 hair   2 body-skin   3 face-skin   4 clothes   5 others
///
/// The published MediaPipe category order for this model is background, hair,
/// body-skin, face-skin, clothes, others. Classes 4 and 5 only have to be
/// excluded from the person, so their exact meaning does not change any
/// decision this file makes.
class PortraitEngine {
  /// The graph's fixed contract. Both axes are fixed at export, so these are
  /// stated once and the preprocessing is written against them.
  static const _inputEdge = 256;

  /// Every class except background, in label order. The cut-out keeps them all
  /// and drops only what the model calls background.
  static const _personClasses = <int>[1, 2, 3, 4, 5];

  /// Hair and the two skin classes. Used by [beautyLight] to find the face and
  /// the hair without a second model: the multiclass output already separates
  /// them, which is why this is 16MB well spent.
  ///
  /// A dedicated 781KB hair segmenter was catalogued alongside this for exactly
  /// this job and was never wired to anything - the download bought the user
  /// nothing. Two class channels out of a graph already loaded do the same
  /// work, so the extra artifact is gone rather than left as "potential".
  static const _skinClasses = <int>[1, 3];

  final LitertService _litert;

  PortraitEngine({LitertService? litert})
      : _litert = litert ?? LitertService.shared;

  /// The multiclass graph.
  ///
  /// `inputLayout: 'nhwc'` because the model takes `[1, H, W, 3]` while every
  /// other graph in the app takes NCHW — the bridge reads this field to decide
  /// where to write each channel.
  static const graph = LitertGraph(
    id: 'portrait',
    spec: ModelSpec.selfieMulticlass,
    inputShape: [1, _inputEdge, _inputEdge, 3],
    outputShape: [1, _inputEdge, _inputEdge, 6],
    inputLayout: 'nhwc',
    // The mode is not used: this engine reads `runTensor` output directly so it
    // can see all six class channels. `unit` is the honest default for a graph
    // that emits 0..1, and the doc comment above records that this one does not.
    output: LitertOutput.unit,
  );

  /// Cuts the person out of [inputPath], returning a PNG with transparency.
  ///
  /// [feather] is the edge softness in source pixels. A hard alpha edge on hair
  /// is the single most obvious sign of an automatic cut-out, so the mask is
  /// blurred by a fraction of the image's own size rather than a constant: the
  /// same constant is invisible on a 4000px photo and eats the whole silhouette
  /// on a 400px one.
  Future<EditResult> cutout(
    String inputPath, {
    double? feather,
  }) async {
    final sw = Stopwatch()..start();

    final mask = await _personMask(inputPath);
    if (mask.error != null) {
      return EditResult(
        ok: false,
        error: mask.error,
        duration: sw.elapsed,
      );
    }

    try {
      final sourceBytes = await File(inputPath).readAsBytes();
      final source = img.decodeImage(sourceBytes);
      if (source == null) {
        return EditResult(
          ok: false,
          error: 'PORTRAIT_DECODE_FAILED',
          duration: sw.elapsed,
        );
      }

      final radius = (feather ??
              math.max(1.0, math.min(source.width, source.height) * 0.004))
          .clamp(0.0, 40.0);

      // The per-pixel composite + alpha blur run in a background isolate.
      // On the main isolate they ANR the app on hi-res photos: measured on
      // device, a 1800x1350 portrait took the main thread past the 10s
      // input-dispatch limit and the system killed the process (exit-info
      // reason ANR) mid-operation, writing nothing.
      final png = await compute(_compositeCutoutIsolate, <String, Object>{
        'source': sourceBytes,
        'mask': img.encodePng(mask.mask!),
        'radius': radius.round(),
      });
      final path = nextOutputPath(inputPath, '_cutout');
      await File(path).writeAsBytes(png);

      return EditResult(
        ok: true,
        outputPath: path,
        creditsUsed: 2,
        duration: sw.elapsed,
      );
    } catch (e) {
      return EditResult(
        ok: false,
        error: 'PORTRAIT_CUTOUT_FAILED: $e',
        duration: sw.elapsed,
      );
    }
  }

  /// Lifts the light on the face and hair without touching the background.
  ///
  /// This is not a beauty filter and makes no attempt to be one: it is the
  /// portrait equivalent of [EditOp.faceBrighten]'s problem. A seller
  /// photographing themselves modelling an item is lit from above, so the
  /// forehead clips while the eye sockets go black, and a global brightening
  /// curve blows out the wall behind them before the eyes come up.
  ///
  /// The gain is bounded by [maxGain] because an unbounded lift on a face that
  /// was already correctly exposed produces the flat, waxy look that makes
  /// retouched portraits obvious.
  Future<EditResult> beautyLight(
    String inputPath, {
    double maxGain = 0.45,
  }) async {
    final sw = Stopwatch()..start();

    final mask = await _faceMask(inputPath);
    if (mask.error != null) {
      return EditResult(
        ok: false,
        error: mask.error,
        duration: sw.elapsed,
      );
    }

    try {
      final sourceBytes = await File(inputPath).readAsBytes();
      final source = img.decodeImage(sourceBytes);
      if (source == null) {
        return EditResult(
          ok: false,
          error: 'PORTRAIT_DECODE_FAILED',
          duration: sw.elapsed,
        );
      }

      // Measure + lift in a background isolate for the same ANR reason as
      // cutout: two full-frame pixel loops on the main isolate.
      final png = await compute(_beautyLightIsolate, <String, Object>{
        'source': sourceBytes,
        'mask': img.encodePng(mask.mask!),
        'maxGain': maxGain,
      });
      if (png == null) {
        return EditResult(
          ok: false,
          error: 'PORTRAIT_NO_SUBJECT',
          duration: sw.elapsed,
        );
      }

      final path = nextOutputPath(inputPath, '_portrait_light');
      await File(path).writeAsBytes(png);

      return EditResult(
        ok: true,
        outputPath: path,
        creditsUsed: 2,
        duration: sw.elapsed,
      );
    } catch (e) {
      return EditResult(
        ok: false,
        error: 'PORTRAIT_LIGHT_FAILED: $e',
        duration: sw.elapsed,
      );
    }
  }

  /// Runs the graph and returns the alpha for the person, or an error token.
  Future<({img.Image? mask, String? error})> _personMask(
      String inputPath) async {
    final probs = await _probabilities(inputPath);
    if (probs.error != null) return (mask: null, error: probs.error);

    final out =
        img.Image(width: _inputEdge, height: _inputEdge, numChannels: 1);
    final p = probs.classes!;
    for (var y = 0; y < _inputEdge; y++) {
      for (var x = 0; x < _inputEdge; x++) {
        var keep = 0.0;
        for (final c in _personClasses) {
          keep += p[(y * _inputEdge + x) * 6 + c];
        }
        out.setPixelRgb(x, y, (keep.clamp(0.0, 1.0) * 255).round(), 0, 0);
      }
    }
    return (mask: out, error: null);
  }

  /// Soft coverage of hair and skin, which is where a portrait's light matters.
  Future<({img.Image? mask, String? error})> _faceMask(String inputPath) async {
    final probs = await _probabilities(inputPath);
    if (probs.error != null) return (mask: null, error: probs.error);

    final out =
        img.Image(width: _inputEdge, height: _inputEdge, numChannels: 1);
    final p = probs.classes!;
    for (var y = 0; y < _inputEdge; y++) {
      for (var x = 0; x < _inputEdge; x++) {
        var keep = 0.0;
        for (final c in _skinClasses) {
          keep += p[(y * _inputEdge + x) * 6 + c];
        }
        out.setPixelRgb(x, y, (keep.clamp(0.0, 1.0) * 255).round(), 0, 0);
      }
    }
    return (mask: out, error: null);
  }

  /// Runs the graph and returns softmaxed per-class probabilities.
  ///
  /// Raw logits out of the interpreter, softmax applied here rather than in the
  /// model. Doing it in one place keeps the "output is logits" fact adjacent to
  /// the arithmetic that depends on it — a decoder that treated these as
  /// probabilities would silently select the wrong class everywhere.
  Future<({List<double>? classes, String? error})> _probabilities(
      String inputPath) async {
    final run = await _litert.runTensor(
      graph,
      inputPath,
      height: _inputEdge,
      width: _inputEdge,
    );
    if (!run.ok || run.tensor == null) {
      return (classes: null, error: run.error ?? 'PORTRAIT_INFERENCE_FAILED');
    }

    final data = run.tensor!.data;
    const pixels = _inputEdge * _inputEdge;
    const classes = 6;
    if (data.length < pixels * classes) {
      // A short buffer means the graph did not produce what its declaration
      // promised. Reporting it is better than reading garbage as a silhouette.
      return (classes: null, error: 'PORTRAIT_OUTPUT_INVALID');
    }

    final soft = List<double>.filled(pixels * classes, 0);
    for (var i = 0; i < pixels; i++) {
      final base = i * classes;
      var maxLogit = double.negativeInfinity;
      for (var c = 0; c < classes; c++) {
        if (data[base + c] > maxLogit) maxLogit = data[base + c];
      }
      // Subtract the maximum before exponentiating: the logits here reach ~3,
      // but a future export could reach values that overflow `exp`.
      var sum = 0.0;
      for (var c = 0; c < classes; c++) {
        final e = math.exp(data[base + c] - maxLogit);
        soft[base + c] = e;
        sum += e;
      }
      if (sum <= 0) continue;
      for (var c = 0; c < classes; c++) {
        soft[base + c] /= sum;
      }
    }
    return (classes: soft, error: null);
  }
}

/// Resamples a single-channel mask to an arbitrary size.
img.Image _resizeMaskTop(img.Image mask, int width, int height) {
  if (mask.width == width && mask.height == height) return mask;
  return img.copyResize(
    mask,
    width: width,
    height: height,
    interpolation: img.Interpolation.cubic,
  );
}

/// Blurs the alpha channel in place, leaving RGB alone.
img.Image _blurAlphaTop(img.Image source, int radius) {
  if (radius < 1) return source;

  // Extract alpha as its own greyscale image, blur that, and write it back.
  // Separable and lossless with respect to colour, which is the point: a
  // straight gaussian on the RGBA image would smear the background colour
  // into the edge.
  final alpha =
      img.Image(width: source.width, height: source.height, numChannels: 1);
  for (var y = 0; y < source.height; y++) {
    for (var x = 0; x < source.width; x++) {
      final a = source.getPixel(x, y).a.round().clamp(0, 255);
      alpha.setPixelRgb(x, y, a, 0, 0);
    }
  }

  final blurred = img.gaussianBlur(alpha, radius: radius);

  final out =
      img.Image(width: source.width, height: source.height, numChannels: 4);
  for (var y = 0; y < source.height; y++) {
    for (var x = 0; x < source.width; x++) {
      final p = source.getPixel(x, y);
      out.setPixelRgba(
        x,
        y,
        p.r.round().clamp(0, 255),
        p.g.round().clamp(0, 255),
        p.b.round().clamp(0, 255),
        blurred.getPixel(x, y).r.round().clamp(0, 255),
      );
    }
  }
  return out;
}

void _copyPixelTop(img.Image from, img.Image to, int x, int y) {
  final p = from.getPixel(x, y);
  if (to.numChannels >= 4) {
    to.setPixelRgba(x, y, p.r.round().clamp(0, 255), p.g.round().clamp(0, 255),
        p.b.round().clamp(0, 255), p.a.round().clamp(0, 255));
  } else {
    to.setPixelRgb(x, y, p.r.round().clamp(0, 255), p.g.round().clamp(0, 255),
        p.b.round().clamp(0, 255));
  }
}

/// Applies the lift to one channel, weighted by mask coverage.
int _liftTop(double value, double gamma, double weight) {
  final lifted = math.pow(value.clamp(0.0, 255.0) / 255.0, gamma) * 255.0;
  // Blend by coverage rather than gating on a threshold: a binary mask puts a
  // visible line where the cheek meets the background.
  final blended = value * (1 - weight) + lifted * weight;
  return blended.round().clamp(0, 255);
}

/// Cut-out compositing for a background isolate (see PortraitEngine.cutout).
Uint8List _compositeCutoutIsolate(Map<String, Object> args) {
  final source = img.decodeImage(args['source']! as Uint8List)!;
  final mask = img.decodeImage(args['mask']! as Uint8List)!;
  final radius = args['radius']! as int;
  final sized = _resizeMaskTop(mask, source.width, source.height);
  final out = img.Image(
    width: source.width,
    height: source.height,
    numChannels: 4,
  );
  for (var y = 0; y < source.height; y++) {
    for (var x = 0; x < source.width; x++) {
      final p = source.getPixel(x, y);
      // The mask is a uint8 image: `.r` is already 0..255.
      final raw = sized.getPixel(x, y).r.round().clamp(0, 255);
      out.setPixelRgba(
        x,
        y,
        p.r.round().clamp(0, 255),
        p.g.round().clamp(0, 255),
        p.b.round().clamp(0, 255),
        _matteFloor(raw),
      );
    }
  }
  // Blur only the alpha, keeping the colour untouched.
  final feathered = radius >= 1 ? _blurAlphaTop(out, radius) : out;
  return Uint8List.fromList(img.encodePng(feathered));
}

/// The lowest alpha the segmenter's mask is trusted to mean "background".
///
/// Six-class softmax on a 256px grid never reaches exactly zero outside the
/// person, and upscaling that grid to the photo with cubic interpolation lifts
/// it further still: measured on a real 1050x1400 fixture the background
/// settled at a flat alpha **20** across 63% of the frame. Composited on a
/// white page that is a 13-level grey wash of the wall behind the subject -
/// not a cut-out, a ghost. Every alpha below this floor is background and is
/// written as fully clear; above it, coverage is rescaled to the remaining
/// range so midtones keep their ordering and the soft edge the model did
/// produce is preserved rather than being clipped.
///
/// Subtracting rather than stretching: a stretch (a - lo) / (hi - lo) also
/// drives the whole feather band brighter, which is how a matte starts to look
/// scissored out. Measured both on the fixture - subtract-only at 20 clears
/// 63.6% of the frame and leaves 2.0% of the pixels in the 20..200 feather
/// band; a stretch to 60 leaves 0.8% and eats two thirds of the real edge.
int _matteFloor(int a) {
  if (a <= _backgroundFloor) return 0;
  final span = 255 - _backgroundFloor;
  return (((a - _backgroundFloor) * 255) / span).round().clamp(0, 255);
}

/// The floor above, exposed so the test can pin the arithmetic without a
/// device. Everything else in this file is isolate-private by design.
@visibleForTesting
int matteFloor(int a) => _matteFloor(a);

/// The whole cut-out composite, for tests that need to see the resulting alpha
/// rather than the intermediate mask.
@visibleForTesting
Uint8List compositeCutoutForTest({
  required Uint8List source,
  required Uint8List mask,
  int radius = 0,
}) =>
    _compositeCutoutIsolate(<String, Object>{
      'source': source,
      'mask': mask,
      'radius': radius,
    });


const _backgroundFloor = 20;


/// Face-light measure+lift for a background isolate. Null = no subject.
Uint8List? _beautyLightIsolate(Map<String, Object> args) {
  final source = img.decodeImage(args['source']! as Uint8List)!;
  final mask = img.decodeImage(args['mask']! as Uint8List)!;
  final maxGain = args['maxGain']! as double;
  final sized = _resizeMaskTop(mask, source.width, source.height);

  var sum = 0.0;
  var weightSum = 0.0;
  for (var y = 0; y < source.height; y++) {
    for (var x = 0; x < source.width; x++) {
      // `.r` on a uint8 mask is 0..255; coverage is that divided by 255.
      final w = sized.getPixel(x, y).r / 255;
      if (w < 0.05) continue;
      final p = source.getPixel(x, y);
      sum += (0.299 * p.r + 0.587 * p.g + 0.114 * p.b) * w;
      weightSum += w;
    }
  }
  if (weightSum == 0) return null;

  final mean = sum / weightSum;
  final headroom = (255 - mean) / 255;
  final gain = maxGain * headroom.clamp(0.0, 1.0);
  final gamma = 1.0 / (1.0 + gain);

  final out = img.Image(
    width: source.width,
    height: source.height,
    numChannels: source.numChannels,
  );
  for (var y = 0; y < source.height; y++) {
    for (var x = 0; x < source.width; x++) {
      final p = source.getPixel(x, y);
      final w = sized.getPixel(x, y).r / 255;
      if (w < 0.01) {
        _copyPixelTop(source, out, x, y);
        continue;
      }
      final r = _liftTop(p.r.toDouble(), gamma, w);
      final g = _liftTop(p.g.toDouble(), gamma, w);
      final b = _liftTop(p.b.toDouble(), gamma, w);
      if (out.numChannels >= 4) {
        out.setPixelRgba(x, y, r, g, b, p.a.round().clamp(0, 255));
      } else {
        out.setPixelRgb(x, y, r, g, b);
      }
    }
  }
  return Uint8List.fromList(img.encodePng(out));
}
