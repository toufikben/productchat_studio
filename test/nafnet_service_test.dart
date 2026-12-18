import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:productchat_studio/services/ai/nafnet_service.dart';
import 'package:productchat_studio/services/model_manager.dart';

/// A missing NAFNet pack must leave restoreTile as `MODEL_NOT_READY`.
///
/// The tile runner used to catch the StateError from `ensureLoaded()` and
/// prefix it with `NAFNET_INFERENCE_FAILED`, so OperationGate saw an ordinary
/// inference failure and never installed `nafnet_fp16.onnx` (deblur waited its
/// whole timeout on the home screen, Dec 2026).
class _NoModels extends ModelManager {
  @override
  Future<String?> readyPath(Object modelKey) async => null;
}

void main() {
  test('a missing NAFNet model stays MODEL_NOT_READY through restoreTile',
      () async {
    final dir = await Directory.systemTemp.createTemp('nafnet_test_');
    addTearDown(() async {
      if (await dir.exists()) await dir.delete(recursive: true);
    });
    final tile = File('${dir.path}/tile.png')..writeAsBytesSync(const [1, 2]);
    final service = NafnetOnnxService(models: _NoModels());

    final result = await service.restoreTile(tile.path);

    expect(result.ok, isFalse);
    expect(result.error, startsWith('MODEL_NOT_READY'));
    expect(result.error, contains(ModelPack.detail.title));
  });
}
