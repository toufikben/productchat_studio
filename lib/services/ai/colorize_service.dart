import 'dart:io';

import 'package:image/image.dart' as img;

import '../../models/edit_request.dart';

/// Lightweight artistic colorization.
/// This is NOT AI photo restoration.
/// It applies a controlled color mapping while preserving luminance.
class ColorizeService {
  Future<EditResult> colorize(String inputPath) async {
    final sw = Stopwatch()..start();

    try {
      final path = inputPath.trim();

      if (path.isEmpty) {
        return const EditResult.failure('Invalid input image path');
      }

      final file = File(path);

      if (!await file.exists()) {
        return const EditResult.failure('Input image does not exist');
      }

      if (await file.length() <= 0) {
        return const EditResult.failure('Input image is empty');
      }

      final bytes = await file.readAsBytes();

      if (bytes.isEmpty) {
        return const EditResult.failure('Unable to read input image');
      }

      final src = img.decodeImage(bytes);

      if (src == null || src.width <= 0 || src.height <= 0) {
        return const EditResult.failure('Unable to decode input image');
      }

      final out = img.Image(
        width: src.width,
        height: src.height,
        numChannels: 4,
      );

      for (var y = 0; y < src.height; y++) {
        for (var x = 0; x < src.width; x++) {
          final p = src.getPixel(x, y);

          final luminance =
              (0.299 * p.r +
                      0.587 * p.g +
                      0.114 * p.b)
                  .clamp(0.0, 255.0);

          final color = _luminanceToColor(luminance);

          // Preserve luminance instead of replacing it completely.
          final sourceLum = luminance <= 1.0
              ? 1.0
              : luminance;

          final factor = sourceLum / 128.0;

          final r = (color.$1 * factor)
              .clamp(0.0, 255.0)
              .round();

          final g = (color.$2 * factor)
              .clamp(0.0, 255.0)
              .round();

          final b = (color.$3 * factor)
              .clamp(0.0, 255.0)
              .round();

          out.setPixelRgba(
            x,
            y,
            r,
            g,
            b,
            p.a.toInt().clamp(0, 255),
          );
        }
      }

      final timestamp = DateTime.now().microsecondsSinceEpoch;
      final outputPath = path.replaceAll(
        RegExp(r'\.[^.]+$'),
        '_colorized_$timestamp.png',
      );

      final encoded = img.encodePng(out);

      if (encoded.isEmpty) {
        return const EditResult.failure(
          'Failed to encode colorized image',
        );
      }

      final outputFile = File(outputPath);

      await outputFile.writeAsBytes(
        encoded,
        flush: true,
      );

      if (!await outputFile.exists() ||
          await outputFile.length() <= 0) {
        return const EditResult.failure(
          'Colorize output was not created',
        );
      }

      return EditResult(
        ok: true,
        outputPath: outputPath,
        creditsUsed: 2,
        duration: sw.elapsed,
      );
    } catch (e) {
      return EditResult(
        ok: false,
        error: 'Colorization failed: $e',
        duration: sw.elapsed,
      );
    }
  }

  (int, int, int) _luminanceToColor(double lum) {
    if (lum < 35) {
      return (25, 22, 20);
    }

    if (lum < 75) {
      return (75, 58, 45);
    }

    if (lum < 120) {
      return (145, 105, 75);
    }

    if (lum < 170) {
      return (195, 155, 115);
    }

    if (lum < 220) {
      return (225, 200, 165);
    }

    return (245, 235, 220);
  }
}
