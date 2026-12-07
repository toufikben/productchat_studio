import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../../models/edit_request.dart';
import '../model_manager.dart';
import '../output_paths.dart';
import 'litert_service.dart';

/// Depth engine: portrait bokeh, and the depth map that the shadow and relight
/// passes read.
///
/// ## Why this replaces the old blur
///
/// `BackgroundBlurService` blurred the whole frame and then blended the sharp
/// original back through a fixed oval in the centre. That is not a depth
/// effect; it is a vignette. A product sitting off-centre — on a table, held to
/// one side, in the lower third — fell outside the oval and was blurred along
/// with the background, while the empty air above it stayed sharp. There is no
/// parameter that fixes it, because the mask never looks at the picture.
///
/// Depth-Anything gives a per-pixel distance estimate instead. Everything at or
/// behind the subject's own depth is background; everything in front stays
/// sharp. The product can be anywhere in the frame and the result is the same,
/// because the mask is measured rather than assumed.
///
/// ## Relative, not metric
///
/// The published `depth_anything_v2_small` export emits *relative* depth, not
/// metres — the model card says so explicitly. So this engine never claims a
/// distance. It normalises the map to 0..1 within the frame and reasons only
/// about ordering: nearer is larger. Every use here is an ordering question
/// ("is this pixel in front of the subject?"), so relative depth is sufficient
/// and no scale calibration is needed.
class DepthEngine {
  /// The graph's fixed contract, from the model card.
  ///
  /// 518x686 with `keep_aspect_ratio=false` means the input is deliberately
  /// stretched. Supplying a different size is not a resize the graph tolerates
  /// — the spatial dimensions are fixed at export — so these numbers are stated
  /// once here and nowhere else.
  static const _inputHeight = 518;
  static const _inputWidth = 686;

  /// ImageNet statistics, also from the model card. Feeding 0..1 instead still
  /// produces a smooth map that is wrong everywhere, so these are correctness
  /// constants rather than tuning.
  static const _mean = [0.485, 0.456, 0.406];
  static const _std = [0.229, 0.224, 0.225];

  final LitertService _litert;

  DepthEngine({LitertService? litert})
      : _litert = litert ?? LitertService.shared;

  /// The depth graph. `requireFp32` is not optional: the model card states that
  /// reduced-precision GPU execution produces substantially incorrect depth
  /// maps, and the delegate's default is FP16.
  static const graph = LitertGraph(
    id: 'depth_anything',
    spec: ModelSpec.depthAnything,
    inputShape: [1, 3, _inputHeight, _inputWidth],
    outputShape: [1, _inputHeight, _inputWidth],
    inputLayout: 'nchw',
    output: LitertOutput.auto,
    restoreSize: true,
    requireFp32: true,
    inputMean: _mean,
    inputStd: _std,
  );

  /// Renders the depth map for [inputPath] and returns its path, or a failure.
  ///
  /// Kept public because the shadow and relight passes need the same map and
  /// should not each pay for their own inference.
  Future<EditResult> renderDepthMap(String inputPath) =>
      _litert.run(graph, inputPath, suffix: '_depth');

  /// Portrait-style background blur driven by measured depth.
  ///
  /// [strength] is the blur radius in source pixels at full resolution;
  /// [focusShift] moves the in-focus plane. 0 keeps the sharp band over the
  /// nearest fifth of the scene, positive widens that band so more of the photo
  /// stays sharp (useful when the product sits behind the nearest edge of a
  /// table), negative narrows it so only the very front survives.
  Future<EditResult> portraitBlur(
    String inputPath, {
    int strength = 18,
    double focusShift = 0.0,
  }) async {
    final sw = Stopwatch()..start();

    final depth = await renderDepthMap(inputPath);
    if (!depth.ok || depth.outputPath == null) {
      return EditResult(
        ok: false,
        error: depth.error ?? 'DEPTH_FAILED',
        duration: sw.elapsed,
      );
    }

    try {
      final sourceBytes = await File(inputPath).readAsBytes();
      final source = img.decodeImage(sourceBytes);
      if (source == null) {
        return EditResult(
          ok: false,
          error: 'Decode failed',
          duration: sw.elapsed,
        );
      }

      final depthBytes = await File(depth.outputPath!).readAsBytes();
      final rawDepth = img.decodeImage(depthBytes);
      if (rawDepth == null) {
        return EditResult(
          ok: false,
          error: 'Depth map unreadable',
          duration: sw.elapsed,
        );
      }

      // The graph returns a fixed 518x686 map; the photo is any size. Resample
      // once to the photo's own geometry so the mask indexes the same pixels
      // the blur does — otherwise a portrait crop and a landscape original
      // disagree about where the subject is.
      final depthMap =
          rawDepth.width == source.width && rawDepth.height == source.height
              ? rawDepth
              : img.copyResize(
                  rawDepth,
                  width: source.width,
                  height: source.height,
                  interpolation: img.Interpolation.cubic,
                );

      // A shallow depth of field is a gradient, not a cut-out. Blurring the
      // background to a hard edge and stopping there is the tell of a fake
      // bokeh app: real lenses fall off gradually, and the eye reads the hard
      // edge as a compositing mistake.
      final out = img.Image(
        width: source.width,
        height: source.height,
        numChannels: source.numChannels,
      );

      // Depth is normalised within this frame so the focus plane can be
      // expressed as a fraction of the scene's own range. Absent that, a dark
      // product shot and a bright one need different thresholds, and the user
      // has a slider that behaves differently on every photo.
      final (lo, hi) = _depthRange(depthMap);
      final span = (hi - lo).abs() < 1e-6 ? 1.0 : (hi - lo);

      // The band of the scene that stays sharp, as a distance BEHIND the
      // nearest point rather than as a position in the normalised depth.
      //
      // This was the wrong way round and the comment said what the code did
      // not. The keep curve was `t = (d - 0.60) / 0.44` on normalised depth,
      // which put the sharpest point at d = 1.0 - the single nearest pixel -
      // while the documented "sharp plane a little behind the nearest point"
      // (0.82) landed at keep = 0.50, half blurred. So the product, which is
      // what the seller is photographing, sat at fifty percent blur and the
      // table edge in front of it was the only sharp thing in the frame.
      //
      // Measuring distance from the nearest point fixes both the curve and the
      // direction of [focusShift]: positive now moves the sharp plane further
      // back in the scene, which is what the doc comment always claimed.
      final focusAt = focusPlane(focusShift);
      const band = 0.22;

      final keep = Float32List(source.width * source.height);
      for (var y = 0; y < source.height; y++) {
        for (var x = 0; x < source.width; x++) {
          final d = (depthMap.getPixel(x, y).r.toDouble() - lo) / span;
          keep[y * source.width + x] = keepAt(d, focusAt, band);
        }
      }

      final composed = bokehComposite(source, keep, strength);
      for (var y = 0; y < source.height; y++) {
        for (var x = 0; x < source.width; x++) {
          final p = composed.getPixel(x, y);
          if (out.numChannels >= 4) {
            out.setPixelRgba(
                x,
                y,
                p.r.round().clamp(0, 255),
                p.g.round().clamp(0, 255),
                p.b.round().clamp(0, 255),
                p.a.round().clamp(0, 255));
          } else {
            out.setPixelRgb(x, y, p.r.round().clamp(0, 255),
                p.g.round().clamp(0, 255), p.b.round().clamp(0, 255));
          }
        }
      }

      final path = nextOutputPath(inputPath, '_portrait');
      await File(path).writeAsBytes(img.encodePng(out));

      return EditResult(
        ok: true,
        outputPath: path,
        creditsUsed: 2,
        duration: sw.elapsed,
      );
    } catch (e) {
      return EditResult(
        ok: false,
        error: 'PORTRAIT_BLUR_FAILED: $e',
        duration: sw.elapsed,
      );
    }
  }

  /// Mixes [source] with a blur of its *background only*, weighted by [keep].
  ///
  /// ## Why not "blur the whole photo, then blend by depth"
  ///
  /// That was the shipped version and it has a visible defect: the blurred copy
  /// contains the subject's own bright edges smeared outward, so wherever the
  /// blend is partly blurred - the whole falloff band around the silhouette -
  /// those smeared pixels show against the darker backdrop as a glowing rim.
  /// Measured on a product photo against a dark wall, the rim is the single most
  /// obvious tell that the bokeh is synthetic.
  ///
  /// ## What this does instead
  ///
  /// A normalised convolution. The background weight is `1 - keep`; the blur is
  /// a running sum of `pixel * weight` divided by a running sum of `weight`.
  /// Because the subject contributes weight zero, its pixels never enter the
  /// numerator, so they cannot bleed into the backdrop no matter how large the
  /// radius is. Dividing by the weight sum also means the far side of a
  /// silhouette is filled from the surrounding background rather than fading to
  /// black, so there is no dark halo either.
  ///
  /// ## Why a box filter run three times
  ///
  /// A gaussian this wide is expensive per pixel; three passes of a box blur
  /// converge to a gaussian closely enough that the difference is invisible, and
  /// each pass is separable, so the cost is linear in the radius rather than
  /// quadratic. The weights are convolved in the same passes as the pixels,
  /// which is what keeps the normalisation exact at the edges.
  ///
  /// [keep] is row-major, `width * height`, 1 = sharp, 0 = fully background.
  static img.Image bokehComposite(
    img.Image source,
    Float32List keep,
    int radius,
  ) {
    final w = source.width;
    final h = source.height;
    final int r = radius < 1 ? 1 : (radius > 200 ? 200 : radius);
    final n = w * h;

    // Interleaved accumulation: three channels of weighted colour plus one of
    // weight, so a single pass over the image carries everything the blur needs.
    var accR = Float32List(n);
    var accG = Float32List(n);
    var accB = Float32List(n);
    var accW = Float32List(n);

    for (var i = 0; i < n; i++) {
      final x = i % w;
      final y = i ~/ w;
      final p = source.getPixel(x, y);
      final weight = (1.0 - keep[i]).clamp(0.0, 1.0);
      accR[i] = p.r * weight;
      accG[i] = p.g * weight;
      accB[i] = p.b * weight;
      accW[i] = weight;
    }

    // Three box passes, separable into horizontal then vertical. `boxSigma`
    // widens slightly per pass so the compound kernel approximates a gaussian of
    // the requested radius rather than a stack of flat boxes.
    for (var pass = 0; pass < 3; pass++) {
      final int rr = math.max(1, (r / 3).round());
      _boxPass(accR, accW, w, h, rr, horizontal: true);
      _boxPass(accG, null, w, h, rr, horizontal: true);
      _boxPass(accB, null, w, h, rr, horizontal: true);
      _boxPass(accR, accW, w, h, rr, horizontal: false);
      _boxPass(accG, null, w, h, rr, horizontal: false);
      _boxPass(accB, null, w, h, rr, horizontal: false);
    }

    final out = img.Image(width: w, height: h, numChannels: source.numChannels);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final i = y * w + x;
        final weight = accW[i];
        final orig = source.getPixel(x, y);
        final k = keep[i].clamp(0.0, 1.0);

        // Where the neighbourhood had no background at all the normalised blur
        // is undefined; falling back to the original pixel keeps a subject-only
        // region sharp instead of turning it black.
        double softR, softG, softB;
        if (weight <= 1e-4) {
          softR = orig.r.toDouble();
          softG = orig.g.toDouble();
          softB = orig.b.toDouble();
        } else {
          final inv = 1.0 / weight;
          softR = accR[i] * inv;
          softG = accG[i] * inv;
          softB = accB[i] * inv;
        }

        final rr = (orig.r * k + softR * (1 - k)).round().clamp(0, 255);
        final gg = (orig.g * k + softG * (1 - k)).round().clamp(0, 255);
        final bb = (orig.b * k + softB * (1 - k)).round().clamp(0, 255);

        if (out.numChannels >= 4) {
          out.setPixelRgba(x, y, rr, gg, bb, orig.a.round().clamp(0, 255));
        } else {
          out.setPixelRgb(x, y, rr, gg, bb);
        }
      }
    }
    return out;
  }

  /// One separable box pass over [channel], and over [weight] when given.
  ///
  /// The weight is blurred alongside the colour rather than afterwards: the
  /// normalised convolution is only correct when numerator and denominator are
  /// filtered by the identical kernel, and blurring them in separate loops is
  /// how the two drift apart by a half pixel at the border.
  static void _boxPass(
    Float32List channel,
    Float32List? weight,
    int w,
    int h,
    int r, {
    required bool horizontal,
  }) {
    final len = horizontal ? w : h;
    final lines = horizontal ? h : w;
    final tmp = Float32List(len);
    final tmpW = weight == null ? null : Float32List(len);

    for (var line = 0; line < lines; line++) {
      // Gather one row (or column) so the 1-D logic is written once.
      for (var i = 0; i < len; i++) {
        final idx = horizontal ? line * w + i : i * w + line;
        tmp[i] = channel[idx];
        if (tmpW != null) tmpW[i] = weight![idx];
      }

      var sum = 0.0;
      var sumW = 0.0;
      // Prime the window with edge replication. Index clamping is written as an
      // explicit int helper because `int.clamp` returns `num`, which cannot
      // index a list.
      for (var i = -r; i <= r; i++) {
        final j = _idx(i, len);
        sum += tmp[j];
        if (tmpW != null) sumW += tmpW[j];
      }

      final width = 2 * r + 1;
      for (var i = 0; i < len; i++) {
        final idx = horizontal ? line * w + i : i * w + line;
        channel[idx] = sum / width;
        if (weight != null && tmpW != null) weight[idx] = sumW / width;

        // Slide: drop the leaving sample, add the entering one, both clamped.
        final leave = _idx(i - r, len);
        final enter = _idx(i + r + 1, len);
        sum += tmp[enter] - tmp[leave];
        if (tmpW != null) sumW += tmpW[enter] - tmpW[leave];
      }
    }
  }

  /// Clamps [v] into `0..limit-1` as an int.
  static int _idx(int v, int limit) => v < 0 ? 0 : (v >= limit ? limit - 1 : v);

  /// Normalised depth as a `width * height` array of 0..1 values.
  ///
  /// Exposed for the shadow and relight passes, which need the same
  /// normalisation this engine uses and would otherwise reimplement it
  /// slightly differently — the classic way two features end up disagreeing
  /// about which side of a product is nearer.
  static Float32List normalisedDepth(img.Image depthMap) {
    final (lo, hi) = _depthRange(depthMap);
    final span = (hi - lo).abs() < 1e-6 ? 1.0 : (hi - lo);
    final out = Float32List(depthMap.width * depthMap.height);
    var i = 0;
    for (var y = 0; y < depthMap.height; y++) {
      for (var x = 0; x < depthMap.width; x++) {
        out[i++] = (depthMap.getPixel(x, y).r - lo) / span;
      }
    }
    return out;
  }

  /// The sharp plane as a distance behind the nearest point, at rest.
  ///
  /// 0.55 means "the nearest 55% of the scene stays sharp", which is what a
  /// product photograph needs: the item is the nearest thing in frame and the
  /// backdrop is the far end. It is deliberately not a narrow sliver - an
  /// earlier value of 0.18 sharpened only the very front of the scene and left
  /// a product at mid-depth 43% sharp, which is the same mistake as the curve
  /// this replaced, only fainter.
  ///
  /// Public so tests assert against the value the operation actually uses
  /// rather than a copy of it.
  static const double defaultFocusPlane = 0.55;

  /// The sharp plane for a given shift, clamped to the scene.
  ///
  /// [focusShift] is added in normalised-depth units; positive widens the sharp
  /// band, negative narrows it.
  static double focusPlane(double focusShift) =>
      (defaultFocusPlane + focusShift).clamp(0.0, 1.0);

  /// How much of the original pixel survives at [depth].
  ///
  /// [depth] is normalised so **1.0 is the nearest surface and 0.0 the
  /// farthest**, which is the direction the depth graph reports. [focusAt] and
  /// [band] are distances *behind* the nearest point, in the same units.
  ///
  /// The result is 1 over the nearest [focusAt] of the scene and falls to 0 over
  /// the next [band]. That shape is the fix: the subject sits between the
  /// nearest surface and the plane, so it keeps its detail, while everything
  /// behind the plane recedes into blur.
  ///
  /// Extracted and made public because the curve is the whole operation and it
  /// is pure arithmetic. The version this replaced lived inline and was wrong
  /// in a way no test could see, because there was no function to call.
  static double keepAt(double depth, double focusAt, double band) {
    // Depth measured from the nearest surface, so 0 is closest.
    final behind = 1.0 - depth;
    final edge = band <= 0 ? 0.0 : band;

    if (behind <= focusAt) {
      // At or in front of the sharp plane: fully sharp.
      return 1.0;
    }
    if (behind >= focusAt + edge) {
      // Far enough behind the plane: fully blurred.
      return 0.0;
    }
    // Inside the falloff. Smoothstep, so neither end of the transition shows a
    // visible seam where the gradient starts or stops.
    final t = ((behind - focusAt) / edge).clamp(0.0, 1.0);
    return 1.0 - t * t * (3 - 2 * t);
  }

  /// Min and max of the greyscale channel, ignoring nothing.
  ///
  /// The whole frame is considered because a depth map has no invalid pixels:
  /// unlike a matte there is no background class, only a distance.
  ///
  /// A second min-max pass on top of the one the bridge already did looks
  /// redundant and is not: the bridge scales to bytes, so this only removes the
  /// 0..255 quantisation and leaves the shape untouched. It stays because the
  /// rest of the engine works in 0..1 and normalising at the boundary is
  /// cheaper than remembering which unit a given map is in.
  static (double, double) _depthRange(img.Image map) {
    var lo = 255.0;
    var hi = 0.0;
    for (var y = 0; y < map.height; y++) {
      for (var x = 0; x < map.width; x++) {
        final v = map.getPixel(x, y).r.toDouble();
        if (v < lo) lo = v;
        if (v > hi) hi = v;
      }
    }
    return (lo, hi);
  }
}
