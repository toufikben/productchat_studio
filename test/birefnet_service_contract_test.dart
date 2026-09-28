import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:productchat_studio/services/model_manager.dart';
import 'package:productchat_studio/services/ai/birefnet_service.dart';

class _FakeModelManager extends ModelManager {
  @override
  Future<String?> readyPath(Object modelKey) async =>
      '/tmp/models/birefnet_lite_fp16.onnx';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.productchat/birefnet');
  final calls = <MethodCall>[];
  bool nativeIsLoaded = false;
  late Directory tempDir;

  setUp(() async {
    calls.clear();
    nativeIsLoaded = false;
    tempDir = await Directory.systemTemp.createTemp('birefnet_test');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      switch (call.method) {
        case 'isLoaded':
          return nativeIsLoaded;
        case 'loadModel':
          nativeIsLoaded = true;
          return {'ok': true};
        case 'removeBg':
          final out = File('${tempDir.path}/input_nobg_123.png');
          await out.writeAsBytes([1, 2, 3]);
          return {
            'ok': true,
            'outputPath': out.path,
            'width': 10,
            'height': 10,
          };
      }
      return null;
    });
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    await tempDir.delete(recursive: true);
  });

  test('loads the model once, then reuses the native session', () async {
    final input = File('${tempDir.path}/input.png');
    await input.writeAsBytes([9, 9, 9]);
    final service = BiRefNetService(models: _FakeModelManager());

    final first = await service.removeBg(input.path);
    expect(first.ok, isTrue);
    expect(first.creditsUsed, 2);
    expect(calls.map((c) => c.method), ['isLoaded', 'loadModel', 'removeBg']);

    calls.clear();
    final second = await service.removeBg(input.path);
    expect(second.ok, isTrue);
    expect(calls.map((c) => c.method), ['isLoaded', 'removeBg']);
  });

  test('removeBg sends the native path argument key', () async {
    final input = File('${tempDir.path}/input.png');
    await input.writeAsBytes([9, 9, 9]);

    await BiRefNetService(models: _FakeModelManager()).removeBg(input.path);

    final removeBgCall =
        calls.firstWhere((c) => c.method == 'removeBg');
    expect((removeBgCall.arguments as Map)['path'], input.path);
  });

  test('missing input file fails before any channel call', () async {
    final result = await BiRefNetService(models: _FakeModelManager())
        .removeBg('${tempDir.path}/absent.png');
    expect(result.ok, isFalse);
    expect(calls, isEmpty);
  });
}
