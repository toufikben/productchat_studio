import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

import '../../models/edit_request.dart';
import '../model_manager.dart';
import '../output_paths.dart';
import 'litert_service.dart';

/// A rectangle in source pixels, as produced by [FrameEngine.computeFrame].
class FrameRect {
  final int x, y, width, height;

  const FrameRect(this.x, this.y, this.width, this.height);

  int get right => x + width;
  int get bottom => y + height;

  /// Area as a fraction of [of]'s area, 0..1.
  double areaShare(int ofW, int ofH) =>
      ofW <= 0 || ofH <= 0 ? 0 : (width * height) / (ofW * ofH);

  @override
  String toString() => 'FrameRect($x,$y ${width}x$height)';
}

/// Reframes a photo around where people actually look, using a saliency map.
///
/// ## Why saliency and not face detection or a centre crop
///
/// A product photo does not always have a face, and almost never has one in the
/// right place. A centre crop assumes the seller centred the product, which is
/// exactly what an untrained seller does not do - the bottle in the lower left
/// with two thirds of empty table above it is the standard phone snapshot. Face
/// detection answers a different question and returns nothing on a shoe.
///
/// Saliency measures visual attention, which is the question a crop is really
/// asking: which part of this frame would a buyer look at. It works on a bottle,
/// a box, a plant or a person, because it was trained on where eyes move rather
/// than on what a face looks like.
///
/// ## The failure this avoids
///
/// Cropping to the centroid of a saliency map is the obvious implementation and
/// it is wrong twice: the centroid of two salient objects lands between them on
/// nothing, and a map with a dim but wide highlight pulls the box off the
/// product. The box here is found by accumulating attention into rows and
/// columns and taking the smallest window that holds the requested share of it,
/// which keeps the frame on the object even when attention is spread out.
class FrameEngine {
  /// The graph's fixed contract, from the model card.
  static const _inputSize = 256;

  /// ImageNet statistics, from the card. Feeding 0..1 produces a smooth,
  /// plausible heatmap that is wrong - the same trap as DepthEngine.
  static const _mean = [0.485, 0.456, 0.406];
  static const _std = [0.229, 0.224, 0.225];

  final LitertService _litert;

  FrameEngine({LitertService? litert})
      : _litert = litert ?? LitertService.shared;

  static const graph = LitertGraph(
    id: 'unisal',
    spec: ModelSpec.unisal,
    inputShape: [1, 3, _inputSize, _inputSize],
    outputShape: [1, 1, _inputSize, _inputSize],
    inputLayout: 'nchw',
    // The output is a map, not a picture. UniSal emits unbounded logits
    // (measured -16.6..+2.8 on a corner-subject fixture) and was trained with a
    // binary cross-entropy loss, so its zero is the 0.5 decision boundary and
    // carries meaning. `logit` sigmoids it: the background the model scored at
    // -16 becomes 0, the subject keeps its graded weight near 1.
    //
    // This used to be `auto` (min-max), which is the right reading for depth but
    // wrong here: rescaling -16.6..+2.8 into 0..1 left the empty table at 0.59,
    // so the map looked nearly uniform, `_spanFor` widened to the whole frame and
    // the crop never moved. Measured as a 900x1200 -> 900x900 centre crop with
    // the subject untouched.
    output: LitertOutput.logit,
    restoreSize: true,
    inputMean: _mean,
    inputStd: _std,
  );

  /// Renders the saliency map for [inputPath] at the photo's resolution.
  Future<EditResult> renderSaliency(String inputPath) =>
      _litert.run(graph, inputPath, suffix: '_saliency');

  /// Crops [inputPath] to the region holding [attentionShare] of the visual
  /// attention.
  ///
  /// [targetAspect] is the output's width/height. 1.0 is the square a
  /// marketplace grid wants; 0.75 is 4:3; 1.777 is 16:9. A crop that ignored
  /// the target shape would produce a file the listing rejects.
  Future<EditResult> autoFrame(
    String inputPath, {
    double attentionShare = 0.80,
    double targetAspect = 1.0,
  }) async {
    final sw = Stopwatch()..start();

    final saliency = await renderSaliency(inputPath);
    if (!saliency.ok || saliency.outputPath == null) {
      return EditResult(
        ok: false,
        error: saliency.error ?? 'SALIENCY_FAILED',
        duration: sw.elapsed,
      );
    }

    try {
      final bytes = await File(inputPath).readAsBytes();
      final source = img.decodeImage(bytes);
      if (source == null) {
        return EditResult(
            ok: false, error: 'Decode failed', duration: sw.elapsed);
      }

      final mapBytes = await File(saliency.outputPath!).readAsBytes();
      final map = img.decodeImage(mapBytes);
      if (map == null) {
        return EditResult(
            ok: false, error: 'SALIENCY_UNREADABLE', duration: sw.elapsed);
      }

      final rect = computeFrame(
        attention: _attentionGrid(map),
        imageWidth: source.width,
        imageHeight: source.height,
        attentionShare: attentionShare,
        targetAspect: targetAspect,
      );
      if (rect == null) {
        return EditResult(
            ok: false, error: 'NO_SALIENT_REGION', duration: sw.elapsed);
      }

      final cropped = img.copyCrop(
        source,
        x: rect.x,
        y: rect.y,
        width: rect.width,
        height: rect.height,
      );

      final out = nextOutputPath(inputPath, '_framed');
      await File(out).writeAsBytes(img.encodePng(cropped), flush: true);
      return EditResult.success(outputPath: out, duration: sw.elapsed);
    } catch (e) {
      return EditResult(ok: false, error: '$e', duration: sw.elapsed);
    } finally {
      // The saliency map is an intermediate the user never sees.
      try {
        await File(saliency.outputPath!).delete();
      } catch (_) {}
    }
  }

  /// Normalises the map to 0..1 attention, weighted by how much eyes linger.
  ///
  /// Returns a flat grid of doubles and its dimensions. Values are squared
  /// before use, which sharpens the distribution: saliency maps are smooth and
  /// a linear read counts the soft halo around an object as heavily as the
  /// object, so a share-based box ends up much larger than it should.
  ({List<double> grid, int width, int height}) _attentionGrid(img.Image map) {
    final w = map.width;
    final h = map.height;
    final grid = List<double>.filled(w * h, 0);

    var max = 0.0;
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final p = map.getPixel(x, y);
        // `LitertOutput.logit` sigmoids the single channel into RGB, so every
        // channel carries the value and alpha is opaque. Reading `.r` is correct
        // *because* of that mode; under `alpha` the value lives in alpha and RGB
        // is pure white, which is how this silently read a constant 255 and
        // always cropped to the centre.
        final v = p.r / 255.0;
        grid[y * w + x] = v;
        if (v > max) max = v;
      }
    }
    if (max <= 0) return (grid: grid, width: w, height: h);

    var total = 0.0;
    for (var i = 0; i < grid.length; i++) {
      final v = grid[i] / max;
      final weighted = v * v;
      grid[i] = weighted;
      total += weighted;
    }
    if (total > 0) {
      for (var i = 0; i < grid.length; i++) {
        grid[i] /= total;
      }
    }
    return (grid: grid, width: w, height: h);
  }

  /// Finds the smallest box holding [attentionShare] of the attention.
  ///
  /// Public and static so the geometry can be tested without a model: this is
  /// the whole decision the feature makes, and it is pure arithmetic.
  static FrameRect? computeFrame({
    required ({List<double> grid, int width, int height}) attention,
    required int imageWidth,
    required int imageHeight,
    double attentionShare = 0.80,
    double targetAspect = 1.0,
  }) {
    final w = attention.width;
    final h = attention.height;
    if (w <= 0 || h <= 0 || imageWidth <= 0 || imageHeight <= 0) return null;
    if (attentionShare <= 0 || attentionShare > 1) return null;
    if (targetAspect <= 0) return null;

    // Marginal distributions: how much attention sits in each column and row.
    final cols = List<double>.filled(w, 0);
    final rows = List<double>.filled(h, 0);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final v = attention.grid[y * w + x];
        cols[x] += v;
        rows[y] += v;
      }
    }

    final colSpan = _spanFor(cols, attentionShare);
    final rowSpan = _spanFor(rows, attentionShare);
    if (colSpan == null || rowSpan == null) return null;

    // Uniform attention means there is no subject: every column and row holds
    // the same share, so any window is arbitrary. Detecting it here rather than
    // downstream keeps the answer honest - the whole frame, not a crop of the
    // middle. The test is on the marginal's own contrast, because a flat map is
    // the only case where no bin stands out at all.
    if (_isUniform(cols) && _isUniform(rows)) {
      return FrameRect(0, 0, imageWidth, imageHeight);
    }

    // Grow each span back out to the object's own extent.
    //
    // A share-based window alone is a percentile, and a percentile on a solid
    // object always cuts part of it off: asking for 90% of the attention on a
    // rectangular product returns 90% of the rectangle. The share decides where
    // to *look*; the growth decides where the object *ends*. Growing while the
    // neighbouring marginal still carries a real fraction of the peak recovers
    // the whole silhouette without letting a faint highlight drag the box away.
    final colGrown = _grow(cols, colSpan);
    final rowGrown = _grow(rows, rowSpan);

    // Convert to source pixels. The map was resampled to the photo's own size
    // by the bridge, so the ratio is exact.
    final sx = imageWidth / w;
    final sy = imageHeight / h;

    var x = (colGrown.$1 * sx).round();
    var y = (rowGrown.$1 * sy).round();
    var cw = math.max(1, ((colGrown.$2 - colGrown.$1) * sx).round());
    var ch = math.max(1, ((rowGrown.$2 - rowGrown.$1) * sy).round());

    // Honour the requested aspect ratio by expanding the short side, not by
    // shrinking the long one: shrinking would crop into the attention that was
    // just measured, which is the opposite of the point.
    final currentAspect = cw / ch;
    if (currentAspect > targetAspect) {
      final want = (cw / targetAspect).round();
      final extra = want - ch;
      ch = want;
      y -= extra ~/ 2;
    } else if (currentAspect < targetAspect) {
      final want = (ch * targetAspect).round();
      final extra = want - cw;
      cw = want;
      x -= extra ~/ 2;
    }

    // Fit inside the photo *preserving the aspect*, scaling both sides
    // together. Clamping width and height independently - which is what this
    // did first - broke the ratio whenever the box was larger than the photo in
    // one dimension only: an 800x600 photo asking for a square came back
    // 650x600, neither square nor fitting, and the listing would reject it.
    if (cw > imageWidth || ch > imageHeight) {
      final scale = math.min(imageWidth / cw, imageHeight / ch);
      cw = math.max(1, (cw * scale).floor());
      ch = math.max(1, (ch * scale).floor());
    }

    // Position, moving the box rather than shrinking it: shrinking here would
    // crop into the attention that was just measured.
    if (x < 0) x = 0;
    if (y < 0) y = 0;
    if (x + cw > imageWidth) x = imageWidth - cw;
    if (y + ch > imageHeight) y = imageHeight - ch;
    if (x < 0) x = 0;
    if (y < 0) y = 0;

    if (cw <= 0 || ch <= 0) return null;
    return FrameRect(x, y, cw, ch);
  }

  /// Whether [values] carries no peak at all.
  ///
  /// Compared against the mean rather than the max: on a real saliency map one
  /// column holds several times the average, while a uniform map's max is the
  /// mean. A 1.05 factor tolerates quantisation noise without ever mistaking a
  /// real subject for a flat field.
  static bool _isUniform(List<double> values) {
    if (values.isEmpty) return true;
    var total = 0.0;
    var max = 0.0;
    for (final v in values) {
      total += v;
      if (v > max) max = v;
    }
    final mean = total / values.length;
    if (mean <= 0) return true;
    return max <= mean * 1.05;
  }

  /// Grows a span outward while the neighbouring bin still carries real mass.
  ///
  /// The threshold is relative to the window's own peak, not to the total: a
  /// product's edge fades over a couple of bins, while the empty table beside it
  /// is flat and near zero. Comparing to the peak keeps the growth proportional
  /// to how confident the map is, so a weak map grows less and a strong one
  /// recovers the full silhouette.
  static (int, int) _grow(List<double> values, (int, int) span) {
    final n = values.length;
    var (start, end) = span;
    if (end <= start) return span;

    var peak = 0.0;
    for (var i = start; i < end && i < n; i++) {
      if (values[i] > peak) peak = values[i];
    }
    if (peak <= 0) return span;

    // 15% of the peak: below this the bin is the map's background noise floor.
    final floor = peak * 0.15;

    while (start > 0 && values[start - 1] >= floor) {
      start--;
    }
    while (end < n && values[end] >= floor) {
      end++;
    }
    return (start, end);
  }

  /// The narrowest contiguous span of [values] holding [share] of their sum.
  ///
  /// Not a percentile: a percentile can cut an object in half when attention is
  /// concentrated, while a sliding-window minimum keeps the whole peak inside
  /// the box even at a low share. The window is the decision, so it is exact.
  static (int, int)? _spanFor(List<double> values, double share) {
    final n = values.length;
    if (n == 0) return null;

    var total = 0.0;
    for (final v in values) {
      total += v;
    }
    if (total <= 0) return null;
    final want = total * share;

    var bestStart = 0;
    var bestEnd = n - 1;
    var bestWidth = n;
    var running = 0.0;
    var start = 0;

    for (var end = 0; end < n; end++) {
      running += values[end];
      // Retract from the left while the window still holds enough attention:
      // this is what makes it the *narrowest* window for that end.
      while (start < end && running - values[start] >= want) {
        running -= values[start];
        start++;
      }
      if (running >= want) {
        final width = end - start + 1;
        if (width < bestWidth) {
          bestWidth = width;
          bestStart = start;
          bestEnd = end;
        }
      }
    }

    // A window that never reached the share means attention is spread across
    // the whole frame: the honest box is the whole frame.
    if (bestWidth == n && running < want) return (0, n - 1);
    return (bestStart, bestEnd + 1);
  }
}
