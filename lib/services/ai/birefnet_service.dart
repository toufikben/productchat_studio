import 'dart:io';

import 'package:flutter/services.dart';

import '../../models/edit_request.dart';
import '../model_manager.dart';

class BiRefNetService {
  static const MethodChannel _channel =
      MethodChannel('com.productchat/birefnet');

  final ModelManager _models;

  BiRefNetService({ModelManager? models}) : _models = models ?? ModelManager();

  /// Whether the BiRefNet pack is installed. Used by `removeBg`'s balanced
  /// tier to tell "the pack is missing" (tell the user which pack to download)
  /// apart from "this photo failed" - a distinction the fast tier already makes.
  Future<bool> isModelReady() async {
    final path = await _models.readyPath(ModelManager.birefnet);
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

    final modelPath = await _models.readyPath(ModelManager.birefnet);
    if (modelPath == null) {
      return EditResult.failure(
        'MODEL_NOT_READY: download ${ModelPack.cutAndClean.title} '
        'in Settings → Model packs',
      );
    }

    try {
      final isLoaded = await _channel.invokeMethod<bool>('isLoaded') ?? false;
      if (!isLoaded) {
        final loaded = await _channel.invokeMapMethod<String, dynamic>(
          'loadModel',
          {'modelPath': modelPath},
        );
        if (loaded == null || loaded['ok'] != true) {
          return EditResult(
            ok: false,
            error: loaded?['error']?.toString() ?? 'MODEL_LOAD_FAILED',
            duration: sw.elapsed,
          );
        }
      }

      final output = await _channel.invokeMapMethod<String, dynamic>(
        'removeBg',
        {'path': inputPath},
      );
      if (output == null || output['ok'] != true) {
        return EditResult(
          ok: false,
          error: output?['error']?.toString() ?? 'INFERENCE_FAILED',
          duration: sw.elapsed,
        );
      }

      final outputPath = output['outputPath']?.toString();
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
        error: '${e.code}: ${e.message ?? 'BiRefNet error'}',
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
}
