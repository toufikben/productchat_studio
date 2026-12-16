import 'dart:io';

import 'package:flutter/services.dart';

import '../../models/edit_request.dart';
import '../model_manager.dart';

/// MI-GAN ONNX Pipeline.
///
/// MI-GAN is an image-inpainting/object-removal model.
/// It requires:
///   - original image
///   - binary mask
///
/// It is NOT a foreground/background matting model.
///
/// The model is resolved through [ModelManager] so it gets the same SHA-256
/// verification, `.part` handling and readiness check as every other model.
/// Reading `models/migan.onnx` off disk directly let a truncated or corrupted
/// file reach the native session with no verification at all.
class MIGanService {
  static const MethodChannel _channel = MethodChannel('com.productchat/migan');

  final ModelManager _models;

  MIGanService({ModelManager? models}) : _models = models ?? ModelManager();

  Future<String?> _modelPath() => _models.readyPath(ModelManager.migan);

  Future<bool> isModelReady() async {
    final path = await _modelPath();

    if (path == null) {
      return false;
    }

    try {
      final response = await _channel.invokeMapMethod<String, dynamic>(
        'loadModel',
        {
          'modelPath': path,
        },
      );

      return response?['ok'] == true;
    } catch (_) {
      return false;
    }
  }

  Future<void> ensureLoaded() async {
    final path = await _modelPath();

    if (path == null) {
      throw StateError(
        'MI-GAN ONNX Pipeline model was not found',
      );
    }

    final response = await _channel.invokeMapMethod<String, dynamic>(
      'loadModel',
      {
        'modelPath': path,
      },
    );

    if (response == null || response['ok'] != true) {
      throw StateError(
        response?['error']?.toString() ?? 'Unable to load MI-GAN model',
      );
    }
  }

  Future<bool> isLoaded() async {
    try {
      return await _channel.invokeMethod<bool>(
            'isLoaded',
          ) ??
          false;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>?> inspectContract() async {
    try {
      return await _channel.invokeMapMethod<String, dynamic>(
        'inspectContract',
      );
    } catch (_) {
      return null;
    }
  }

  Future<EditResult> inpaint(
    String imagePath,
    String maskPath,
  ) async {
    final sw = Stopwatch()..start();

    try {
      final image = File(imagePath);

      final mask = File(maskPath);

      if (!await image.exists()) {
        return const EditResult.failure(
          'Input image does not exist',
        );
      }

      if (!await mask.exists()) {
        return const EditResult.failure(
          'Mask does not exist',
        );
      }

      // The verified-model check must gate EVERY native call, including
      // isLoaded: an unverified artifact must never reach the channel
      // (contract test). Resolve + verify the path first, then the
      // loaded check (tiled erasure calls inpaint per tile; reloading
      // the session each time would dominate the run).
      if (await _modelPath() == null) {
        return EditResult(
          ok: false,
          error: 'MODEL_NOT_READY: MI-GAN model not verified',
          duration: sw.elapsed,
        );
      }
      if (!await isLoaded()) {
        await ensureLoaded();
      }

      final out = await _channel.invokeMapMethod<String, dynamic>(
        'inpaint',
        {
          'imagePath': imagePath,
          'maskPath': maskPath,
        },
      );

      if (out == null || out['ok'] != true) {
        return EditResult(
          ok: false,
          error: out?['error']?.toString() ?? 'MI-GAN inpainting failed',
          duration: sw.elapsed,
        );
      }

      final outputPath = out['outputPath']?.toString();

      if (outputPath == null ||
          outputPath.isEmpty ||
          !await File(outputPath).exists()) {
        return EditResult(
          ok: false,
          error: 'MI-GAN output file was not created',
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

  Future<void> unload() async {
    try {
      await _channel.invokeMethod(
        'unloadModel',
      );
    } catch (_) {
      // Unload is best-effort.
    }
  }
}
