import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import '../../models/edit_request.dart';

/// MIGanService — On-device MI-GAN background removal (balanced quality).
class MIGanService {
  static const _channel = MethodChannel('com.productchat/migan');

  Future<bool> isModelReady() async {
    try {
      await ensureLoaded();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<String?> _modelPath() async {
    try {
      final dir = await getApplicationSupportDirectory();
      final file = File('${dir.path}/models/migan.onnx');
      if (!await file.exists() || await file.length() <= 0) return null;
      return file.path;
    } catch (_) {
      return null;
    }
  }

  Future<void> ensureLoaded() async {
    final path = await _modelPath();
    if (path == null) {
      throw StateError('MI-GAN model not downloaded');
    }
    final response = await _channel.invokeMapMethod<String, dynamic>('loadModel', {
      'modelType': 'migan',
      'modelPath': path,
    });
    if (response == null || response['ok'] != true) {
      throw StateError(response?['error']?.toString() ?? 'Unable to load MI-GAN model');
    }
  }

  Future<EditResult> removeBg(String inputPath) async {
    final sw = Stopwatch()..start();
    try {
      if (!await File(inputPath).exists()) {
        return const EditResult.failure('Input image does not exist');
      }
      await ensureLoaded();
      final out = await _channel.invokeMapMethod<String, dynamic>('removeBg', {
        'path': inputPath,
      });
      if (out == null || out['ok'] != true) {
        return EditResult(
          ok: false,
          error: out?['error']?.toString() ?? 'MI-GAN failed',
        );
      }
      final outputPath = out['outputPath']?.toString();
      if (outputPath == null || outputPath.isEmpty || !await File(outputPath).exists()) {
        return EditResult(ok: false, error: 'MI-GAN output file was not created', duration: sw.elapsed);
      }
      return EditResult(
        ok: true,
        outputPath: outputPath,
        creditsUsed: 2,
        duration: sw.elapsed,
      );
    } on PlatformException catch (e) {
      return EditResult(ok: false, error: '${e.code}: ${e.message}');
    } catch (e) {
      return EditResult(ok: false, error: '$e');
    }
  }
}
