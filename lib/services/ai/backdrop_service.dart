import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

import '../../core/constants.dart';
import '../../models/edit_request.dart';
import '../output_paths.dart';

/// Puts a new background behind a cut-out.
///
/// ## Why this exists
///
/// The app could already isolate the product and could already tell the seller
/// that a marketplace wants the background gone - `complianceFixReplaceBg`
/// literally reads "remove or replace the background" - but only removal was
/// possible. Replacement is the feature sellers actually ask for: a white
/// studio sweep for Amazon, a soft grey for Etsy, a marble surface for a
/// lifestyle listing. Doing it as "cut out, then find an editor" is the step
/// where most people give up.
///
/// ## Why it takes no model
///
/// The hard part - deciding which pixels are the product - is already solved by
/// the cut-out. Compositing an RGBA image onto a background is pixel
/// arithmetic, and shipping a network for it would add megabytes to do
/// something exact maths already does better.
///
/// ## What it does with the product's own edge
///
/// A cut-out composited straight onto a background keeps its opacity, so a
/// hairline of the old background survives at the silhouette and the product
/// looks stuck on. Two things fix that: the alpha is feathered slightly inward
/// so the edge blends, and an optional contact shadow is cast from the alpha
/// itself, which is what makes a product look like it is standing on a surface
/// rather than floating over one.
class BackdropService {
  /// Renders [cutoutPath] over a background.
  ///
  /// [colorHex] is `#RRGGBB`. The named presets exist because a hex field is a
  /// worse answer than "White" for the most common request, and because each
  /// marketplace has a house colour that sellers are told to match.
  static const white = 0xFFFFFFFF;
  static const lightGrey = 0xFFF2F3F5;
  static const warmGrey = 0xFFEAE6E1;
  static const charcoal = 0xFF2B2D30;
  static const cream = 0xFFFBF7F0;

  static const presets = <String, int>{
    'white': white,
    'lightGrey': lightGrey,
    'warmGrey': warmGrey,
    'cream': cream,
    'charcoal': charcoal,
  };

  Future<EditResult> replace(
    String cutoutPath, {
    String preset = 'white',
    int? color,
    bool contactShadow = true,
    double shadowStrength = 0.35,
    double feather = 1.0,
  }) async {
    final sw = Stopwatch()..start();
    try {
      final source = img.decodeImage(await File(cutoutPath).readAsBytes());
      if (source == null) {
        return EditResult(
          ok: false,
          error: 'BACKDROP_DECODE_FAILED',
          duration: sw.elapsed,
        );
      }

      // The cut-out must actually carry alpha. Handing this a flattened photo
      // would composite an opaque rectangle and look like a solid colour with
      // no product on it - worth refusing loudly rather than returning.
      if (!source.hasAlpha) {
        return EditResult(
          ok: false,
          error: 'BACKDROP_NEEDS_CUTOUT',
          duration: sw.elapsed,
        );
      }

      final bg = color ?? presets[preset] ?? white;
      final r = (bg >> 16) & 0xFF;
      final g = (bg >> 8) & 0xFF;
      final b = bg & 0xFF;

      final w = source.width;
      final h = source.height;

      final out = img.Image(width: w, height: h, numChannels: 4);
      img.fill(out, color: img.ColorRgba8(r, g, b, 255));

      // The shadow is drawn from the alpha channel before the product is laid
      // on top, so it falls behind the product instead of over it.
      if (contactShadow && shadowStrength > 0) {
        _castShadow(
          out,
          source,
          strength: shadowStrength,
          background: img.ColorRgba8(r, g, b, 255),
        );
      }

      _composite(out, source, feather: feather);

      final path = nextOutputPath(cutoutPath, '_backdrop');
      final encoded = img.encodePng(out);
      if (encoded.isEmpty) {
        return EditResult(
          ok: false,
          error: 'BACKDROP_ENCODE_FAILED',
          duration: sw.elapsed,
        );
      }
      await File(path).writeAsBytes(encoded);

      return EditResult(
        ok: true,
        outputPath: path,
        // Composite arithmetic plus one alpha convolution. Priced with shadow,
        // which does comparable per-pixel work.
        creditsUsed: AppConstants.creditsPerShadow,
        duration: sw.elapsed,
      );
    } catch (e) {
      return EditResult(
        ok: false,
        error: 'BACKDROP_FAILED: $e',
        duration: sw.elapsed,
      );
    }
  }

  /// [composite] exposed for tests.
  ///
  /// The blend is the whole correctness of this service and it cannot be
  /// observed through `replace()`, which needs a file on disk and a 114MB
  /// model's output. Testing the arithmetic directly is the only way to pin it.
  void compositeForTest(img.Image out, img.Image source,
          {double feather = 1.0}) =>
      _composite(out, source, feather: feather);

  /// Blends the cut-out onto [out], softening the silhouette.
  ///
  /// The feather is applied to the alpha only. Blurring the colour would smear
  /// the product's own edge into the background, which is the artefact this is
  /// meant to remove.
  void _composite(img.Image out, img.Image source, {double feather = 1.0}) {
    final w = out.width;
    final h = out.height;

    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final a = _featheredAlpha(source, x, y, feather);
        if (a <= 0) continue;

        final p = source.getPixel(x, y);
        final bgPix = out.getPixel(x, y);

        // Standard source-over. Where the product is opaque this is just the
        // product; where it is semi-transparent the background shows through by
        // exactly the amount the matte says it should.
        final aFrac = a;
        final dstR = bgPix.r.toDouble();
        final dstG = bgPix.g.toDouble();
        final dstB = bgPix.b.toDouble();

        out.setPixelRgba(
          x,
          y,
          (p.r.toDouble() * aFrac + dstR * (1 - aFrac)).round(),
          (p.g.toDouble() * aFrac + dstG * (1 - aFrac)).round(),
          (p.b.toDouble() * aFrac + dstB * (1 - aFrac)).round(),
          255,
        );
      }
    }
  }

  /// Alpha at (x, y), averaged over a small neighbourhood.
  ///
  /// A cut-out's edge is one or two pixels of intermediate alpha over a hard
  /// step. That reads as a jagged rim once it sits on a different colour.
  /// Averaging the alpha - and only the alpha - turns the step into a ramp
  /// without touching the product's colours.
  double _featheredAlpha(img.Image source, int x, int y, double feather) {
    if (feather <= 0) return source.getPixel(x, y).a.toDouble() / 255.0;

    final radius = feather.round().clamp(1, 4);
    var sum = 0.0;
    var count = 0;

    for (var dy = -radius; dy <= radius; dy++) {
      final yy = y + dy;
      if (yy < 0 || yy >= source.height) continue;
      for (var dx = -radius; dx <= radius; dx++) {
        final xx = x + dx;
        if (xx < 0 || xx >= source.width) continue;
        sum += source.getPixel(xx, yy).a.toDouble() / 255.0;
        count++;
      }
    }
    if (count == 0) return 0.0;
    return sum / count;
  }

  /// Darkens the background under the product, offset slightly downward.
  ///
  /// Without this a composited product floats. The offset is what sells it: a
  /// shadow directly under the silhouette reads as a glow, one dropped a few
  /// pixels down reads as contact with a surface.
  void _castShadow(
    img.Image out,
    img.Image source, {
    required double strength,
    required img.Color background,
  }) {
    final w = out.width;
    final h = out.height;

    // Scale the offset with the image so a product shot at 800px gets the same
    // apparent gap as one at 3000px.
    final offsetY = math.max(2, (h * 0.008).round());
    final blur = math.max(4, (h * 0.02).round());

    // A blurred, offset copy of the alpha is the shadow's shape.
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final sy = y - offsetY;
        if (sy < 0 || sy >= source.height) continue;

        final alpha = _averageAlpha(source, x, sy, blur);
        if (alpha <= 0.01) continue;

        final shade = alpha * strength;
        final p = out.getPixel(x, y);
        out.setPixelRgba(
          x,
          y,
          (p.r.toDouble() * (1 - shade)).round(),
          (p.g.toDouble() * (1 - shade)).round(),
          (p.b.toDouble() * (1 - shade)).round(),
          255,
        );
      }
    }
  }

  /// Mean alpha in a box around (x, y), sampled on a grid.
  ///
  /// Sampling rather than summing every pixel keeps this linear in the image
  /// size: a 3000px photo would otherwise need nine million reads per row.
  double _averageAlpha(img.Image source, int x, int y, int radius) {
    final step = math.max(1, radius ~/ 4);
    var sum = 0.0;
    var count = 0;

    for (var dy = -radius; dy <= radius; dy += step) {
      final yy = y + dy;
      if (yy < 0 || yy >= source.height) continue;
      for (var dx = -radius; dx <= radius; dx += step) {
        final xx = x + dx;
        if (xx < 0 || xx >= source.width) continue;
        sum += source.getPixel(xx, yy).a.toDouble() / 255.0;
        count++;
      }
    }
    return count == 0 ? 0.0 : sum / count;
  }
}
