import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:productchat_studio/services/model_manager.dart';
import 'package:productchat_studio/services/seika_service.dart';

class _FakeModelManager extends ModelManager {
  @override
  Future<String?> readyPath(Object modelKey) async =>
      '/tmp/models/lama_fp16.onnx';
}

class _MissingModelManager extends ModelManager {
  @override
  Future<String?> readyPath(Object modelKey) async => null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.productchat/seika');
  final calls = <MethodCall>[];
  Future<Object?> Function(MethodCall)? handler;

  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return handler?.call(call);
    });
  });

  tearDown(() {
    handler = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  SeikaService newService() => SeikaService(models: _FakeModelManager());

  test('inpaint loads the LaMa model first, then calls inpaint with '
      'native arg keys path/maskPath', () async {
    handler = (call) async {
      if (call.method == 'loadModel') {
        return {'ok': true, 'modelType': (call.arguments as Map)['modelType']};
      }
      return {
        'ok': true,
        'outputPath': '/tmp/out_inpaint_1.png',
        'width': 512,
        'height': 512,
      };
    };

    final result = await newService().inpaint('/tmp/photo.png', '/tmp/mask.png');

    expect(result.ok, isTrue);
    expect(result.outputPath, '/tmp/out_inpaint_1.png');
    expect(result.creditsUsed, 3);
    expect(calls.map((c) => c.method), ['loadModel', 'inpaint']);
    final loadArgs = calls.first.arguments as Map;
    expect(loadArgs['modelType'], 'lama');
    expect(loadArgs['modelPath'], '/tmp/models/lama_fp16.onnx');
    final inpaintArgs = calls.last.arguments as Map;
    expect(inpaintArgs['path'], '/tmp/photo.png');
    expect(inpaintArgs['maskPath'], '/tmp/mask.png');
    expect(inpaintArgs.containsKey('imagePath'), isFalse);
  });

  test('the LaMa model is loaded once per service instance', () async {
    handler = (call) async {
      if (call.method == 'loadModel') return {'ok': true};
      return {'ok': true, 'outputPath': '/tmp/out.png'};
    };

    final service = newService();
    await service.inpaint('/tmp/a.png', '/tmp/m.png');
    await service.inpaint('/tmp/b.png', '/tmp/m.png');

    expect(calls.where((c) => c.method == 'loadModel').length, 1);
    expect(calls.where((c) => c.method == 'inpaint').length, 2);
  });

  test('missing or empty mask fails without touching the native channel',
      () async {
    final missing = await newService().inpaint('/tmp/photo.png', '');
    expect(missing.ok, isFalse);
    expect(missing.error, contains('mask'));

    final blank = await newService().inpaint('  ', '/tmp/mask.png');
    expect(blank.ok, isFalse);
    expect(calls, isEmpty);
  });

  test('inpaint surfaces native ok:false errors', () async {
    handler = (call) async {
      if (call.method == 'loadModel') return {'ok': true};
      return {'ok': false, 'error': 'LaMa inference failed'};
    };

    final result = await newService().inpaint('/tmp/photo.png', '/tmp/mask.png');
    expect(result.ok, isFalse);
    expect(result.error, contains('LaMa inference failed'));
  });

  test('inpaint surfaces PlatformException from the native channel', () async {
    handler = (call) async {
      if (call.method == 'loadModel') return {'ok': true};
      throw PlatformException(code: 'MASK_NOT_FOUND', message: 'mask missing');
    };

    final result = await newService().inpaint('/tmp/photo.png', '/tmp/mask.png');
    expect(result.ok, isFalse);
    expect(result.error, contains('mask missing'));
  });

  test('unverified model blocks inpaint before any channel call', () async {
    final service = SeikaService(models: _MissingModelManager());
    final result = await service.inpaint('/tmp/photo.png', '/tmp/mask.png');
    expect(result.ok, isFalse);
    expect(result.error, contains('LaMa model'));
    expect(calls, isEmpty);
  });
}
