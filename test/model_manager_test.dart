import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:productchat_studio/services/model_manager.dart';

/// A throwaway spec. The real catalogue lives in [ModelManager]; these tests
/// only care about the verification and deletion mechanics, so the artifact is
/// synthetic.
const _fixture = ModelSpec(
  id: 'fixture',
  displayName: 'Fixture',
  url: 'https://invalid.test/fixture',
  fileName: 'fixture.bin',
  sha256: '2cf24dba5fb0a30e26e83b2ac5b9e29e1b161e5c1fa7425e73043362938b9824',
  sizeBytes: 5,
  runtime: ModelRuntime.onnx,
  pack: ModelPack.cutAndClean,
  featureIds: ['fixtureFeature'],
);

void main() {
  late Directory root;
  late ModelManager manager;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('productchat-model-test');
    manager = ModelManager(directoryProvider: () async => root);
  });

  tearDown(() async {
    if (await root.exists()) await root.delete(recursive: true);
  });

  test('recognizes a model only when SHA-256 matches', () async {
    final file = await manager.modelFile(_fixture);
    await file.writeAsString('hello');
    expect(await manager.isReady(_fixture), isTrue);

    await file.writeAsString('corrupt');
    expect(await manager.isReady(_fixture), isFalse);
  });

  test('an empty expected hash is never treated as ready', () async {
    // A model whose checksum has not been published yet must fail closed. If
    // this ever returned true, an unverified file would reach a native session.
    const unhashed = ModelSpec(
      id: 'unhashed',
      displayName: 'Unhashed',
      url: 'https://invalid.test/x',
      fileName: 'unhashed.bin',
      sha256: '',
      sizeBytes: 1,
      runtime: ModelRuntime.onnx,
      pack: ModelPack.detail,
      featureIds: const [],
    );
    final file = await manager.modelFile(unhashed);
    await file.writeAsString('anything');
    expect(await manager.isReady(unhashed), isFalse);
  });

  test('delete removes the verified model and the partial download', () async {
    final file = await manager.modelFile(_fixture);
    await file.writeAsString('data');
    await File('${file.path}.part').writeAsString('partial');

    await manager.delete(_fixture);

    expect(await file.exists(), isFalse);
    expect(await File('${file.path}.part').exists(), isFalse);
  });

  group('catalogue', () {
    test('every artifact declares a pack, a runtime and at least one feature',
        () {
      for (final spec in ModelSpec.all) {
        expect(spec.featureIds, isNotEmpty,
            reason: '${spec.id} serves no feature and is dead weight');
        expect(spec.sizeBytes, greaterThan(0), reason: spec.id);
        expect(spec.fileName, isNotEmpty);
      }
    });

    test('file names are unique, so one artifact cannot shadow another', () {
      final names = ModelSpec.all.map((m) => m.fileName).toList();
      expect(names.toSet().length, names.length);
    });

    test('artifact ids are unique', () {
      final ids = ModelSpec.all.map((m) => m.id).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('no artifact is served without a checksum', () {
      // An empty hash fails closed, which is correct — but it also means the
      // artifact can never be installed. Catch that at test time instead of at
      // a user's first tap.
      for (final spec in ModelSpec.all) {
        expect(spec.sha256, isNotEmpty,
            reason: '${spec.id} has no published checksum');
      }
    });

    test('a cut-out feature resolves to at least one artifact', () {
      expect(ModelSpec.forFeature('removeBgPrecise'), isNotEmpty);
    });

    test('an unknown feature resolves to nothing, not to everything', () {
      expect(ModelSpec.forFeature('noSuchFeature'), isEmpty);
    });

    test('every pack that has artifacts totals a plausible size', () {
      // Packs are declared ahead of the artifacts that fill them, so an empty
      // pack is legitimate during the migration. What must never happen is a
      // pack that claims artifacts but reports zero bytes — the Models screen
      // would print "0 MB" and the install button would look like a no-op.
      for (final pack in ModelPack.values) {
        final specs = ModelSpec.forPack(pack);
        if (specs.isEmpty) continue;
        expect(ModelManager.packSizeBytes(pack), greaterThan(0),
            reason: pack.name);
      }
    });

    test('no pack declares an artifact without a size', () {
      for (final spec in ModelSpec.all) {
        expect(spec.sizeBytes, greaterThan(0), reason: spec.id);
      }
    });
  });

  group('pack remaining bytes', () {
    test('reports the whole pack when nothing is installed', () async {
      // Empty checksums make every artifact "not ready", so the remaining count
      // must equal the declared total — this is the number the UI promises to
      // download.
      final total = ModelManager.packSizeBytes(ModelPack.cutAndClean);
      final remaining = await manager.packRemainingBytes(ModelPack.cutAndClean);
      // Artifacts with no published checksum can never be ready, so the whole
      // pack counts as remaining.
      expect(remaining, total);
    });
  });
}
