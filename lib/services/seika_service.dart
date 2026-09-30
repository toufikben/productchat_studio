import 'package:flutter/services.dart';
import '../models/edit_result.dart';
import 'model_manager.dart';

/// Local image operations backed by the Android/iOS Seika native bridge
/// (channel: com.productchat/seika, handler: SeikaChannel.kt).
///
/// The bridge is intentionally explicit about masks: an image must never be
/// passed as its own mask because that produces undefined inpainting output.
///
/// Native contract (see SeikaChannel.kt):
///   - inpaint(path, maskPath) -> {ok, outputPath, width, height}
///   - loadModel(modelType, modelPath) -> {ok, modelType}
/// The LaMa ONNX session is created only by `loadModel`; `inpaint` returns
/// INFERENCE_FAIL while it is null, so we must load the model first.
class SeikaService {
  static const _channel = MethodChannel('com.productchat/seika');
  final ModelManager _models;

  /// The model path currently loaded into the native LaMa session for this
  /// service instance, so we don't recreate the ONNX session on every call.
  String? _loadedLamaPath;

  SeikaService({ModelManager? models}) : _models = models ?? ModelManager();

  Future<EditResult> inpaint(String imagePath, String maskPath) async {
    if (imagePath.trim().isEmpty || maskPath.trim().isEmpty) {
      return const EditResult.failure(
          'An image path and a real mask path are required.');
    }
    try {
      final loadError = await _ensureLamaLoaded();
      if (loadError != null) return loadError;

      final out = await _channel.invokeMapMethod<String, dynamic>('inpaint', {
        'path': imagePath,
        'maskPath': maskPath,
      });
      if (out == null || out['ok'] != true) {
        final errorMsg = out?['error']?.toString() ?? 'LaMa inpainting failed.';
        // Check for model not loaded error
        if (errorMsg.contains('MODEL_NOT_LOADED')) {
          return EditResult.failure(
              'LaMa inpainting requires downloading the LaMa model first. Go to Settings > Models to download.');
        }
        return EditResult.failure(errorMsg);
      }
      final output = out['outputPath']?.toString();
      if (output == null || output.isEmpty) {
        return const EditResult.failure('Seika returned no output path.');
      }
      return EditResult(ok: true, outputPath: output, creditsUsed: 3);
    } on MissingPluginException {
      return const EditResult.failure(
          'Seika native bridge is not implemented on this platform.');
    } on PlatformException catch (e) {
      // Provide helpful message for model loading errors
      if (e.code == 'MODEL_NOT_LOADED') {
        return EditResult.failure(
            'LaMa model is not loaded. Please go to Settings > Models to download it first.');
      }
      return EditResult.failure('Seika inpaint failed: ${e.message ?? e.code}');
    }
  }

  /// Downloads/verifies the LaMa model and loads it into the native session
  /// once per instance. Returns null on success or a failure result otherwise.
  Future<EditResult?> _ensureLamaLoaded() async {
    final modelPath = await _models.readyPath(ModelManager.lama);
    if (modelPath == null) {
      return const EditResult.failure(
          'LaMa model is not downloaded or failed SHA-256 verification.');
    }
    if (_loadedLamaPath == modelPath) return null;
    try {
      final out = await _channel.invokeMapMethod<String, dynamic>(
        'loadModel',
        {'modelType': 'lama', 'modelPath': modelPath},
      );
      if (out == null || out['ok'] != true) {
        return EditResult.failure(
            out?['error']?.toString() ?? 'Failed to load the LaMa model.');
      }
      _loadedLamaPath = modelPath;
      return null;
    } on MissingPluginException {
      return const EditResult.failure(
          'Seika native bridge is not implemented on this platform.');
    } on PlatformException catch (e) {
      return EditResult.failure(
          'Failed to load LaMa model: ${e.message ?? e.code}');
    }
  }
}
