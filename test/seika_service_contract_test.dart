import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:productchat_studio/services/ai/migan_service.dart';
import 'package:productchat_studio/services/model_manager.dart';
import 'package:productchat_studio/services/seika_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const seika = MethodChannel('com.productchat/seika');
  const migan = MethodChannel('com.productchat/migan');
  final calls = <MethodCall>[];
  final channelCalls = <MethodChannel, List<MethodCall>>{
    seika: [],
    migan: [],
  };
  Future<Object?> Function(MethodCall)? handler;

  late Directory root;
  late File image;
  late File mask;

  void mock(MethodChannel channel) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      channelCalls.putIfAbsent(channel, () => []).add(call);
      return handler?.call(call);
    });
  }

  setUp(() async {
    calls.clear();
    channelCalls.clear();
    handler = null;
    mock(seika);
    mock(migan);

    root = await Directory.systemTemp.createTemp('productchat-inpaint-test');
    image = File('${root.path}/photo.png')..writeAsBytesSync(List.filled(64, 7));
    mask = File('${root.path}/mask.png')..writeAsBytesSync(List.filled(64, 9));
  });

  tearDown(() async {
    handler = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(seika, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(migan, null);
    if (await root.exists()) await root.delete(recursive: true);
  });

  ModelManager emptyModels() =>
      ModelManager(directoryProvider: () async => root);

  group('SeikaService', () {
    test('inpainting goes to MI-GAN, never to the retired LaMa bridge',
        () async {
      // LaMa was deleted from the native bridge as well as from Dart. If this
      // service ever started issuing a `loadModel("lama")` again, the native side
      // answers UNKNOWN_MODEL and every mask would fail at runtime.
      handler = (call) async {
        if (call.method == 'loadModel') return {'ok': true};
        return {
          'ok': true,
          'outputPath': '${root.path}/out.png',
          'width': 1024,
          'height': 1024,
        };
      };

      final service = SeikaService(migan: MIGanService(models: emptyModels()));
      final result = await service.inpaint(image.path, mask.path);

      // No verified MI-GAN artifact exists on this host, so inference cannot
      // run — that is the correct outcome. What matters is that nothing reached
      // the `seika` channel, which no longer implements `inpaint`.
      expect(result.ok, isFalse);
      expect(channelCalls[seika] ?? const <MethodCall>[], isEmpty);
      expect(calls.where((c) => c.method == 'inpaint'), isEmpty);
    });

    test('empty paths are rejected before any channel call', () async {
      final service = SeikaService(migan: MIGanService(models: emptyModels()));

      final missing = await service.inpaint(image.path, '');
      expect(missing.ok, isFalse);
      expect(missing.error, contains('mask'));

      final blank = await service.inpaint('  ', mask.path);
      expect(blank.ok, isFalse);

      expect(calls, isEmpty);
    });
  });

  group('MIGanService', () {
    test('an unverified model blocks inference before any channel call',
        () async {
      // MIGanService resolves its artifact through ModelManager, so with no
      // checksum-verified file on disk it must fail without touching native code.
      final result = await MIGanService(models: emptyModels())
          .inpaint(image.path, mask.path);

      expect(result.ok, isFalse);
      expect(calls, isEmpty);
    });

    test('missing input image is rejected before any channel call', () async {
      final result = await MIGanService(models: emptyModels())
          .inpaint('${root.path}/nope.png', mask.path);

      expect(result.ok, isFalse);
      expect(result.error, contains('image'));
      expect(calls, isEmpty);
    });

    test('missing mask is rejected before any channel call', () async {
      final result = await MIGanService(models: emptyModels())
          .inpaint(image.path, '${root.path}/nope.png');

      expect(result.ok, isFalse);
      expect(result.error, contains('Mask'));
      expect(calls, isEmpty);
    });
  });
}
