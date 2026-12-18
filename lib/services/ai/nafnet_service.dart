import 'dart:io';

import 'package:flutter/services.dart';

import '../../models/edit_request.dart';
import '../model_manager.dart';

/// NAFNet ONNX bridge (one 256px tile per call). See NafnetChannel for why
/// deblur runs on ONNX Runtime instead of the LiteRT tflite graph: same
/// weights, but Android LiteRT explodes on dark HDR tiles where ORT CPU
/// stays sane (measured Dec 2026).
class NafnetOnnxService {
  static const MethodChannel _channel = MethodChannel('com.productchat/nafnet');

  final ModelManager _models;

  NafnetOnnxService({ModelManager? models})
      : _models = models ?? ModelManager();

  Future<bool> isModelReady() async {
    final path = await _models.readyPath(ModelManager.nafNet);
    return path != null;
  }

  Future<String?> _modelPath() => _models.readyPath(ModelManager.nafNet);

  Future<void> ensureLoaded() async {
    if (await isLoaded()) return;
    final path = await _modelPath();
    if (path == null) {
      throw StateError(
        'MODEL_NOT_READY: download ${ModelPack.detail.title} '
        'in Settings → Model packs',
      );
    }
    final out = await _channel.invokeMapMethod<String, dynamic>(
      'loadModel',
      {'modelPath': path},
    );
    if (out == null || out['ok'] != true) {
      throw StateError(
        out?['error']?.toString() ?? 'Unable to load NAFNet model',
      );
    }
  }

  Future<bool> isLoaded() async {
    try {
      return await _channel.invokeMethod<bool>('isLoaded') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Restores one tile image file; the result lands beside it (`_nafnet`).
  Future<EditResult> restoreTile(String tilePath) async {
    final sw = Stopwatch()..start();
    try {
      if (!await File(tilePath).exists()) {
        return const EditResult.failure('Input image does not exist');
      }
      await ensureLoaded();
      final out = await _channel.invokeMapMethod<String, dynamic>(
        'restoreTile',
        {'path': tilePath},
      );
      if (out == null || out['ok'] != true) {
        return EditResult(
          ok: false,
          error: out?['error']?.toString() ?? 'NAFNET_INFERENCE_FAILED',
          duration: sw.elapsed,
        );
      }
      final outputPath = out['outputPath']?.toString();
      if (outputPath == null ||
          outputPath.isEmpty ||
          !await File(outputPath).exists()) {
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
    } on StateError catch (e) {
      // ensureLoaded() reports a missing pack as a StateError whose message is
      // itself `MODEL_NOT_READY: ...`. Wrapping it in NAFNET_INFERENCE_FAILED
      // hid the token from OperationGate, so deblur never triggered the
      // just-in-time install of nafnet_fp16.onnx and sat on home until timeout.
      final message = e.message;
      return EditResult(
        ok: false,
        error: message.startsWith('MODEL_NOT_READY')
            ? message
            : 'NAFNET_LOAD_FAILED: $message',
        duration: sw.elapsed,
      );
    } on PlatformException catch (e) {
      return EditResult(
        ok: false,
        error: '${e.code}: ${e.message ?? 'NAFNet error'}',
        duration: sw.elapsed,
      );
    } catch (e) {
      return EditResult(
        ok: false,
        error: 'NAFNET_INFERENCE_FAILED: $e',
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
