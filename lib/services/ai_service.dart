// ai_service.dart
//
// يصدّر الخدمات المساعدة للاستخدام خارج هذا الملف.
export 'ai/migan_service.dart';
export 'ai/birefnet_service.dart';
export 'ai/relight_service.dart';
export 'ai/colorize_service.dart';
export 'model_manager.dart';

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;

import '../core/constants.dart';
import '../models/edit_request.dart';
import 'output_paths.dart';
import 'model_manager.dart';
import 'ai/birefnet_service.dart';
import 'ai/colorize_service.dart';
import 'ai/depth_engine.dart';
import 'ai/migan_service.dart';
import 'ai/relight_service.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Fix C3: كانت هذه الكلاس تحمل اسم SeikaService، مما أنشأ تعارضاً مع
// lib/services/seika_service.dart التي تملك قناة مختلفة. أُعيدت التسمية
// إلى _InternalInpaintBridge لتمييزها بوضوح.
// ─────────────────────────────────────────────────────────────────────────────
class BorderCutService {
  static const MethodChannel _channel = MethodChannel('com.productchat/seika');

  Future<EditResult> removeBg(String inputPath) async {
    final sw = Stopwatch()..start();
    try {
      final file = File(inputPath);
      if (!await file.exists()) {
        return const EditResult.failure('Input image does not exist');
      }
      final out = await _channel.invokeMapMethod<String, dynamic>('removeBg', {
        'path': inputPath,
        'quality': 'fast',
      });
      if (out == null || out['ok'] != true) {
        final errorMsg =
            out?['error']?.toString() ?? 'Fast background removal failed';
        // Check for model not loaded error and provide helpful message
        if (errorMsg.contains('MODEL_NOT_LOADED')) {
          return EditResult(
            ok: false,
            error:
                'Background removal requires the PatchMatch algorithm. No download needed - it works offline!',
            duration: sw.elapsed,
          );
        }
        return EditResult(
          ok: false,
          error: errorMsg,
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
          duration: sw.elapsed);
    } on PlatformException catch (e) {
      // Provide helpful message for model loading errors
      if (e.code == 'MODEL_NOT_LOADED') {
        return EditResult(
          ok: false,
          error: 'Background removal is processing your image...',
          duration: sw.elapsed,
        );
      }
      return EditResult(
          ok: false, error: '${e.code}: ${e.message}', duration: sw.elapsed);
    } catch (e) {
      return EditResult(ok: false, error: '$e', duration: sw.elapsed);
    }
  }
}

// Fix C3: الكلاس الداخلية للـ inpaint عبر قناة com.productchat/seika.
// لا تُستخدم خارج هذا الملف؛ أي استخدام خارجي يجب أن يعبر seika_service.dart.
class _InternalInpaintBridge {
  static const MethodChannel _channel = MethodChannel('com.productchat/seika');

  Future<EditResult> inpaint(String imagePath, String maskPath) async {
    final sw = Stopwatch()..start();
    if (imagePath.trim().isEmpty || maskPath.trim().isEmpty) {
      return const EditResult.failure('A real mask is required for inpainting');
    }
    if (!await File(imagePath).exists()) {
      return const EditResult.failure('Input image does not exist');
    }
    if (!await File(maskPath).exists()) {
      return const EditResult.failure('Mask file does not exist');
    }
    try {
      final out = await _channel.invokeMapMethod<String, dynamic>('inpaint', {
        'path': imagePath,
        'maskPath': maskPath,
      });
      if (out == null || out['ok'] != true) {
        return EditResult(
          ok: false,
          error: out?['error']?.toString() ?? 'LaMa inpainting failed',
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
          duration: sw.elapsed);
    } on PlatformException catch (e) {
      return EditResult(
          ok: false, error: '${e.code}: ${e.message}', duration: sw.elapsed);
    } catch (e) {
      return EditResult(ok: false, error: '$e', duration: sw.elapsed);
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
            'Enhancement factor must be between 1 and 4');
      }
      final bytes = await File(inputPath).readAsBytes();
      final src = img.decodeImage(bytes);
      if (src == null) {
        return const EditResult.failure('Unable to decode image');
      }
      var out = img.copyResize(
        src,
        width: src.width * factor,
        height: src.height * factor,
        interpolation: img.Interpolation.cubic,
      );
      if (denoise) out = img.gaussianBlur(out, radius: 1);
      if (sharpen) out = _unsharp(out, amount: 0.5, radius: 1);

      final path = _outputPath(inputPath, '_enhanced');
      final encoded = img.encodePng(out);
      if (encoded.isEmpty) {
        return const EditResult.failure('Failed to encode enhanced image');
      }
      await File(path).writeAsBytes(encoded);
      if (!await File(path).exists()) {
        return const EditResult.failure('Enhanced image was not created');
      }
      return EditResult(
          ok: true, outputPath: path, creditsUsed: 2, duration: sw.elapsed);
    } catch (e) {
      return EditResult(ok: false, error: '$e', duration: sw.elapsed);
    }
  }

  img.Image _unsharp(img.Image src,
      {required double amount, required int radius}) {
    final blurred = img.gaussianBlur(src, radius: radius);
    final out = img.Image(width: src.width, height: src.height, numChannels: 4);
    for (var y = 0; y < src.height; y++) {
      for (var x = 0; x < src.width; x++) {
        final s = src.getPixel(x, y);
        final b = blurred.getPixel(x, y);
        out.setPixelRgba(
          x,
          y,
          (s.r + amount * (s.r - b.r)).round().clamp(0, 255),
          (s.g + amount * (s.g - b.g)).round().clamp(0, 255),
          (s.b + amount * (s.b - b.b)).round().clamp(0, 255),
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
        return const EditResult.failure('Unable to decode image');
      }
      final clampedIntensity = intensity.clamp(0.0, 1.0);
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
      final shifted = _shift(alpha, src.width, src.height, dx, dy);
      final blurred = _blur(shifted, src.width, src.height, blurRadius);
      final out =
          img.Image(width: src.width, height: src.height, numChannels: 4);

      // Fix M2: الصياغة السابقة كانت تُحسب finalAlpha بطريقة تُفقد شفافية
      // المنتج عند دمج الظل. الصحيح: نضع الظل فقط في المناطق الشفافة
      // (sourceAlpha منخفض)، والمنتج يبقى فوقه كاملاً.
      for (var y = 0; y < src.height; y++) {
        for (var x = 0; x < src.width; x++) {
          final p = src.getPixel(x, y);
          final srcA = p.a.toInt().clamp(0, 255) / 255.0;
          // الظل يظهر فقط خلف المنتج (حيث srcA منخفض).
          final rawShadow =
              blurred[y * src.width + x] * clampedIntensity / 255.0;
          final shadowContrib = rawShadow * (1.0 - srcA);
          // اللون النهائي: مزج المنتج فوق الظل الأسود.
          final outA = srcA + shadowContrib;
          if (outA <= 0) {
            out.setPixelRgba(x, y, 0, 0, 0, 0);
          } else {
            // ألوان المنتج تبقى كما هي؛ الظل أسود شفاف تحته.
            final blendR = (p.r * srcA + 0 * shadowContrib) / outA;
            final blendG = (p.g * srcA + 0 * shadowContrib) / outA;
            final blendB = (p.b * srcA + 0 * shadowContrib) / outA;
            out.setPixelRgba(
              x,
              y,
              blendR.round().clamp(0, 255),
              blendG.round().clamp(0, 255),
              blendB.round().clamp(0, 255),
              (outA * 255).round().clamp(0, 255),
            );
          }
        }
      }
      final path = _outputPath(inputPath, '_shadow');
      await File(path).writeAsBytes(img.encodePng(out));
      return EditResult(ok: true, outputPath: path, creditsUsed: 1);
    } catch (e) {
      return EditResult(ok: false, error: '$e');
    }
  }

  List<int> _extractAlpha(img.Image image) {
    final result = List<int>.filled(image.width * image.height, 0);
    for (var y = 0; y < image.height; y++) {
      for (var x = 0; x < image.width; x++) {
        result[y * image.width + x] = image.getPixel(x, y).a.toInt();
      }
    }
    return result;
  }

  List<int> _shift(List<int> src, int width, int height, int dx, int dy) {
    final out = List<int>.filled(width * height, 0);
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final sx = x - dx;
        final sy = y - dy;
        if (sx >= 0 && sx < width && sy >= 0 && sy < height) {
          out[y * width + x] = src[sy * width + sx];
        }
      }
    }
    return out;
  }

  List<int> _blur(List<int> src, int width, int height, int radius) {
    if (radius <= 0) return src;
    var current = src;
    for (var i = 0; i < 3; i++) {
      current = _boxBlur(current, width, height, radius);
    }
    return current;
  }

  List<int> _boxBlur(List<int> src, int width, int height, int radius) {
    final out = List<int>.filled(width * height, 0);
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        var sum = 0;
        var count = 0;
        for (var dy = -radius; dy <= radius; dy++) {
          for (var dx = -radius; dx <= radius; dx++) {
            final nx = x + dx;
            final ny = y + dy;
            if (nx >= 0 && nx < width && ny >= 0 && ny < height) {
              sum += src[ny * width + nx];
              count++;
            }
          }
        }
        out[y * width + x] = (sum / count).round().clamp(0, 255);
      }
    }
    return out;
  }
}

class UpscaleService {
  static const MethodChannel _channel = MethodChannel('com.productchat/seika');
  final ModelManager _models;

  /// Path currently loaded into the native Real-ESRGAN session, so the ONNX
  /// session is not recreated on every upscale call.
  String? _loadedEsrganPath;

  UpscaleService({ModelManager? models}) : _models = models ?? ModelManager();

  Future<EditResult> upscale(String inputPath, {int factor = 2}) async {
    final sw = Stopwatch()..start();
    if (factor != 2 && factor != 4) {
      return const EditResult.failure('Upscale factor must be 2 or 4');
    }
    try {
      final loadError = await _ensureEsrganLoaded();
      if (loadError != null) return loadError;

      final out = await _channel.invokeMapMethod<String, dynamic>('upscale', {
        'path': inputPath,
        'factor': factor,
      });
      if (out == null || out['ok'] != true) {
        final errorMsg = out?['error']?.toString() ?? 'Upscale failed';
        // Check for model not loaded error
        if (errorMsg.contains('MODEL_NOT_LOADED')) {
          return EditResult(
              ok: false,
              error:
                  'Real-ESRGAN model is not loaded. Please go to Settings > Models to download it first.',
              duration: sw.elapsed);
        }
        return EditResult(ok: false, error: errorMsg, duration: sw.elapsed);
      }
      final outputPath = out['outputPath']?.toString();
      if (outputPath == null ||
          outputPath.isEmpty ||
          !await File(outputPath).exists()) {
        return EditResult(
            ok: false,
            error: 'Upscale output was not created',
            duration: sw.elapsed);
      }
      return EditResult(
          ok: true,
          outputPath: outputPath,
          creditsUsed: 2,
          duration: sw.elapsed);
    } on PlatformException catch (e) {
      // Provide helpful message for model loading errors
      if (e.code == 'MODEL_NOT_LOADED') {
        return EditResult(
            ok: false,
            error:
                'Real-ESRGAN model is not loaded. Please go to Settings > Models to download it first.',
            duration: sw.elapsed);
      }
      return EditResult(
          ok: false, error: '${e.code}: ${e.message}', duration: sw.elapsed);
    } catch (e) {
      return EditResult(ok: false, error: '$e', duration: sw.elapsed);
    }
  }

  /// Downloads/verifies the Real-ESRGAN model and loads it into the native
  /// session once per instance. Returns null on success or a failure result.
  Future<EditResult?> _ensureEsrganLoaded() async {
    final modelPath = await _models.readyPath(ModelManager.realEsrgan);
    if (modelPath == null) {
      return const EditResult.failure(
          'Real-ESRGAN model is not downloaded or failed SHA-256 verification.');
    }
    if (_loadedEsrganPath == modelPath) return null;
    try {
      final out = await _channel.invokeMapMethod<String, dynamic>(
        'loadModel',
        {'modelType': 'esrgan', 'modelPath': modelPath},
      );
      if (out == null || out['ok'] != true) {
        return EditResult.failure(out?['error']?.toString() ??
            'Failed to load the Real-ESRGAN model.');
      }
      _loadedEsrganPath = modelPath;
      return null;
    } on MissingPluginException {
      return const EditResult.failure(
          'Seika native bridge is not implemented on this platform.');
    } on PlatformException catch (e) {
      return EditResult.failure(
          'Failed to load Real-ESRGAN model: ${e.message ?? e.code}');
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ExportService — Fix C1/C2:
// EditOp.export كان يقع في default ويُرجع فشلاً صامتاً. الآن يُعالَج
// صراحةً: يضغط الصورة إلى JPEG بجودة 90 وينتج مساراً بـ _exported_<ts>.
// ─────────────────────────────────────────────────────────────────────────────
class ExportService {
  Future<EditResult> exportImage(
    String inputPath, {
    String format = 'jpg',
    int quality = 90,
  }) async {
    final sw = Stopwatch()..start();
    try {
      final file = File(inputPath);
      if (!await file.exists()) {
        return const EditResult.failure('Input image does not exist');
      }
      final bytes = await file.readAsBytes();
      final src = img.decodeImage(bytes);
      if (src == null) {
        return const EditResult.failure('Unable to decode image for export');
      }
      final path = _outputPath(inputPath, '_exported',
          ext: format == 'png' ? 'png' : 'jpg');
      final encoded = format == 'png'
          ? img.encodePng(src)
          // JPEG has no alpha channel: flatten onto white so transparent
          // remove-bg results don't come out with a black background.
          : img.encodeJpg(flattenOntoWhite(src), quality: quality);
      if (encoded.isEmpty) {
        return const EditResult.failure('Failed to encode image for export');
      }
      await File(path).writeAsBytes(encoded);
      return EditResult(
          ok: true, outputPath: path, creditsUsed: 0, duration: sw.elapsed);
    } catch (e) {
      return EditResult(ok: false, error: '$e', duration: sw.elapsed);
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared helper — يُنشئ مسار إخراج آمن من مسار الدخل.
// Fix H4: نستخدم stem الاسم فقط (بدون extension) لتجنّب تراكم الامتدادات.
// Fix audit batch 3: delegated to nextOutputPath (unique suffix + safe for
// extension-less inputs that previously overwrote the source file).
// ─────────────────────────────────────────────────────────────────────────────
String _outputPath(String input, String suffix, {String ext = 'png'}) =>
    nextOutputPath(input, suffix, ext: ext);

// ─────────────────────────────────────────────────────────────────────────────
// AiService — Fix C1/C2:
// أُضيفت cases صريحة لـ export, colorize, batch, recipe.
// batch و recipe تُرجعان رسالة واضحة بدل فشل صامت في default.
// ─────────────────────────────────────────────────────────────────────────────
class AiService {
  final BorderCutService _border = BorderCutService();
  final BasicEnhanceService _enhance = BasicEnhanceService();
  final ShadowService _shadow = ShadowService();
  final RelightService _relight = RelightService();
  final _InternalInpaintBridge _inpaintBridge = _InternalInpaintBridge();
  final MIGanService _migan = MIGanService();
  final BiRefNetService _birefnet = BiRefNetService();
  final ColorizeService _colorize = ColorizeService();
  final ExportService _export = ExportService();
  final DepthEngine _depth = DepthEngine();

  Future<EditResult> apply(
    String imagePath,
    EditOp op, {
    String? maskPath,
    String removeBgQuality = 'fast',
    String exportFormat = 'jpg',
    int exportQuality = 90,
    Map<String, dynamic> params = const {},
  }) async {
    if (imagePath.trim().isEmpty) {
      return const EditResult.failure('Invalid image path');
    }
    final imageFile = File(imagePath);
    if (!await imageFile.exists() || await imageFile.length() <= 0) {
      return const EditResult.failure('Image file was not found');
    }

    switch (op) {
      case EditOp.removeBg:
        // The three declared price tiers were dead: creditsPerBackgroundPro (2)
        // and Ultra (3) had no reference anywhere, so every quality level was
        // billed as `fast` (1). Price now tracks the work actually performed.
        final String quality = removeBgQuality.toLowerCase();
        final EditResult result;
        final int cost;
        switch (quality) {
          case 'fast':
            result = await _border.removeBg(imagePath);
            cost = AppConstants.creditsPerBackgroundFast;
          case 'balanced':
            result = await _birefnet.removeBg(imagePath);
            cost = AppConstants.creditsPerBackgroundPro;
          case 'best':
            result = await _birefnet.removeBg(imagePath);
            cost = AppConstants.creditsPerBackgroundUltra;
          default:
            return const EditResult.failure(
                'Unsupported background-removal quality');
        }
        if (!result.ok) return result;
        return EditResult(
          ok: true,
          outputPath: result.outputPath,
          creditsUsed: cost,
          duration: result.duration,
        );

      case EditOp.inpaint:
        if (maskPath == null || maskPath.trim().isEmpty) {
          return const EditResult.failure('A mask is required for inpainting');
        }
        final maskFile = File(maskPath);
        if (!await maskFile.exists() || await maskFile.length() <= 0) {
          return const EditResult.failure(
              'Mask file was not found for inpainting');
        }
        return _inpaintBridge.inpaint(imagePath, maskPath);

      case EditOp.conversational:
        if (maskPath == null || maskPath.trim().isEmpty) {
          return const EditResult.failure(
              'A mask is required for conversational editing');
        }
        final convMask = File(maskPath);
        if (!await convMask.exists() || await convMask.length() <= 0) {
          return const EditResult.failure(
              'Mask file was not found for conversational editing');
        }
        return _migan.inpaint(imagePath, maskPath);

      case EditOp.enhance:
        return _enhance.enhance(imagePath, factor: 2);

      case EditOp.shadow:
        return _shadow.addShadow(imagePath);

      case EditOp.relight:
        return _relight.relight(imagePath);

      case EditOp.colorize:
        return _colorize.colorize(imagePath);

      // Depth-driven background blur. Routed here rather than kept inside a
      // separate service because it reuses the same depth map the shadow and
      // relight passes need, and a second entry point would let the three
      // disagree about the scene's geometry.
      case EditOp.portraitBlur:
        final strength = (params['strength'] as num?)?.toInt() ?? 18;
        final focusShift = (params['focusShift'] as num?)?.toDouble() ?? 0.0;
        return _depth.portraitBlur(
          imagePath,
          strength: strength,
          focusShift: focusShift,
        );

      // Fix C1/C2: export كان يقع في default ويُرجع فشلاً صامتاً.
      case EditOp.export:
        return _export.exportImage(imagePath,
            format: exportFormat, quality: exportQuality);

      // batch و recipe تُنفَّذان على مستوى BatchService/RecipeRunnerService
      // وليس هنا؛ نُرجع رسالة واضحة بدل فشل صامت.
      case EditOp.batch:
        return const EditResult.failure(
            'Batch operations must go through BatchService, not AiService.apply.');

      case EditOp.recipe:
        return const EditResult.failure(
            'Recipe operations must go through RecipeRunnerService, not AiService.apply.');
    }
  }
}
