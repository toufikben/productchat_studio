import 'dart:io';

import 'package:flutter/services.dart';

import '../../models/edit_request.dart';
import '../model_manager.dart';

/// U2Netp salient-object cut-out bridge. The fast tier's primary model:
/// MODNet (portrait matting) measured degenerate on real product photos,
/// while this segments them cleanly at 4.6MB / 320x320.
class U2NetService {
  static const MethodChannel _channel = MethodChannel('com.productchat/u2net');

  final ModelManager _models;

  U2NetService({ModelManager? models}) : _models = models ?? ModelManager();

  Future<bool> isModelReady() async {
    final path = await _models.readyPath(ModelManager.u2net);
    return path != null;
  }

  Future<EditResult> removeBg(String inputPath) async {
    final sw = Stopwatch()..start();

    if (inputPath.trim().isEmpty) {
      return const EditResult.failure('Invalid image path');
    }
    final input = File(inputPath);
    if (!await input.exists() || await input.length() <= 0) {
      return const EditResult.failure('Input image does not exist');
    }

    final modelPath = await _models.readyPath(ModelManager.u2net);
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
        error: '${e.code}: ${e.message ?? 'U2Netp error'}',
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
      // Best-effort.
    }
  }
}
