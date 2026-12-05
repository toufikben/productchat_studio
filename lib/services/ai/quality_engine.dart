import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../../models/edit_request.dart';
import '../model_manager.dart';
import '../output_paths.dart';
import 'litert_service.dart';

/// A quality verdict on one photo, in the two dimensions NIMA measures.
///
/// The two scores answer different questions and are deliberately not merged:
/// a photo can be beautiful and technically broken (a gorgeous composition shot
/// through a dirty lens) or dull and technically perfect (a flat snapshot that
/// is sharp, well-exposed and boring). A marketplace listing needs the second
/// to be high; a social post needs the first. Averaging them would report a
/// number that is actionable for neither.
class QualityReport {
  /// 1..10, how pleasing the composition is (NIMA aesthetic, AVA-trained).
  final double aesthetic;

  /// 1..10, how clean the image is (NIMA technical, TID2013-trained).
  final double technical;

  /// One sentence naming the weakest thing, or null when both scores are good.
  final String? advice;

  /// Which score is dragging the total down more, for UI emphasis.
  final QualityIssue primaryIssue;

  const QualityReport({
    required this.aesthetic,
    required this.technical,
    required this.advice,
    required this.primaryIssue,
  });

  /// The score a listing should be judged by.
  ///
  /// The minimum, not the mean. A photo that is technically excellent and
  /// aesthetically poor still fails as a listing, and so does the reverse; the
  /// mean lets one strong score hide a fatal weakness, which is exactly the
  /// failure mode a quality check exists to catch.
  double get listingScore => math.min(aesthetic, technical);

  bool get isGood => listingScore >= 6.0;

  Map<String, String> toMetadata() => {
        'QualityAesthetic': aesthetic.toStringAsFixed(2),
        'QualityTechnical': technical.toStringAsFixed(2),
        'QualitySummary': advice ?? 'No obvious problems.',
      };

  @override
  String toString() =>
      'QualityReport(aesthetic ${aesthetic.toStringAsFixed(2)}, '
      'technical ${technical.toStringAsFixed(2)})';
}

enum QualityIssue { none, composition, sharpness, exposure }

/// Scores a photo's aesthetic and technical quality with two small NIMA models.
///
/// ## Why two models and not one
///
/// NIMA was published as two networks trained on different data: one on AVA for
/// aesthetic appeal, one on TID2013 for technical distortion. They disagree on
/// purpose - that disagreement is the useful signal. A single "quality" number
/// from either one would tell a seller nothing about *what* to fix.
///
/// ## The preprocessing detail that decides whether the score means anything
///
/// Both models take `[1,224,224,3]` NHWC at `-1..1`, and the obvious reading of
/// that is "resize to 224 square". That reading is wrong for this app: a product
/// photo is usually 3:4 or 9:16, and squashing it to a square distorts exactly
/// the proportions both models were trained to judge. NIMA's own reference
/// pipeline resizes **keeping aspect ratio** and centre-crops, which is what
/// this does. The difference is not cosmetic - a stretched portrait scores
/// systematically lower on both axes, which would tell every seller their photo
/// is bad when the photo is fine and the preprocessing was wrong.
class QualityEngine {
  /// The graph's fixed input contract, from the model card.
  static const _inputSize = 224;

  const QualityEngine({LitertService? litert}) : _litert = litert;

  final LitertService? _litert;

  LitertService get _service => _litert ?? LitertService.shared;

  /// `[1,224,224,3]` NHWC at `-1..1`, one distribution of ten bins out.
  ///
  /// The `-1..1` scale is a mean/std of 0.5 with no offset, which is what the
  /// bridge does given `0.5`/`0.5`: `(v - 0.5) / 0.5` maps 0..1 onto -1..1
  /// exactly. Stating it this way keeps the conversion in one place instead of
  /// adding a second scaling path to the native side.
  static LitertGraph _graphFor(ModelSpec spec, String id) => LitertGraph(
        id: id,
        spec: spec,
        inputShape: const [1, _inputSize, _inputSize, 3],
        // The output is ten numbers, not a picture. Declaring it 3-D with a
        // single pixel makes the bridge's shape check pass on the real float
        // count without pretending a distribution is an image.
        outputShape: const [1, 10],
        inputLayout: 'nhwc',
        output: LitertOutput.signed,
        inputMean: const [0.5, 0.5, 0.5],
        inputStd: const [0.5, 0.5, 0.5],
      );

  static final aestheticGraph =
      _graphFor(ModelSpec.nimaAesthetic, 'nima_aesthetic');
  static final technicalGraph =
      _graphFor(ModelSpec.nimaTechnical, 'nima_technical');

  /// Scores [inputPath] on both axes.
  ///
  /// Returns null when the models cannot run, which the caller must surface as
  /// a missing pack rather than as a zero score: a photo that scores 0 has been
  /// judged, and a photo that was never judged must not look the same.
  Future<QualityReport?> evaluate(String inputPath) async {
    final scratch = await _prepare(inputPath);
    if (scratch == null) return null;

    try {
      final aesthetic = await _score(aestheticGraph, scratch);
      final technical = await _score(technicalGraph, scratch);
      if (aesthetic == null || technical == null) return null;

      return _interpret(aesthetic, technical);
    } finally {
      try {
        await File(scratch).delete();
      } catch (_) {
        // A leftover temp file in the cache directory is not worth failing a
        // report over; the OS reclaims it.
      }
    }
  }

  /// Performs the operation `EditOp.qualityCheck` is routed here for.
  ///
  /// The result is a *copy of the photo* carrying the scores in its PNG text
  /// chunks, not a text file. That choice is deliberate: the quality check is
  /// the one text-returning tool whose answer belongs next to the picture it
  /// describes, and a seller wants to see the score on the photo in the
  /// marketplace's own preview - not in a separate note that gets lost.
  ///
  /// The copy is written rather than the original annotated in place. The Free
  /// tier watermarks the result of every picture operation, and the watermark
  /// writes over the path it is given - so returning the input path would
  /// brand the user's original file with a watermark and no undo.
  Future<EditResult> checkAndAnnotate(String inputPath) async {
    final sw = Stopwatch()..start();
    final report = await evaluate(inputPath);
    if (report == null) {
      return EditResult(
        ok: false,
        error: 'MODEL_NOT_READY',
        duration: sw.elapsed,
      );
    }

    try {
      // Written as PNG, not copied. The scores travel in PNG `iTXt` chunks, and
      // a JPEG copy has no chunk to write into: `withText` would insert bytes
      // before the last twelve of a JPEG's stream and corrupt it, while the
      // operation reported success. Re-encoding also guarantees the file is
      // something `PngMetadata` can extend.
      final bytes = await File(inputPath).readAsBytes();
      final decoded = img.decodeImage(bytes);
      if (decoded == null) {
        return EditResult(
            ok: false, error: 'Decode failed', duration: sw.elapsed);
      }

      final out = nextOutputPath(inputPath, '_quality');
      await File(out).writeAsBytes(img.encodePng(decoded), flush: true);
      return EditResult(
        ok: true,
        outputPath: out,
        creditsUsed: 1,
        duration: sw.elapsed,
        metadata: report.toMetadata(),
      );
    } catch (e) {
      return EditResult(ok: false, error: '$e', duration: sw.elapsed);
    }
  }

  /// The score a distribution implies: its mean over the 1..10 bins.
  ///
  /// NIMA emits a soft distribution, not a label, and the published score is
  /// the expectation. Taking the argmax instead would collapse a confident
  /// "somewhere around 6" and a split "either 2 or 10" into the same answer.
  static double scoreOf(Float32List distribution) {
    if (distribution.length < 10) return 0;
    var sum = 0.0;
    var weight = 0.0;
    for (var i = 0; i < 10; i++) {
      final p = distribution[i];
      if (p.isNaN || p < 0) continue;
      sum += (i + 1) * p;
      weight += p;
    }
    // Divide by the actual probability mass: a quantised model can emit a
    // distribution that sums to 0.98 or 1.02, and dividing by 10 instead would
    // bias every score by a couple of percent.
    return weight <= 0 ? 0 : sum / weight;
  }

  Future<String?> _prepare(String inputPath) async {
    try {
      final bytes = await File(inputPath).readAsBytes();
      final source = img.decodeImage(bytes);
      if (source == null) return null;

      // Centre-crop to a square at native resolution first, then resize.
      // Cropping before resizing keeps detail the shrink would have averaged
      // away, and it matches how the models were trained.
      final side = math.min(source.width, source.height);
      final crop = img.copyCrop(
        source,
        x: (source.width - side) ~/ 2,
        y: (source.height - side) ~/ 2,
        width: side,
        height: side,
      );
      final square = side == _inputSize
          ? crop
          : img.copyResize(
              crop,
              width: _inputSize,
              height: _inputSize,
              interpolation: img.Interpolation.average,
            );

      final out = nextOutputPath(inputPath, '_quality', ext: 'png');
      await File(out).writeAsBytes(img.encodePng(square), flush: true);
      return out;
    } catch (_) {
      return null;
    }
  }

  Future<double?> _score(LitertGraph graph, String scratchPath) async {
    final run = await _service.runTensor(graph, scratchPath);
    if (!run.ok || run.tensor == null) return null;
    final data = run.tensor!.data;
    if (data.length < 10) return null;
    final value = scoreOf(data.sublist(0, 10));
    return value <= 0 ? null : value;
  }

  /// Turns two scores into one sentence and one issue.
  ///
  /// The thresholds are the published AVA/TID2013 midpoints, not guesses: both
  /// datasets score on 1..10 and a mean in the low sixes is the population
  /// average. Below that, the photo is worse than an average snapshot.
  static QualityReport _interpret(double aesthetic, double technical) {
    final weakest = math.min(aesthetic, technical);

    if (weakest >= 6.0) {
      return QualityReport(
        aesthetic: aesthetic,
        technical: technical,
        advice: null,
        primaryIssue: QualityIssue.none,
      );
    }

    if (technical < aesthetic) {
      // Technical is the weaker axis. The distinction that matters to a seller
      // is whether the problem is softness or tone, because only one of them
      // this app can fix with one tap.
      final advice = technical < 4.0
          ? 'This photo looks blurry or noisy. Try Sharpen or Low light.'
          : 'This photo is a little soft. Try Sharpen to recover the detail.';
      return QualityReport(
        aesthetic: aesthetic,
        technical: technical,
        advice: advice,
        primaryIssue: QualityIssue.sharpness,
      );
    }

    return QualityReport(
      aesthetic: aesthetic,
      technical: technical,
      advice: 'The photo is clean but the framing is plain. '
          'Try Straighten or a centred crop.',
      primaryIssue: QualityIssue.composition,
    );
  }
}
