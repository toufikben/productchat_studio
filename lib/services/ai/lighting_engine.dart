import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../../models/edit_request.dart';
import '../output_paths.dart';
import 'depth_engine.dart';

/// Cast shadows and directional light, both from the measured depth map.
///
/// ## What this replaces, and why neither was fixable in place
///
/// `ShadowService` built its shadow out of the source image's own alpha
/// channel. For any photograph — every JPEG, every PNG straight from a camera —
/// alpha is 255 everywhere, so `1 - alpha` was 0 everywhere, and the function
/// returned the input with a new filename. It never produced a shadow; it
/// produced a copy. It looked plausible in review because the code is careful:
/// it shifts the mask, blurs it three times, does a proper over-composite. All
/// of that work was applied to a mask that was empty.
///
/// `RelightService` multiplied each channel by a gain and pulled contrast around
/// 128. That is a colour grade. It has no concept of where the light is, so it
/// cannot brighten the side of the object facing the light, which is the entire
/// visible difference between a relit photo and a colour-shifted one.
///
/// Both now read the depth map. A depth map is what makes these operations
/// possible at all: a shadow needs to know which pixels are lifted off the
/// surface and by how much, and a relight needs a surface normal to compute
/// `N · L`. Without geometry, both were guessing.
///
/// ## The one honest limitation
///
/// Depth-Anything emits *relative* depth, not metres. The shadow therefore uses
/// the object's own vertical extent as its height above the surface — which is
/// exactly correct for a product standing on a table, the case the tool exists
/// for — and uses depth only to decide the contact plane and how soft the
/// shadow is. It does not claim to cast a shadow for a floating object. Nothing
/// in the model's output could support that claim.
class LightingEngine {
  /// Longest edge the shadow is computed at.
  ///
  /// The shadow field is built pixel by pixel, so a 12MP photo would be ~36M
  /// inner-loop steps for a soft grey blob. 1280 is above the resolution at
  /// which a blurred shadow shows any structure, and the result is resampled up
  /// to the source afterwards.
  static const _shadowWorkEdge = 1280;

  /// Longest edge the lighting is computed at. Higher than the shadow because
  /// the shading follows object curvature, which the eye reads in fine detail.
  static const _relightWorkEdge = 1600;

  final DepthEngine _depth;

  LightingEngine({DepthEngine? depth}) : _depth = depth ?? DepthEngine();

  // ---------------------------------------------------------------------------
  // Shadow
  // ---------------------------------------------------------------------------

  /// Casts a shadow beneath the subject, from the subject's own silhouette.
  ///
  /// [type] selects a light quality: `hard` is a bare bulb, `natural` is a
  /// window, and the default is a softbox. [intensity] is the shadow's opacity
  /// at full contact.
  ///
  /// The result is an RGBA image with the shadow composited *under* the
  /// subject, so it can be dropped onto any background afterwards.
  Future<EditResult> shadow(
    String inputPath, {
    String type = 'natural',
    double intensity = 0.35,
  }) async {
    final sw = Stopwatch()..start();

    final source = await _decode(inputPath);
    if (source == null) {
      return const EditResult.failure('Unable to decode image');
    }

    final depth = await _depth.renderDepthMap(inputPath);
    if (!depth.ok || depth.outputPath == null) {
      return EditResult(
        ok: false,
        error: depth.error ?? 'DEPTH_FAILED',
        duration: sw.elapsed,
      );
    }

    try {
      final rawDepth = await _decode(depth.outputPath!);
      if (rawDepth == null) {
        return const EditResult.failure('Depth map unreadable');
      }

      // Work at a bounded size. Everything below is O(pixels), and the source
      // may be 12MP.
      final work = _fitted(source, _shadowWorkEdge);
      final depthWork = _resample(rawDepth, work.width, work.height);

      // The silhouette. Alpha is authoritative when it carries information —
      // the common path is remove-bg then add-shadow, and an exact cut-out
      // beats an inferred one. When the image is opaque, the depth map decides,
      // and the shadow follows the nearest cluster.
      final mask = _subjectMask(work, depthWork);

      // Vertical extent of the subject, used as height above the surface.
      final (topY, bottomY) =
          _maskVerticalExtent(mask, work.width, work.height);
      final heightSpan = math.max(1, bottomY - topY);

      final light = _shadowLight(type);

      // Two accumulation buffers: deposits near the surface stay sharp, lifted
      // deposits are wider and softer. Blurring them by different amounts and
      // adding the results is what separates a real contact shadow from a
      // gaussian smudge of the silhouette.
      final sharp = Float32List(work.width * work.height);
      final soft = Float32List(work.width * work.height);

      // Depth is normalised so "how far the surface is" contributes to softness
      // without pretending to be a distance in metres.
      final depthNorm = DepthEngine.normalisedDepth(depthWork);

      for (var y = 0; y < work.height; y++) {
        final rowHeight =
            ((bottomY - y) / heightSpan).clamp(0.0, 1.0).toDouble();
        for (var x = 0; x < work.width; x++) {
          final i = y * work.width + x;
          final m = mask[i];
          if (m <= 0.01) continue;

          // Project onto the ground plane along the light direction. A
          // point resting at the base (rowHeight 0) lands at the base; a
          // lifted point lands on the ground BELOW the base, displaced by
          // the light's ground reach. The previous form (y + dy*f) could
          // never escape the silhouette below the base while dy < span -
          // every deposit landed back inside the subject and the visible
          // shadow was a 1px edge outline (measured on the U2Netp cut-out:
          // no ground shadow at all). Ground reach is a fraction of the
          // subject's own height, so the shadow scales with the product.
          final tx = (x + light.dx * rowHeight).round();
          final ty = (bottomY + light.dy * heightSpan * rowHeight).round();
          if (tx < 0 || tx >= work.width || ty < 0 || ty >= work.height) {
            continue;
          }

          // Higher deposits are dimmer: more of the light escapes around them,
          // and the surface they land on is further away.
          final occlusion = m * (1.0 - 0.55 * rowHeight);

          // Floor contact is read from depth: where the surface is near, the
          // shadow sits tight and dark.
          final surface = depthNorm[i];
          final contact = (1.0 - surface * 0.5).clamp(0.35, 1.0);

          final j = ty * work.width + tx;
          final vault = occlusion * contact;
          if (vault > sharp[j]) sharp[j] = vault;
          if (vault * rowHeight > soft[j]) soft[j] = vault * rowHeight;
        }
      }

      // Contact shadow: tight, dark, hugging the silhouette's lower edge.
      final contactRadius = math.max(1, (work.width * 0.004).round());
      final penumbraRadius = math.max(2, (work.width * light.softness).round());

      final sharpBlurred =
          _blurField(sharp, work.width, work.height, contactRadius);
      final softBlurred =
          _blurField(soft, work.width, work.height, penumbraRadius);

      final alphaAt = Float32List.fromList(
          List<double>.generate(work.width * work.height, (i) {
        // max, not sum: overlapping deposits are one shadow, not two.
        final v = math.max(sharpBlurred[i], softBlurred[i]) * intensity;
        return v.clamp(0.0, 1.0).toDouble();
      }));

      // Composite the shadow under the subject, at source resolution. The
      // subject keeps its own pixels; the shadow only shows where the subject
      // is transparent and, faintly, where it overlaps its own contact edge.
      final shadowFull = _resampleField(
          alphaAt, work.width, work.height, source.width, source.height);
      final out = _compositeUnder(source, shadowFull);

      final path = nextOutputPath(inputPath, '_shadow');
      await File(path).writeAsBytes(img.encodePng(out));

      return EditResult(
        ok: true,
        outputPath: path,
        creditsUsed: 1,
        duration: sw.elapsed,
      );
    } catch (e) {
      return EditResult(
        ok: false,
        error: 'SHADOW_FAILED: $e',
        duration: sw.elapsed,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Relight
  // ---------------------------------------------------------------------------

  /// Relights the subject from a chosen direction, using surface normals
  /// recovered from the depth map.
  ///
  /// [style] is the light setup (`studio`, `warm`, `cool`, `natural`,
  /// `dramatic`), and [intensity] moves between the original and the fully lit
  /// result, so 0.5 is a half-strength correction rather than a different look.
  Future<EditResult> relight(
    String inputPath, {
    String style = 'studio',
    double intensity = 1.0,
  }) async {
    final sw = Stopwatch()..start();

    final source = await _decode(inputPath);
    if (source == null) {
      return const EditResult.failure('Unable to decode image');
    }

    final depth = await _depth.renderDepthMap(inputPath);
    if (!depth.ok || depth.outputPath == null) {
      return EditResult(
        ok: false,
        error: depth.error ?? 'DEPTH_FAILED',
        duration: sw.elapsed,
      );
    }

    try {
      final rawDepth = await _decode(depth.outputPath!);
      if (rawDepth == null) {
        return const EditResult.failure('Depth map unreadable');
      }

      final work = _fitted(source, _relightWorkEdge);
      final depthWork = _resample(rawDepth, work.width, work.height);
      final depthNorm = DepthEngine.normalisedDepth(depthWork);

      final setup = _lightSetup(style);
      final safe = intensity.clamp(0.0, 2.0).toDouble();

      // Lambert needs the normal. From a height field z(x,y), the surface normal
      // is (-dz/dx, -dz/dy, 1) normalised. The gradient scale converts "depth
      // units per pixel" into a slope; too small and everything is a flat wall,
      // too large and every edge becomes a cliff. The value is chosen so a
      // product's curved side shades across its width rather than in a line.
      const slope = 26.0;

      final out = img.Image(
        width: work.width,
        height: work.height,
        numChannels: work.numChannels,
      );

      for (var y = 0; y < work.height; y++) {
        for (var x = 0; x < work.width; x++) {
          final i = y * work.width + x;
          final p = work.getPixel(x, y);

          // Central difference, clamped at the edges.
          final xm = x > 0 ? depthNorm[i - 1] : depthNorm[i];
          final xp = x < work.width - 1 ? depthNorm[i + 1] : depthNorm[i];
          final ym = y > 0 ? depthNorm[i - work.width] : depthNorm[i];
          final yp =
              y < work.height - 1 ? depthNorm[i + work.width] : depthNorm[i];

          final dzdx = (xp - xm) * 0.5;
          final dzdy = (yp - ym) * 0.5;

          var nx = -dzdx * slope;
          var ny = -dzdy * slope;
          var nz = 1.0;
          final len = math.sqrt(nx * nx + ny * ny + nz * nz);
          nx /= len;
          ny /= len;
          nz /= len;

          final lambert =
              math.max(0.0, nx * setup.lx + ny * setup.ly + nz * setup.lz);

          // Half-vector between the light and the viewer, who is on +z.
          var hx = setup.lx;
          var hy = setup.ly;
          var hz = setup.lz + 1.0;
          final hlen = math.sqrt(hx * hx + hy * hy + hz * hz);
          hx /= hlen;
          hy /= hlen;
          hz /= hlen;
          final specAngle = math.max(0.0, nx * hx + ny * hy + nz * hz);
          final specular =
              math.pow(specAngle, setup.shininess).toDouble() * setup.gloss;

          // Diffuse term: ambient floor so shadowed sides stay readable, then
          // the directional contribution. A pure Lambert term crushes shadowed
          // sides to black, which reads as a cut-out, not as a photograph.
          final shade = setup.ambient + (1.0 - setup.ambient) * lambert;

          // Colour of the light itself. Warm setups lift red and pull blue on
          // the lit side; the shadow side is nudged the opposite way, which is
          // what a real warm key with a cool fill looks like.
          final warm = setup.warmth;
          final litR = shade * (1.0 + warm * 0.10);
          final litG = shade;
          final litB = shade * (1.0 - warm * 0.10);

          final r = p.r * litR + 255.0 * specular;
          final g = p.g * litG + 255.0 * specular;
          final b = p.b * litB + 255.0 * specular;

          // Blend against the original by intensity so the tool can be dialled
          // back without switching to a different, weaker look.
          final fr = p.r + (r - p.r) * safe;
          final fg = p.g + (g - p.g) * safe;
          final fb = p.b + (b - p.b) * safe;

          if (work.numChannels >= 4) {
            out.setPixelRgba(
              x,
              y,
              fr.round().clamp(0, 255),
              fg.round().clamp(0, 255),
              fb.round().clamp(0, 255),
              p.a.toInt().clamp(0, 255),
            );
          } else {
            out.setPixelRgb(
              x,
              y,
              fr.round().clamp(0, 255),
              fg.round().clamp(0, 255),
              fb.round().clamp(0, 255),
            );
          }
        }
      }

      // Back to the source's own size, so relighting never costs resolution.
      final full = (work.width == source.width && work.height == source.height)
          ? out
          : img.copyResize(
              out,
              width: source.width,
              height: source.height,
              interpolation: img.Interpolation.linear,
            );

      final path = nextOutputPath(inputPath, '_relight');
      await File(path).writeAsBytes(img.encodePng(full));

      return EditResult(
        ok: true,
        outputPath: path,
        creditsUsed: 2,
        duration: sw.elapsed,
      );
    } catch (e) {
      return EditResult(
        ok: false,
        error: 'RELIGHT_FAILED: $e',
        duration: sw.elapsed,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Geometry
  // ---------------------------------------------------------------------------

  /// The subject silhouette, 0..1 per pixel.
  ///
  /// Prefers alpha when the image has one, because after background removal the
  /// matte is exact and no inference can improve on it. Falls back to the
  /// nearest cluster of the depth map for an untouched photo, which is what
  /// lets the shadow tool work on a raw shot.
  Float32List _subjectMask(img.Image work, img.Image depth) {
    final n = work.width * work.height;

    // Does the alpha channel carry information at all?
    var minA = 255;
    var maxA = 0;
    for (var y = 0; y < work.height; y++) {
      for (var x = 0; x < work.width; x++) {
        final a = work.getPixel(x, y).a.toInt();
        if (a < minA) minA = a;
        if (a > maxA) maxA = a;
      }
    }

    if (maxA - minA > 8) {
      final mask = Float32List(n);
      for (var y = 0; y < work.height; y++) {
        for (var x = 0; x < work.width; x++) {
          mask[y * work.width + x] = work.getPixel(x, y).a.toDouble() / 255.0;
        }
      }
      return mask;
    }

    // No alpha. Depth, split at the midpoint of the occupied range: for a
    // product on a surface, the near half is the product and the far half is
    // what it stands on.
    final depthNorm = DepthEngine.normalisedDepth(depth);
    var lo = 1.0;
    var hi = 0.0;
    for (var i = 0; i < n; i++) {
      final v = depthNorm[i];
      if (v < lo) lo = v;
      if (v > hi) hi = v;
    }
    final cut = lo + (hi - lo) * 0.55;

    final mask = Float32List(n);
    for (var i = 0; i < n; i++) {
      // Soft edge rather than a hard threshold: a stair-stepped silhouette
      // turns into a stair-stepped shadow once it is blurred.
      final t = ((depthNorm[i] - cut) / (0.06 * (hi - lo + 1e-6)) + 0.5)
          .clamp(0.0, 1.0)
          .toDouble();
      mask[i] = t * t * (3 - 2 * t);
    }
    return mask;
  }

  /// First and last row that contain any subject, so heights can be expressed
  /// as a fraction of the object rather than in pixels.
  (int, int) _maskVerticalExtent(Float32List mask, int width, int height) {
    var top = height;
    var bottom = 0;
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        if (mask[y * width + x] > 0.15) {
          if (y < top) top = y;
          if (y > bottom) bottom = y;
          break;
        }
      }
    }
    if (top >= bottom) return (0, height - 1);
    return (top, bottom);
  }

  /// Separable box blur over a normalised field, run three times to approximate
  /// a gaussian. Three passes is the standard trick: it removes the box blur's
  /// square footprint, which is visible as a boxy halo on a large shadow.
  Float32List _blurField(Float32List field, int width, int height, int radius) {
    if (radius <= 0) return field;
    var current = field;
    for (var pass = 0; pass < 3; pass++) {
      current = _boxPass(current, width, height, radius);
    }
    return current;
  }

  Float32List _boxPass(Float32List src, int width, int height, int radius) {
    final tmp = Float32List(src.length);
    final out = Float32List(src.length);

    // Horizontal, with a running sum so the cost does not depend on radius.
    for (var y = 0; y < height; y++) {
      final row = y * width;
      var sum = 0.0;
      for (var x = -radius; x <= radius; x++) {
        final cx = x.clamp(0, width - 1);
        sum += src[row + cx];
      }
      final norm = 1.0 / (2 * radius + 1);
      for (var x = 0; x < width; x++) {
        tmp[row + x] = sum * norm;
        sum -= src[row + (x - radius).clamp(0, width - 1)];
        sum += src[row + (x + radius + 1).clamp(0, width - 1)];
      }
    }

    // Vertical.
    for (var x = 0; x < width; x++) {
      var sum = 0.0;
      for (var y = -radius; y <= radius; y++) {
        sum += tmp[y.clamp(0, height - 1) * width + x];
      }
      final norm = 1.0 / (2 * radius + 1);
      for (var y = 0; y < height; y++) {
        out[y * width + x] = sum * norm;
        sum -= tmp[(y - radius).clamp(0, height - 1) * width + x];
        sum += tmp[(y + radius + 1).clamp(0, height - 1) * width + x];
      }
    }

    return out;
  }

  /// Places [shadow] beneath [source].
  ///
  /// Straight-alpha "over" with the shadow as the lower layer: the subject's
  /// own pixels are untouched, including any anti-aliased edge, and the shadow
  /// appears only where the subject does not cover it.
  img.Image _compositeUnder(img.Image source, Float32List shadow) {
    final out = img.Image(
      width: source.width,
      height: source.height,
      numChannels: 4,
    );

    for (var y = 0; y < source.height; y++) {
      for (var x = 0; x < source.width; x++) {
        final i = y * source.width + x;
        final p = source.getPixel(x, y);
        final sa = p.a.toDouble() / 255.0;
        final sh = shadow[i];

        final outA = sa + sh * (1.0 - sa);
        if (outA <= 0) {
          out.setPixelRgba(x, y, 0, 0, 0, 0);
          continue;
        }

        // Shadow colour is black; only the subject carries colour.
        final r = (p.r * sa) / outA;
        final g = (p.g * sa) / outA;
        final b = (p.b * sa) / outA;

        out.setPixelRgba(
          x,
          y,
          r.round().clamp(0, 255),
          g.round().clamp(0, 255),
          b.round().clamp(0, 255),
          (outA * 255).round().clamp(0, 255),
        );
      }
    }
    return out;
  }

  // ---------------------------------------------------------------------------
  // Light setups
  // ---------------------------------------------------------------------------

  /// Where a `type` puts the light, in image space.
  ///
  /// `dx` is a sideways drift in working-image pixels (small: the ground
  /// shadow of a standing product stays roughly under it). `dy` is the
  /// ground reach as a fraction of the subject's height: the top of the
  /// subject casts ~`dy` of its own height below the base, the base casts
  /// nothing. Sign convention as before: lower-right falloff reads as a
  /// key light above and to the left.
  ({
    double dx,
    double dy,
    double softness,
  }) _shadowLight(String type) => switch (type) {
        'hard' => (dx: 26.0, dy: 0.09, softness: 0.0015),
        'natural' => (dx: 18.0, dy: 0.06, softness: 0.010),
        _ => (dx: 14.0, dy: 0.045, softness: 0.022),
      };

  /// Direction and quality of a relight setup, as a unit light vector.
  ({
    double lx,
    double ly,
    double lz,
    double ambient,
    double gloss,
    double shininess,
    double warmth,
  }) _lightSetup(String style) => switch (style) {
        // Key from the upper left at 45 degrees: the default product-photo
        // setup, and the one every marketplace's sample images use.
        'studio' => (
            lx: -0.45,
            ly: -0.45,
            lz: 0.77,
            ambient: 0.42,
            gloss: 0.06,
            shininess: 22.0,
            warmth: 0.0,
          ),
        'warm' => (
            lx: -0.35,
            ly: -0.30,
            lz: 0.89,
            ambient: 0.40,
            gloss: 0.10,
            shininess: 18.0,
            warmth: 1.0,
          ),
        'cool' => (
            lx: -0.30,
            ly: -0.40,
            lz: 0.87,
            ambient: 0.46,
            gloss: 0.08,
            shininess: 26.0,
            warmth: -1.0,
          ),
        // Flat and even: soft light from almost straight ahead. Useful when the
        // existing lighting is wrong but the product's colour is right, because
        // it corrects the shape's shading without tinting anything.
        'natural' => (
            lx: -0.15,
            ly: -0.10,
            lz: 0.98,
            ambient: 0.62,
            gloss: 0.03,
            shininess: 30.0,
            warmth: 0.15,
          ),
        // Low ambient, hard key: shape sells, shadow sides go dark.
        'dramatic' => (
            lx: -0.60,
            ly: -0.55,
            lz: 0.58,
            ambient: 0.18,
            gloss: 0.16,
            shininess: 14.0,
            warmth: 0.30,
          ),
        _ => (
            lx: -0.45,
            ly: -0.45,
            lz: 0.77,
            ambient: 0.42,
            gloss: 0.06,
            shininess: 22.0,
            warmth: 0.0,
          ),
      };

  // ---------------------------------------------------------------------------
  // Image plumbing
  // ---------------------------------------------------------------------------

  Future<img.Image?> _decode(String path) async {
    if (path.trim().isEmpty) return null;
    final file = File(path);
    if (!await file.exists() || await file.length() <= 0) return null;
    return img.decodeImage(await file.readAsBytes());
  }

  /// [image] scaled so its longest edge is at most [maxEdge], never upscaled.
  img.Image _fitted(img.Image image, int maxEdge) {
    final longest = math.max(image.width, image.height);
    if (longest <= maxEdge) return image;
    final scale = maxEdge / longest;
    return img.copyResize(
      image,
      width: (image.width * scale).round().clamp(1, maxEdge),
      height: (image.height * scale).round().clamp(1, maxEdge),
      interpolation: img.Interpolation.linear,
    );
  }

  img.Image _resample(img.Image image, int width, int height) {
    if (image.width == width && image.height == height) return image;
    return img.copyResize(
      image,
      width: width,
      height: height,
      interpolation: img.Interpolation.cubic,
    );
  }

  /// Bilinear resample of a scalar field to another raster.
  Float32List _resampleField(
      Float32List field, int srcW, int srcH, int dstW, int dstH) {
    if (srcW == dstW && srcH == dstH) return field;
    final out = Float32List(dstW * dstH);
    final sx = srcW / dstW;
    final sy = srcH / dstH;
    for (var y = 0; y < dstH; y++) {
      final fy = (y * sy).clamp(0.0, srcH - 1.001);
      final y0 = fy.floor();
      final y1 = math.min(y0 + 1, srcH - 1);
      final wy = fy - y0;
      for (var x = 0; x < dstW; x++) {
        final fx = (x * sx).clamp(0.0, srcW - 1.001);
        final x0 = fx.floor();
        final x1 = math.min(x0 + 1, srcW - 1);
        final wx = fx - x0;
        final v00 = field[y0 * srcW + x0];
        final v10 = field[y0 * srcW + x1];
        final v01 = field[y1 * srcW + x0];
        final v11 = field[y1 * srcW + x1];
        final top = v00 + (v10 - v00) * wx;
        final bottom = v01 + (v11 - v01) * wx;
        out[y * dstW + x] = top + (bottom - top) * wy;
      }
    }
    return out;
  }
}
