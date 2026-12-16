import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:productchat_studio/models/edit_request.dart';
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
      expect(ModelSpec.forFeature('removeBg'), isNotEmpty);
    });

    test('every advertised feature id is a real operation', () {
      // `featureIds` is not decoration: it is what `forFeature` turns into a
      // download prompt, so a name that no operation answers sends the user to
      // fetch an artifact for a feature they cannot run. This catalogue had
      // eleven such names - `studioShadow`, `removeBgPrecise`, `harmonize`,
      // `ghostMannequin`, `extendCanvas` and six more - each of which resolved
      // to a 25-114MB download behind an op that did not exist or was spelled
      // differently in the enum. Comparing against the enum is the only check
      // that cannot drift.
      final ops = EditOp.values.map((o) => o.name).toSet();
      for (final feature in ModelSpec.allFeatureIds) {
        expect(ops, contains(feature),
            reason: 'featureIds advertises "$feature" but no EditOp has that '
                'name, so nothing can run it');
      }
    });

    test('an unknown feature resolves to nothing, not to everything', () {
      expect(ModelSpec.forFeature('noSuchFeature'), isEmpty);
    });

    test('every artifact is loaded by some engine, not merely catalogued', () {
      // The catalogue promises the download does something. `featureIds` is
      // checked against the EditOp enum above, which proves the operation
      // exists - but not that any code ever loads *this* artifact to serve it.
      //
      // `hair_segmenter.tflite` sat in exactly that hole: 780KB, advertised as
      // serving portraitCutout and portraitBlur, while PortraitEngine served
      // both from selfie_multiclass and nothing referenced the file outside the
      // catalogue itself. The user paid the download for a model never run.
      //
      // Loading happens in two places: a Dart `LitertGraph` that names the spec,
      // and a native bridge that opens the file by name. Either counts. The
      // catalogue and constants are excluded so a spec cannot vouch for itself.
      final sources = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .where((f) => !f.path.endsWith('model_manager.dart'))
          .where((f) => !f.path.endsWith('constants.dart'))
          .map((f) => f.readAsStringSync())
          .toList();

      // Native bridges live outside lib/, and two graphs load by file name.
      final kotlin = Directory('android/app/src/main/kotlin')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.kt'))
          .map((f) => f.readAsStringSync())
          .toList();

      final haystack = [...sources, ...kotlin].join('\n');

      // The getter name is not derivable from the id (`selfieMulticlass` vs
      // `'selfie_multiclass'`, `esrganX4v3` vs `'realesr_general_x4v3'`), so the
      // catalogue itself supplies it: every `static const x = ModelSpec(...)`
      // declares `id:` on the next few lines.
      final getters = <String, String>{};
      final declared = RegExp(
        r"static const (\w+)\s*=\s*ModelSpec\(\s*\n\s*id:\s*'([^']+)'",
      );
      for (final m in declared.allMatches(
        File('lib/services/model_manager.dart').readAsStringSync(),
      )) {
        getters[m.group(2)!] = m.group(1)!;
      }

      for (final spec in ModelSpec.all) {
        // Three loading routes, all of them real:
        //   * `spec.fileName`  - LiteRT fetches it from the cache by name;
        //   * `ModelManager.x` - the ONNX bridges take a resolved path;
        //   * `ModelSpec.x`    - a `LitertGraph` names its spec.
        // `model_manager.dart` and `constants.dart` are excluded above, so any
        // match is a consumer rather than the catalogue vouching for itself.
        final getter = getters[spec.id];
        final byFile = haystack.contains(spec.fileName);
        final byManager = getter != null &&
            RegExp('ModelManager\\.${RegExp.escape(getter)}\\b')
                .hasMatch(haystack);
        final bySpec = getter != null &&
            RegExp('ModelSpec\\.${RegExp.escape(getter)}\\b')
                .hasMatch(haystack);

        expect(
          byFile || byManager || bySpec,
          isTrue,
          reason: '${spec.fileName} (${spec.sizeBytes} bytes) is in the '
              'catalogue but no engine opens it, so downloading it changes '
              'nothing the user can see',
        );
      }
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

    test('every checksum is a well-formed lowercase SHA-256', () {
      // A truncated or hex-uppercase digest does not fail loudly: the digest
      // comparison just never matches, so the artifact downloads, verifies
      // false, and is deleted — for every user, forever, with no error.
      final hex = RegExp(r'^[0-9a-f]{64}$');
      for (final spec in ModelSpec.all) {
        expect(hex.hasMatch(spec.sha256), isTrue,
            reason: '${spec.id} checksum is not 64 lowercase hex chars: '
                '${spec.sha256}');
      }
    });

    test('no two artifacts share a checksum', () {
      // Two files with one digest means one of the two was invented: they were
      // written from the same template and the second was never replaced with
      // its real value. The download then succeeds for whichever arrived first
      // and silently fails verification for the other, which looks like a
      // network problem and is nearly impossible to diagnose from a bug report.
      final seen = <String, String>{};
      for (final spec in ModelSpec.all) {
        final clash = seen[spec.sha256];
        expect(clash, isNull,
            reason: '${spec.id} and $clash share the same checksum, so at '
                'least one is wrong');
        seen[spec.sha256] = spec.id;
      }
    });

    test('every artifact downloads over https', () {
      // Plain http would make the artifact interceptable in transit. The
      // checksum still gates what reaches a native session, but a swapped file
      // is a wasted download for the user and a courtesy we should not extend.
      // A local name may legitimately differ from the upstream path (BiRefNet
      // and MODNet are both fetched as `model*.onnx` and stored under a
      // descriptive name), so the file name is not required to appear in the
      // URL.
      for (final spec in ModelSpec.all) {
        final uri = Uri.parse(spec.url);
        expect(uri.scheme, 'https', reason: spec.id);
        expect(uri.host, isNotEmpty, reason: spec.id);
        expect(uri.pathSegments.isEmpty, isFalse, reason: spec.id);
      }
    });

    test('the catalogue covers every pack', () {
      // A pack with no artifacts renders as an empty section in the Models
      // screen — a download button that installs nothing.
      for (final pack in ModelPack.values) {
        expect(ModelSpec.forPack(pack), isNotEmpty, reason: pack.name);
      }
    });

    test('every advertised feature resolves to at least one artifact', () {
      for (final feature in ModelSpec.allFeatureIds) {
        expect(ModelSpec.forFeature(feature), isNotEmpty, reason: feature);
        expect(ModelSpec.packForFeature(feature), isNotNull, reason: feature);
      }
    });

    test('every declared artifact is reachable through the download index', () {
      // The catalogue has two sources of truth: the `ModelSpec` constants and
      // the `_byFileName` map that `all`, `forPack` and `specFor` read. A spec
      // declared but missing from that map is invisible to the downloader - it
      // never appears in a pack, never gets its bytes counted, and `readyPath`
      // can only fail. That is exactly what happened to the OCR dictionary: the
      // const existed, the pack size undercounted it, and every text read failed
      // with MODEL_NOT_READY after a successful "download".
      const declared = <ModelSpec>[
        ModelSpec.birefnet,
        ModelSpec.migan,
        ModelSpec.modnet,
        ModelSpec.magicTouch,
        ModelSpec.unisal,
        ModelSpec.depthAnything,
        ModelSpec.mlsd,
        ModelSpec.cpgaLowLight,
        ModelSpec.yuNet,
        ModelSpec.nimaAesthetic,
        ModelSpec.nimaTechnical,
        ModelSpec.nafNet,
        ModelSpec.edsr,
        ModelSpec.esrganX4v3,
        ModelSpec.ocrDet,
        ModelSpec.ocrRec,
        ModelSpec.ocrDict,
        ModelSpec.selfieMulticlass,
        ModelSpec.u2net,
      ];

      final indexed = ModelSpec.all.toSet();
      for (final spec in declared) {
        expect(indexed.contains(spec), isTrue,
            reason: '${spec.id} (${spec.fileName}) is declared but not '
                'downloadable - add it to _byFileName');
        expect(ModelSpec.specFor(spec.fileName), isNotNull,
            reason: '${spec.fileName} cannot be looked up by file name');
      }

      // The other direction: nothing in the index is absent from the list above,
      // so adding an artifact forces a conscious update here.
      expect(indexed.length, declared.length,
          reason: 'the index and this list disagree - one of them is stale');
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
