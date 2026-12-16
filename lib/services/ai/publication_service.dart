import 'dart:io';

import 'package:image/image.dart' as img;

import '../../core/constants.dart';
import '../../models/edit_request.dart';
import '../../models/platform_spec.dart';
import '../output_paths.dart';

/// Prepares a photo so it passes a marketplace's image rules.
///
/// ## Why this is not just "resize"
///
/// `PlatformSpec` has carried five real marketplace rulebooks since the
/// compliance check was written, and every one of them was used *only* to
/// report problems. The advice was correct and the export ignored it: a seller
/// could be told "Amazon wants 1000px and a white background", resize by hand,
/// guess at the background, and come back to be told the file was now 12MB when
/// Amazon takes 10.
///
/// This closes the loop. One operation reads the spec and does the things it
/// asks for - background, shape, minimum size, file size - and refuses when a
/// rule cannot be met rather than silently shipping something that fails.
///
/// ## Order matters
///
/// The steps are not interchangeable. Padding happens to the flattened image so
/// the product is not squashed; the background goes on before any resize so the
/// white stays white (resampling a product edge onto white afterwards leaves a
/// grey rim); and the file-size pass happens last, because it is the only step
/// entitled to change the dimensions the earlier steps established.
class PublicationService {
  Future<EditResult> prepare(
    String imagePath, {
    required String platform,
  }) async {
    final sw = Stopwatch()..start();
    final spec = PlatformSpec.byName(platform);

    try {
      final source = img.decodeImage(await File(imagePath).readAsBytes());
      if (source == null) {
        return EditResult(
          ok: false,
          error: 'PUBLISH_DECODE_FAILED',
          duration: sw.elapsed,
        );
      }

      final bg = _parseHex(spec.bgHex);

      // 1. Flatten onto the required background. A cut-out carries alpha, and
      // JPEG has nowhere to put it - the saving step would fill those pixels
      // with black, which is exactly what a marketplace rejects.
      var canvas = _flatten(source, bg);

      // 2. Square, when the marketplace wants square. Padding rather than
      // cropping: cropping to a square throws away the ends of a tall product,
      // which is the product.
      if (spec.squareOnly && canvas.width != canvas.height) {
        canvas = _padToSquare(canvas, bg);
      }

      // 3. Enforce the minimum size. Shipping a 500px image where 1000px is
      // required is a guaranteed rejection, so a resize beats a refusal here.
      //
      // The *short* edge is what gets scaled to the minimum, not the long one.
      // `PlatformSpec` describes its number as a minimum on the longest side,
      // but `ComplianceService` checks both dimensions against it - and the
      // checker is what a seller is judged by, since it runs on the file after
      // it is written. Scaling the long edge leaves a 400x300 photo at
      // 1000x750, which this app's own checker then fails on DIMENSIONS. The
      // stricter reading is the one that has to be satisfied, so that is the
      // one implemented.
      //
      // Only the *minimum* is enforced. `recommendedSize` is deliberately not
      // applied: a cubic resample from 1000px to Amazon's 2000px produces a
      // soft image that looks worse than the crisp original it replaced, and
      // this app already has two real upscalers for that job. The screen offers
      // them; this operation does not pretend a resample is one.
      final shortest =
          canvas.width < canvas.height ? canvas.width : canvas.height;
      if (shortest < spec.minSize) {
        canvas = _scaleToShortSide(canvas, spec.minSize);
      }

      // 4. Fit inside the marketplace's file-size ceiling. Only ever lowers
      // quality or dimensions - never raises them back over a rule that was
      // already satisfied.
      final format = _encodeFormat(spec.format);
      final outPath = nextOutputPath(imagePath, '_publish', ext: format);

      var quality = 92;
      var bytes = _encode(canvas, format, quality);

      while (bytes.length > spec.maxFileMb * 1024 * 1024 && quality > 50) {
        quality -= 8;
        bytes = _encode(canvas, format, quality);
      }

      // If quality alone cannot get there, shrink. This is the last resort and
      // deliberately occurs after the size steps, so a 2200px image meeting a
      // 10MB cap ends up slightly smaller rather than unshippable. It stops at
      // the minimum size: going under it would trade one rejection for another.
      while (bytes.length > spec.maxFileMb * 1024 * 1024 &&
          (canvas.width > spec.minSize && canvas.height > spec.minSize)) {
        final w = (canvas.width * 0.9).round().clamp(1, 8192).toInt();
        final h = (canvas.height * 0.9).round().clamp(1, 8192).toInt();
        canvas = img.copyResize(
          canvas,
          width: w,
          height: h,
          interpolation: img.Interpolation.average,
        );
        quality = 92;
        bytes = _encode(canvas, format, quality);
      }

      // Refuse rather than hand back a file that will be rejected. This is the
      // case where the marketplace rules cannot all be satisfied at once - a
      // large minimum size and a small file cap - and pretending otherwise
      // sends the seller to a rejection they cannot diagnose.
      if (bytes.length > spec.maxFileMb * 1024 * 1024) {
        return EditResult(
          ok: false,
          error: 'PUBLISH_TOO_LARGE:${spec.maxFileMb}',
          duration: sw.elapsed,
        );
      }

      await File(outPath).writeAsBytes(bytes, flush: true);

      // The coverage floor is not enforced here on purpose: raising it means
      // cropping, and cropping the product is worse than a warning. The screen
      // runs `ComplianceService.check` on this file afterwards, which measures
      // coverage against the same spec - so the two cannot disagree.
      return EditResult(
        ok: true,
        outputPath: outPath,
        creditsUsed: AppConstants.creditsPerShadow,
        duration: sw.elapsed,
      );
    } catch (e) {
      return EditResult(
        ok: false,
        error: 'PUBLISH_FAILED: $e',
        duration: sw.elapsed,
      );
    }
  }

  /// The extension the output actually carries.
  ///
  /// The `image` package's WebP encoder is lossless-only, so a WebP spec is
  /// written as JPEG - and then the file must be named `.jpg`, or the
  /// marketplace validates an extension the bytes do not have.
  static String _encodeFormat(String specFormat) =>
      specFormat.toLowerCase() == 'png' ? 'png' : 'jpg';

  /// Fills alpha with [bg], producing an opaque image.
  img.Image _flatten(img.Image source, img.Color bg) {
    final out = img.Image(
      width: source.width,
      height: source.height,
      numChannels: 3,
    );
    img.fill(out, color: bg);

    final br = bg.r.toDouble();
    final bgg = bg.g.toDouble();
    final bb = bg.b.toDouble();

    for (var y = 0; y < source.height; y++) {
      for (var x = 0; x < source.width; x++) {
        final p = source.getPixel(x, y);
        final a = source.hasAlpha ? p.a.toDouble() / 255.0 : 1.0;
        if (a <= 0) continue;

        out.setPixelRgb(
          x,
          y,
          (p.r.toDouble() * a + br * (1 - a)).round(),
          (p.g.toDouble() * a + bgg * (1 - a)).round(),
          (p.b.toDouble() * a + bb * (1 - a)).round(),
        );
      }
    }
    return out;
  }

  /// Adds background margins until the image is square, centred.
  img.Image _padToSquare(img.Image source, img.Color bg) {
    final side = source.width > source.height ? source.width : source.height;
    final out = img.Image(width: side, height: side, numChannels: 3);
    img.fill(out, color: bg);

    final dx = (side - source.width) ~/ 2;
    final dy = (side - source.height) ~/ 2;
    img.compositeImage(out, source, dstX: dx, dstY: dy);
    return out;
  }

  /// Scales so the *short* edge becomes [edge], preserving aspect.
  ///
  /// Scaling the short edge is what makes both dimensions clear a rule that is
  /// stated per-edge. It also means a very wide panorama is enlarged more than
  /// a square would be, which is correct: a 3000x400 strip has 400px of usable
  /// height and no marketplace accepts that.
  img.Image _scaleToShortSide(img.Image source, int edge) {
    final shortest =
        source.width < source.height ? source.width : source.height;
    if (shortest >= edge) return source;

    final scale = edge / shortest;
    return img.copyResize(
      source,
      width: (source.width * scale).round().clamp(1, 8192).toInt(),
      height: (source.height * scale).round().clamp(1, 8192).toInt(),
      interpolation: img.Interpolation.cubic,
    );
  }

  List<int> _encode(img.Image image, String format, int quality) {
    switch (format) {
      case 'png':
        return img.encodePng(image);
      case 'jpg':
      default:
        return img.encodeJpg(image, quality: quality);
    }
  }

  img.Color _parseHex(String hex) {
    final clean = hex.replaceFirst('#', '');
    final value = int.tryParse(clean, radix: 16) ?? 0xFFFFFF;
    return img.ColorRgb8(
      (value >> 16) & 0xFF,
      (value >> 8) & 0xFF,
      value & 0xFF,
    );
  }
}
