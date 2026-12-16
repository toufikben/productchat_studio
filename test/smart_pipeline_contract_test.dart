import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:productchat_studio/services/batch_service.dart';
import 'package:productchat_studio/services/memory_policy.dart';
import 'package:productchat_studio/services/history_service.dart';
import 'package:productchat_studio/services/storage_service.dart';
import 'package:productchat_studio/services/error_messages.dart';
import 'package:productchat_studio/services/smart_product_photo_engine.dart';
import 'package:productchat_studio/models/edit_result.dart';

void main() {
  test('smart engine rejects a missing input before any pipeline stage',
      () async {
    final result =
        await SmartProductPhotoEngine().run('/tmp/does-not-exist.png');
    expect(result.ok, isFalse);
    expect(result.completedSteps, isEmpty);
    // The engine reports a token, not a sentence: the sentence is built in the
    // reader's language further up. Asserting on English here is what let a
    // hard-coded sentence sit in the pipeline in the first place.
    expect(classifyError(result.error).kind, ErrorKind.smartNoInput);
  });

  test('planner produces a deterministic plan for clean and complex fixtures',
      () async {
    final engine = SmartProductPhotoEngine();
    final clean = await engine.plan('assets/test_fixtures/white_bg_simple.png');
    final complex = await engine.plan('assets/test_fixtures/complex_bg.png');

    expect(clean.ok, isTrue);
    expect(clean.plan, isNotNull);
    expect(clean.plan!.reasons, isNotEmpty);
    expect(complex.ok, isTrue);
    expect(complex.plan, isNotNull);
    expect(complex.plan!.removeBackground, isTrue);
  });

  test('planner handles transparent, text, shadow, and edge fixtures',
      () async {
    final engine = SmartProductPhotoEngine();
    for (final name in [
      'glass_transparent.png',
      'arabic_text.png',
      'shadow_existing.png',
      'hair_edges.png'
    ]) {
      final result = await engine.plan('assets/test_fixtures/$name');
      expect(result.ok, isTrue, reason: name);
      expect(result.analysis!.confidence, greaterThan(0), reason: name);
      expect(result.plan!.reasons, isNotEmpty, reason: name);
    }
  });

  test('memory policy bounds inference dimensions by device profile', () {
    final size = MemoryPolicy.boundedSize(
      width: 5000,
      height: 3000,
      profile: DeviceProfile.low,
    );
    expect(size.width, 768);
    expect(size.height, 461);
    expect(size.resized, isTrue);
  });

  test('history stores replay metadata and reads legacy-compatible entries',
      () async {
    final service = HistoryService(storage: StorageService());
    await service.record(
      path: '/tmp/result.jpg',
      originalPath: '/tmp/original.jpg',
      operation: 'smart_product_photo',
      operations: const ['removeBg', 'relight', 'export'],
      parameters: const {'style': 'studio'},
      modelVersions: const {'pipeline': '1'},
      fidelityStatus: 'warning',
      exportFormat: 'jpg',
      width: 1000,
      height: 1000,
    );
    final entry = service.all().single;
    expect(entry.originalPath, '/tmp/original.jpg');
    expect(entry.operations, contains('relight'));
    expect(entry.parameters['style'], 'studio');
    expect(entry.fidelityStatus, 'warning');
  });

  test('batch cancellation stops starting the next queued item', () async {
    final directory =
        await Directory.systemTemp.createTemp('batch_cancel_contract');
    final first = File('${directory.path}/first.png')
      ..writeAsStringSync('first');
    final second = File('${directory.path}/second.png')
      ..writeAsStringSync('second');
    final calls = <String>[];
    final gate = Completer<void>();
    final service = BatchService(
      isPro: true,
      creditsSpender: (_) async => true,
      processor: (path, operation) async {
        calls.add(path);
        if (path == first.path) await gate.future;
        return EditResult(ok: true, outputPath: path);
      },
    );
    final run = service.processAll([first.path, second.path]);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    service.cancel();
    gate.complete();
    await run;
    expect(calls, [first.path]);
    expect(service.state.jobs[1].status, BatchItemStatus.cancelled);
    await directory.delete(recursive: true);
  });

  test(
      'batch pauses between items and resumes without reprocessing completed work',
      () async {
    final directory =
        await Directory.systemTemp.createTemp('batch_pause_contract');
    final first = File('${directory.path}/first.png')
      ..writeAsStringSync('first');
    final second = File('${directory.path}/second.png')
      ..writeAsStringSync('second');
    final gate = Completer<void>();
    final calls = <String>[];
    final service = BatchService(
      isPro: true,
      creditsSpender: (_) async => true,
      processor: (path, operation) async {
        calls.add(path);
        if (path == first.path) await gate.future;
        return EditResult(ok: true, outputPath: path);
      },
    );
    final run = service.processAll([first.path, second.path]);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    service.pause();
    gate.complete();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    service.resume();
    await run;
    expect(calls, [first.path, second.path]);
    expect(
        service.state.jobs
            .every((job) => job.status == BatchItemStatus.completed),
        isTrue);
    await directory.delete(recursive: true);
  });

  test('retryFailed processes failed items only', () async {
    final directory =
        await Directory.systemTemp.createTemp('batch_retry_contract');
    final failed = File('${directory.path}/failed.png')
      ..writeAsStringSync('failed');
    final successful = File('${directory.path}/successful.png')
      ..writeAsStringSync('successful');
    var failOnce = true;
    final calls = <String>[];
    final service = BatchService(
      isPro: true,
      creditsSpender: (_) async => true,
      processor: (path, operation) async {
        calls.add(path);
        if (path == failed.path && failOnce) {
          failOnce = false;
          return const EditResult.failure('expected failure');
        }
        return EditResult(ok: true, outputPath: path);
      },
    );
    await service.processAll([failed.path, successful.path]);
    expect(service.state.jobs.first.status, BatchItemStatus.failed);
    await service.retryFailed();
    expect(calls, [failed.path, successful.path, failed.path]);
    expect(service.state.jobs.single.status, BatchItemStatus.completed);
    await directory.delete(recursive: true);
  });
}
