import 'dart:io';
import 'package:image/image.dart' as img;
import '../../models/edit_request.dart';

class RelightService {
  Future<EditResult> relight(
    String inputPath, {
    String style = 'studio',
    double intensity = 1.0,
  }) async {
    final sw = Stopwatch()..start();

    try {
      if (inputPath.trim().isEmpty) {
        return const EditResult.failure(
          'Invalid image path',
        );
      }

      final file = File(inputPath);

      if (!await file.exists()) {
        return const EditResult.failure(
          'Input image was not found',
        );
      }

      final bytes = await file.readAsBytes();

      if (bytes.isEmpty) {
        return const EditResult.failure(
          'Input image is empty',
        );
      }

      final src = img.decodeImage(bytes);

      if (src == null) {
        return const EditResult.failure(
          'Unable to decode image',
        );
      }

      const supportedStyles = <String>{
        'studio',
        'warm',
        'cool',
        'natural',
        'dramatic',
      };

      final normalizedStyle =
          supportedStyles.contains(style)
              ? style
              : 'studio';

      final safeIntensity =
          intensity.clamp(0.25, 2.0).toDouble();

      final preset =
          switch (normalizedStyle) {
        'warm' => (
            r: 1.10,
            g: 1.02,
            b: 0.92,
            contrast: 1.05,
          ),
        'cool' => (
            r: 0.92,
            g: 1.00,
            b: 1.12,
            contrast: 1.05,
          ),
        'natural' => (
            r: 1.02,
            g: 1.02,
            b: 1.00,
            contrast: 1.00,
          ),
        'dramatic' => (
            r: 1.00,
            g: 1.00,
            b: 1.00,
            contrast: 1.35,
          ),
        _ => (
            r: 1.05,
            g: 1.05,
            b: 1.05,
            contrast: 1.10,
          ),
      };

      final out = img.Image(
        width: src.width,
        height: src.height,
        numChannels: 4,
      );

      for (var y = 0; y < src.height; y++) {
        for (var x = 0; x < src.width; x++) {
          final p = src.getPixel(x, y);

          final originalR = p.r.toDouble();
          final originalG = p.g.toDouble();
          final originalB = p.b.toDouble();

          double r =
              originalR * preset.r;

          double g =
              originalG * preset.g;

          double b =
              originalB * preset.b;

          r = (r - 128.0) *
                  preset.contrast +
              128.0;

          g = (g - 128.0) *
                  preset.contrast +
              128.0;

          b = (b - 128.0) *
                  preset.contrast +
              128.0;

          // Blend intensity around the original image.
          r = originalR +
              (r - originalR) *
                  safeIntensity;

          g = originalG +
              (g - originalG) *
                  safeIntensity;

          b = originalB +
              (b - originalB) *
                  safeIntensity;

          out.setPixelRgba(
            x,
            y,
            r.round().clamp(0, 255),
            g.round().clamp(0, 255),
            b.round().clamp(0, 255),
            p.a.toInt().clamp(0, 255),
          );
        }
      }

      final timestamp = DateTime.now().microsecondsSinceEpoch;
      final outputPath = inputPath.replaceAll(
        RegExp(r'\.[^.]+$'),
        '_relight_$timestamp.png',
      );

      final encoded = img.encodePng(out);

      if (encoded.isEmpty) {
        return const EditResult.failure(
          'Failed to encode relighted image',
        );
      }

      final outputFile = File(outputPath);

      await outputFile.writeAsBytes(
        encoded,
        flush: true,
      );

      if (!await outputFile.exists() ||
          await outputFile.length() == 0) {
        return const EditResult.failure(
          'Relight output was not created',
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
        error: 'Relight failed: $e',
        duration: sw.elapsed,
      );
    }
  }
}
