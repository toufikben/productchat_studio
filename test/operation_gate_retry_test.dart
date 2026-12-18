import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:productchat_studio/models/edit_request.dart';
import 'package:productchat_studio/services/ai_service.dart';
import 'package:productchat_studio/services/billing_service.dart';
import 'package:productchat_studio/services/free_watermark_service.dart';
import 'package:productchat_studio/services/model_manager.dart';
import 'package:productchat_studio/services/operation_gate.dart';
import 'package:productchat_studio/services/storage_service.dart';

/// The just-in-time install must fetch every missing artifact an operation
/// needs, cheapest-first, and stop the moment the operation runs.
///
/// A fixed two-attempt cap left `read_label` stranded: it needs three files
/// (dictionary 74KB, detector 10.1MB, recogniser 17.2MB), so after two retries
/// the recogniser was still missing and the user got the original "download
/// Text & Detection" even though the gate had just installed two of its files.
class _MemoryModels extends ModelManager {
  _MemoryModels(this.ready);

  final Set<String> ready;
  final List<String> downloads = [];

  @override
  Future<bool> isReady(ModelSpec model) async => ready.contains(model.fileName);

  @override
  Future<File> download(
    String name, {
    void Function(double)? onProgress,
    CancelToken? cancelToken,
  }) async {
    downloads.add(name);
    ready.add(name);
    return File(name);
  }
}

class _ScriptedAi implements AiService {
  _ScriptedAi(this.handler);

  final Future<EditResult> Function(String imagePath, EditOp op) handler;

  @override
  Future<EditResult> apply(
    String imagePath,
    EditOp op, {
    String? maskPath,
    String removeBgQuality = 'fast',
    String exportFormat = 'jpg',
    int exportQuality = 90,
    Map<String, dynamic> params = const {},
  }) =>
      handler(imagePath, op);
}

OperationGate _gate(_MemoryModels models, _ScriptedAi ai) => OperationGate(
      billing: BillingService(storage: StorageService()),
      watermark: const FreeWatermarkService(),
      ai: ai,
      models: models,
    );

void main() {
  test('read_label installs all three of its artifacts, not just two',
      () async {
    final models = _MemoryModels(<String>{});
    var applies = 0;
    final ai = _ScriptedAi((path, op) async {
      applies++;
      return EditResult.failure(
        'MODEL_NOT_READY: download ${ModelPack.text.title} '
        'in Settings → Model packs',
      );
    });

    final result =
        await _gate(models, ai).run('photo.png', EditOp.readLabel);

    expect(result.ok, isFalse);
    expect(
      models.downloads,
      ['ppocrv5_dict.txt', 'ppocr_det_fp16.tflite', 'ppocr_rec_fp16.tflite'],
      reason: 'every missing artifact, smallest first',
    );
    expect(applies, 4,
        reason: 'initial run plus one retry after each installed artifact');
  });

  test('the install stops after the first artifact when the op can run',
      () async {
    final models = _MemoryModels(<String>{});
    var applies = 0;
    final ai = _ScriptedAi((path, op) async {
      applies++;
      if (models.ready.isEmpty) {
        return EditResult.failure(
          'MODEL_NOT_READY: download ${ModelPack.cutAndClean.title} '
          'in Settings → Model packs',
        );
      }
      // The op runs now and fails for its own reason.
      return EditResult.failure('NO_FACE_FOUND');
    });

    final result =
        await _gate(models, ai).run('photo.png', EditOp.removeBg);

    expect(models.downloads, ['u2netp.onnx'],
        reason: '4.4MB fast tier is all Remove BG needs on a 4GB phone');
    expect(applies, 2);
    // The service's real failure is surfaced, not the stale "download pack".
    expect(result.error, 'NO_FACE_FOUND');
  });

  test('the last real failure survives a feature whose files are all installed',
      () async {
    // Every artifact is fetched and the operation still says MODEL_NOT_READY.
    // Returning null here replayed the original "download this pack" over files
    // that are now on disk, which is the one instruction guaranteed to be
    // wrong. The app's own message (usually "restart to pick up the packs")
    // has to reach the user.
    final models = _MemoryModels(<String>{});
    final ai = _ScriptedAi((path, op) async => EditResult.failure(
          'MODEL_NOT_READY: restart the app to load the new packs',
        ));

    final result =
        await _gate(models, ai).run('photo.png', EditOp.readLabel);

    expect(models.downloads, isNotEmpty);
    expect(result.ok, isFalse);
    expect(result.error, 'MODEL_NOT_READY: restart the app to load the new packs');
  });

  test('a pack-path failure is surfaced once the pack is installed', () async {
    // The pack fallback used to return null on any non-ok retry, discarding
    // the service's own error and re-showing "download this pack" over a pack
    // that had just been installed.
    final models = _MemoryModels(<String>{});
    final ai = _ScriptedAi((path, op) async =>
        EditResult.failure('MODEL_NOT_READY: download Geometric packs'));

    final result =
        await _gate(models, ai).run('photo.png', EditOp.export);

    expect(result.ok, isFalse);
    expect(result.error, startsWith('MODEL_NOT_READY'),
        reason: 'a real retry error must not be replaced by the stale one');
  });
}
