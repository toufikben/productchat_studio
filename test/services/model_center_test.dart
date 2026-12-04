import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:productchat_studio/features/settings/models_screen.dart';
import 'package:productchat_studio/services/model_manager.dart';

void main() {
  group('ModelCenterState', () {
    test('starts empty and reports everything as not downloaded', () {
      const state = ModelCenterState();
      expect(state.states, isEmpty);
      expect(state.progress, isEmpty);
      expect(state.errors, isEmpty);
      expect(state.stateOf(ModelManager.birefnet), ModelState.notDownloaded);
    });

    test('copyWith updates states', () {
      const state = ModelCenterState();
      final updated = state.copyWith(
        states: {ModelManager.birefnet.fileName: ModelState.ready},
      );
      expect(updated.stateOf(ModelManager.birefnet), ModelState.ready);
    });

    test('copyWith preserves unchanged fields', () {
      const state = ModelCenterState(
        states: {'a.bin': ModelState.ready},
        progress: {'a.bin': 1.0},
      );
      final updated = state.copyWith(errors: {'a.bin': 'boom'});
      expect(updated.states['a.bin'], ModelState.ready);
      expect(updated.progress['a.bin'], 1.0);
      expect(updated.errors['a.bin'], 'boom');
    });

    test('a pack is complete only when every artifact is ready', () {
      // Pick the largest pack so the "partial" case is genuinely partial rather
      // than a one-artifact pack where a single ready row *is* complete.
      final specs = ModelPack.values
          .map(ModelSpec.forPack)
          .reduce((a, b) => a.length >= b.length ? a : b);
      expect(specs.length, greaterThan(1),
          reason: 'no pack has two artifacts, so this cannot be tested');

      final partial = ModelCenterState(states: {
        for (var i = 0; i < specs.length; i++)
          specs[i].fileName:
              i == 0 ? ModelState.ready : ModelState.notDownloaded,
      });
      expect(partial.packComplete(specs.first.pack), isFalse);
      expect(partial.readyIn(specs.first.pack), 1);

      final full = ModelCenterState(states: {
        for (final s in specs) s.fileName: ModelState.ready,
      });
      expect(full.packComplete(specs.first.pack), isTrue);
    });

    test('a pack is busy while any artifact is downloading or verifying', () {
      final specs = ModelSpec.forPack(ModelPack.cutAndClean);
      expect(specs, isNotEmpty);

      final busy = ModelCenterState(states: {
        specs.first.fileName: ModelState.downloading,
      });
      expect(busy.isBusy(ModelPack.cutAndClean), isTrue);

      final verifying = ModelCenterState(states: {
        specs.first.fileName: ModelState.verifying,
      });
      expect(verifying.isBusy(ModelPack.cutAndClean), isTrue);

      final idle = ModelCenterState(states: {
        specs.first.fileName: ModelState.failed,
      });
      expect(idle.isBusy(ModelPack.cutAndClean), isFalse);
    });
  });

  group('pack copy', () {
    test('every pack has an icon', () {
      for (final pack in ModelPack.values) {
        // The title and subtitle moved onto the localisation object, because
        // they are shown to the user and an enum cannot translate. The enum
        // still carries `title` for the English-only error path.
        expect(pack.title, isNotEmpty, reason: pack.name);
        expect(pack.icon, isNotNull, reason: pack.name);
      }
    });

    test('pack titles are distinct so the UI cannot show two identical rows',
        () {
      final titles = ModelPack.values.map((p) => p.title).toList();
      expect(titles.toSet().length, titles.length);
    });
  });

  group('ModelCenter', () {
    test('scans disk on construction and reports not-downloaded on a bare dir',
        () async {
      final root = await Directory.systemTemp.createTemp('pc-model-center');
      addTearDown(() => root.delete(recursive: true));

      final center = ModelCenter(
          models: ModelManager(directoryProvider: () async => root));
      addTearDown(center.dispose);

      // _scan() is fired from the constructor; give it a turn to finish.
      await Future<void>.delayed(const Duration(milliseconds: 50));

      for (final spec in ModelSpec.all) {
        expect(center.state.stateOf(spec), ModelState.notDownloaded,
            reason: spec.id);
      }
    });
  });
}
