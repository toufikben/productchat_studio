import 'dart:io';

import 'package:flutter/services.dart';

import '../../models/edit_request.dart';
import '../model_manager.dart';

/// MODNet portrait matting bridge.
///
/// This bridge was registered in `MainActivity` with no Dart caller at all, and
/// `DeviceTierService.recommendedBackgroundModel()` returned the id `'modnet'`
/// for low-tier devices — so a low-end phone selected a model that nothing could
/// load and ended up with no cut-out capability whatsoever.
///
/// MODNet is the low-tier and live-preview path: a 26MB graph instead of
/// BiRefNet's 114MB, at a quality level that is fine for a) a device that cannot
/// hold the larger session and b) the sub-100ms updates needed while a brush or
/// slider is being dragged.
class ModNetService {
  static const MethodChannel _channel = MethodChannel('com.productchat/modnet');

  final ModelManager _models;

  ModNetService({ModelManager? models}) : _models = models ?? ModelManager();

  Future<bool> isModelReady() async {
    final path = await _models.readyPath(ModelManager.modnet);
    return path != null;
  }

  /// Removes the background with MODNet and returns the RGBA result path.
  Future<EditResult> removeBg(String inputPath) async {
    final sw = Stopwatch()..start();

    if (inputPath.trim().isEmpty) {
      return const EditResult.failure('Invalid image path');
    }
    final input = File(inputPath);
    if (!await input.exists() || await input.length() <= 0) {
      return const EditResult.failure('Input image does not exist');
    }

    final modelPath = await _models.readyPath(ModelManager.modnet);
    if (modelPath == null) {
      return EditResult.failure(
        'MODEL_NOT_READY: download ${ModelPack.cutAndClean.title} '
        'in Settings → Model packs',
      );
    }

    try {
      final loaded = await _channel.invokeMethod<bool>('isLoaded') ?? false;
      if (!loaded) {
        final out = await _channel.invokeMapMethod<String, dynamic>(
          'loadModel',
          {'modelPath': modelPath},
        );
        if (out == null || out['ok'] != true) {
          return EditResult(
            ok: false,
            error: out?['error']?.toString() ?? 'MODEL_LOAD_FAILED',
            duration: sw.elapsed,
          );
        }
      }

      final result = await _channel.invokeMapMethod<String, dynamic>(
        'extractAlpha',
        {'path': inputPath},
      );
      if (result == null || result['ok'] != true) {
        return EditResult(
          ok: false,
          error: result?['error']?.toString() ?? 'INFERENCE_FAILED',
          duration: sw.elapsed,
        );
      }

      final outputPath = result['outputPath']?.toString();
      if (outputPath == null ||
          outputPath.isEmpty ||
          !await File(outputPath).exists() ||
          await File(outputPath).length() <= 0) {
        return EditResult(
          ok: false,
          error: 'OUTPUT_INVALID',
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
        error: '${e.code}: ${e.message ?? 'MODNet error'}',
        duration: sw.elapsed,
      );
    } catch (e) {
      return EditResult(
        ok: false,
        error: 'INFERENCE_FAILED: $e',
        duration: sw.elapsed,
      );
    }
  }

  Future<void> unload() async {
    try {
      await _channel.invokeMethod('unloadModel');
    } catch (_) {
      // Unload is best-effort.
    }
  }
}
