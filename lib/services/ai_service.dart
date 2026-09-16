export 'ai/migan_service.dart';
export 'ai/birefnet_service.dart';
export 'ai/relight_service.dart';
export 'ai/colorize_service.dart';
export 'model_manager.dart';

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;

import '../models/edit_request.dart';
import 'ai/birefnet_service.dart';
import 'ai/migan_service.dart';
import 'ai/relight_service.dart';

class BorderCutService {
  static const MethodChannel _channel =
      MethodChannel('com.productchat/seika');

  Future<EditResult> removeBg(String inputPath) async {
    final sw = Stopwatch()..start();

    try {
      final file = File(inputPath);

      if (!await file.exists()) {
        return const EditResult.failure(
          'Input image does not exist',
        );
      }

      final out =
          await _channel.invokeMapMethod<String, dynamic>('removeBg', {
        'path': inputPath,
        'quality': 'fast',
      });

      if (out == null || out['ok'] != true) {
        return EditResult(
          ok: false,
          error: out?['error']?.toString() ??
              'Fast background removal failed',
          duration: sw.elapsed,
        );
      }

      final outputPath = out['outputPath']?.toString();

      if (outputPath == null ||
          outputPath.isEmpty ||
          !await File(outputPath).exists()) {
        return EditResult(
          ok: false,
          error: 'Background removal output was not created',
          duration: sw.elapsed,
        );
      }

      return EditResult(
        ok: true,
        outputPath: outputPath,
        creditsUsed: 1,
        duration: sw.elapsed,
      );
    } on PlatformException catch (e) {
      return EditResult(
        ok: false,
        error: '${e.code}: ${e.message}',
        duration: sw.elapsed,
      );
    } catch (e) {
      return EditResult(
        ok: false,
        error: '$e',
        duration: sw.elapsed,
      );
    }
  }
}

class SeikaService {
  static const MethodChannel _channel =
      MethodChannel('com.productchat/seika');

  Future<EditResult> inpaint(
    String imagePath,
    String maskPath,
  ) async {
    final sw = Stopwatch()..start();

    if (imagePath.trim().isEmpty || maskPath.trim().isEmpty) {
      return const EditResult.failure(
        'A real mask is required for inpainting',
      );
    }

    final imageFile = File(imagePath);
    final maskFile = File(maskPath);

    if (!await imageFile.exists()) {
      return const EditResult.failure(
        'Input image does not exist',
      );
    }

    if (!await maskFile.exists()) {
      return const EditResult.failure(
        'Mask file does not exist',
      );
    }

    try {
      final out =
          await _channel.invokeMapMethod<String, dynamic>('inpaint', {
        'path': imagePath,
        'maskPath': maskPath,
      });

      if (out == null || out['ok'] != true) {
        return EditResult(
          ok: false,
          error: out?['error']?.toString() ??
              'LaMa inpainting failed',
          duration: sw.elapsed,
        );
      }

      final outputPath = out['outputPath']?.toString();

      if (outputPath == null ||
          outputPath.isEmpty ||
          !await File(outputPath).exists()) {
        return EditResult(
          ok: false,
          error: 'LaMa output was not created',
          duration: sw.elapsed,
        );
      }

      return EditResult(
        ok: true,
        outputPath: outputPath,
        creditsUsed: 3,
        duration: sw.elapsed,
      );
    } on PlatformException catch (e) {
      return EditResult(
        ok: false,
        error: '${e.code}: ${e.message}',
        duration: sw.elapsed,
      );
    } catch (e) {
      return EditResult(
        ok: false,
        error: '$e',
        duration: sw.elapsed,
      );
    }
  }
}

class BasicEnhanceService {
  Future<EditResult> enhance(
    String inputPath, {
    int factor = 2,
    bool sharpen = true,
    bool denoise = false,
  }) async {
    final sw = Stopwatch()..start();

    try {
      if (factor < 1 || factor > 4) {
        return const EditResult.failure(
          'Enhancement factor must be between 1 and 4',
        );
      }

      final bytes = await File(inputPath).readAsBytes();
      final src = img.decodeImage(bytes);

      if (src == null) {
        return const EditResult.failure(
          'Unable to decode image',
        );
      }

      var out = img.copyResize(
        src,
        width: src.width * factor,
        height: src.height * factor,
        interpolation: img.Interpolation.cubic,
      );

      if (denoise) {
        out = img.gaussianBlur(out, radius: 1);
      }

      if (sharpen) {
        out = _unsharp(out, amount: 0.5, radius: 1);
      }

      final path = inputPath.replaceFirst(
        RegExp(r'\.[^.]+$'),
        '_enhanced.png',
      );

      final encoded = img.encodePng(out);

      if (encoded.isEmpty) {
        return const EditResult.failure(
          'Failed to encode enhanced image',
        );
      }

      await File(path).writeAsBytes(encoded);

      if (!await File(path).exists()) {
        return const EditResult.failure(
          'Enhanced image was not created',
        );
      }

      return EditResult(
        ok: true,
        outputPath: path,
        creditsUsed: 2,
        duration: sw.elapsed,
      );
    } catch (e) {
      return EditResult(
        ok: false,
        error: '$e',
        duration: sw.elapsed,
      );
    }
  }

  img.Image _unsharp(
    img.Image src, {
    required double amount,
    required int radius,
  }) {
    final blurred = img.gaussianBlur(
      src,
      radius: radius,
    );

    final out = img.Image(
      width: src.width,
      height: src.height,
      numChannels: 4,
    );

    for (var y = 0; y < src.height; y++) {
      for (var x = 0; x < src.width; x++) {
        final s = src.getPixel(x, y);
        final b = blurred.getPixel(x, y);

        out.setPixelRgba(
          x,
          y,
          (s.r + amount * (s.r - b.r))
              .round()
              .clamp(0, 255),
          (s.g + amount * (s.g - b.g))
              .round()
              .clamp(0, 255),
          (s.b + amount * (s.b - b.b))
              .round()
              .clamp(0, 255),
          s.a.toInt().clamp(0, 255),
        );
      }
    }

    return out;
  }
}

class ShadowService {
  Future<EditResult> addShadow(
    String inputPath, {
    String type = 'natural',
    double intensity = 0.35,
  }) async {
    try {
      final bytes = await File(inputPath).readAsBytes();
      final src = img.decodeImage(bytes);

      if (src == null) {
        return const EditResult.failure(
          'Unable to decode image',
        );
      }

      final clampedIntensity =
          intensity.clamp(0.0, 1.0);

      final blurRadius = switch (type) {
        'hard' => 3,
        'natural' => 18,
        _ => 12,
      };

      final dx = switch (type) {
        'hard' => 6,
        'natural' => 10,
        _ => 6,
      };

      final dy = switch (type) {
        'hard' => 6,
        'natural' => 14,
        _ => 8,
      };

      final alpha = _extractAlpha(src);

      final shifted = _shift(
        alpha,
        src.width,
        src.height,
        dx,
        dy,
      );

      final blurred = _blur(
        shifted,
        src.width,
        src.height,
        blurRadius,
      );

      final out = img.Image(
        width: src.width,
        height: src.height,
        numChannels: 4,
      );

      for (var y = 0; y < src.height; y++) {
        for (var x = 0; x < src.width; x++) {
          final p = src.getPixel(x, y);

          final sourceAlpha =
              p.a.toInt().clamp(0, 255) / 255.0;

          final shadowAlpha =
              (blurred[y * src.width + x] *
                      clampedIntensity) /
                  255.0;

          final finalShadowAlpha =
              shadowAlpha * (1.0 - sourceAlpha);

          final finalAlpha =
              sourceAlpha + finalShadowAlpha;

          if (finalAlpha <= 0) {
            out.setPixelRgba(
              x,
              y,
              0,
              0,
              0,
              0,
            );
          } else {
            out.setPixelRgba(
              x,
              y,
              (p.r * sourceAlpha / finalAlpha)
                  .round()
                  .clamp(0, 255),
              (p.g * sourceAlpha / finalAlpha)
                  .round()
                  .clamp(0, 255),
              (p.b * sourceAlpha / finalAlpha)
                  .round()
                  .clamp(0, 255),
              (finalAlpha * 255)
                  .round()
                  .clamp(0, 255),
            );
          }
        }
      }

      final path = inputPath.replaceFirst(
        RegExp(r'\.[^.]+$'),
        '_shadow.png',
      );

      await File(path).writeAsBytes(
        img.encodePng(out),
      );

      return EditResult(
        ok: true,
        outputPath: path,
        creditsUsed: 1,
      );
    } catch (e) {
      return EditResult(
        ok: false,
        error: '$e',
      );
    }
  }

  List<int> _extractAlpha(img.Image image) {
    final result =
        List<int>.filled(
      image.width * image.height,
      0,
    );

    for (var y = 0; y < image.height; y++) {
      for (var x = 0; x < image.width; x++) {
        result[y * image.width + x] =
            image.getPixel(x, y).a.toInt();
      }
    }

    return result;
  }

  List<int> _shift(
    List<int> src,
    int width,
    int height,
    int dx,
    int dy,
  ) {
    final out =
        List<int>.filled(
      width * height,
      0,
    );

    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final sx = x - dx;
        final sy = y - dy;

        if (sx >= 0 &&
            sx < width &&
            sy >= 0 &&
            sy < height) {
          out[y * width + x] =
              src[sy * width + sx];
        }
      }
    }

    return out;
  }

  List<int> _blur(
    List<int> src,
    int width,
    int height,
    int radius,
  ) {
    if (radius <= 0) return src;

    var current = src;

    for (var i = 0; i < 3; i++) {
      current = _boxBlur(
        current,
        width,
        height,
        radius,
      );
    }

    return current;
  }

  List<int> _boxBlur(
    List<int> src,
    int width,
    int height,
    int radius,
  ) {
    final out =
        List<int>.filled(
      width * height,
      0,
    );

    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        var sum = 0;
        var count = 0;

        for (var dy = -radius;
            dy <= radius;
            dy++) {
          for (var dx = -radius;
              dx <= radius;
              dx++) {
            final nx = x + dx;
            final ny = y + dy;

            if (nx >= 0 &&
                nx < width &&
                ny >= 0 &&
                ny < height) {
              sum +=
                  src[ny * width + nx];
              count++;
            }
          }
        }

        out[y * width + x] =
            (sum / count)
                .round()
                .clamp(0, 255);
      }
    }

    return out;
  }
}

class UpscaleService {
  static const MethodChannel _channel =
      MethodChannel('com.productchat/seika');

  Future<EditResult> upscale(
    String inputPath, {
    int factor = 2,
  }) async {
    final sw = Stopwatch()..start();

    if (factor < 2 || factor > 4) {
      return const EditResult.failure(
        'Upscale factor must be 2, 3 or 4',
      );
    }

    try {
      final out =
          await _channel.invokeMapMethod<String, dynamic>(
        'upscale',
        {
          'path': inputPath,
          'factor': factor,
        },
      );

      if (out == null || out['ok'] != true) {
        return EditResult(
          ok: false,
          error: out?['error']?.toString() ??
              'Upscale failed',
          duration: sw.elapsed,
        );
      }

      final outputPath =
          out['outputPath']?.toString();

      if (outputPath == null ||
          outputPath.isEmpty ||
          !await File(outputPath).exists()) {
        return EditResult(
          ok: false,
          error: 'Upscale output was not created',
          duration: sw.elapsed,
        );
      }

      return EditResult(
        ok: true,
        outputPath: outputPath,
        creditsUsed: 2,
        duration: sw.elapsed,
      );
    } on PlatformException catch (e) {
      return EditResult(
        ok: false,
        error: '${e.code}: ${e.message}',
        duration: sw.elapsed,
      );
    } catch (e) {
      return EditResult(
        ok: false,
        error: '$e',
        duration: sw.elapsed,
      );
    }
  }
}

class AiService {
  final BorderCutService _border =
      BorderCutService();

  final BasicEnhanceService _enhance =
      BasicEnhanceService();

  final ShadowService _shadow =
      ShadowService();

  final RelightService _relight =
      RelightService();

  final SeikaService _seika =
      SeikaService();

  final MIGanService _migan =
      MIGanService();

  final BiRefNetService _birefnet =
      BiRefNetService();

  Future<EditResult> apply(
    String imagePath,
    EditOp op, {
    String? maskPath,
    String removeBgQuality = 'fast',
  }) async {
    if (imagePath.trim().isEmpty) {
      return const EditResult.failure(
        'Invalid image path',
      );
    }

    final imageFile = File(imagePath);

    if (!await imageFile.exists() ||
        await imageFile.length() <= 0) {
      return const EditResult.failure(
        'Image file was not found',
      );
    }

    switch (op) {
      case EditOp.removeBg:
        switch (removeBgQuality.toLowerCase()) {
          case 'fast':
            return _border.removeBg(imagePath);
          case 'balanced':
          case 'best':
            return _birefnet.removeBg(imagePath);
          default:
            return const EditResult.failure(
              'Unsupported background-removal quality',
            );
        }

      case EditOp.inpaint:
        if (maskPath == null ||
            maskPath.trim().isEmpty) {
          return const EditResult.failure(
            'A mask is required for inpainting',
          );
        }

        final inpaintMask = File(maskPath);
        if (!await inpaintMask.exists() ||
            await inpaintMask.length() <= 0) {
          return const EditResult.failure(
            'Mask file was not found for inpainting',
          );
        }

        return _seika.inpaint(
          imagePath,
          maskPath,
        );

      case EditOp.enhance:
        return _enhance.enhance(
          imagePath,
          factor: 2,
        );

      case EditOp.shadow:
        return _shadow.addShadow(
          imagePath,
        );

      case EditOp.relight:
        return _relight.relight(
          imagePath,
        );

      case EditOp.conversational:
        if (maskPath == null ||
            maskPath.trim().isEmpty) {
          return const EditResult.failure(
            'A mask is required for conversational editing',
          );
        }

        final conversationalMask = File(maskPath);
        if (!await conversationalMask.exists() ||
            await conversationalMask.length() <= 0) {
          return const EditResult.failure(
            'Mask file was not found for conversational editing',
          );
        }

        // MI-GAN is an inpainting engine,
        // not a background matting engine.
        return _migan.inpaint(
          imagePath,
          maskPath,
        );

      default:
        return const EditResult.failure(
          'Operation is not available through AiService',
        );
    }
  }
}
