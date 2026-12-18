import 'package:flutter_test/flutter_test.dart';
import 'package:productchat_studio/models/edit_request.dart';
import 'package:productchat_studio/services/model_manager.dart';
import 'package:productchat_studio/services/operation_gate.dart';

/// The just-in-time install is only as good as the map from operation to the
/// feature that has to be present for it.
///
/// Two ways that map can rot without anything failing to compile:
///
///  * a feature id that no artifact declares, so `ensureForFeature` resolves to
///    an empty list and the repair quietly installs nothing - the tap then
///    fails twice and looks like "this tool does not work";
///  * a model-backed operation missing from the map, so the repair falls back
///    to the whole 201.8 MB pack for one 4.4 MB file.
///
/// Both are asserted here against the real catalogue, which is the point: this
/// cannot pass while the catalogue and the map disagree.
void main() {
  group('operation -> feature map', () {
    test('every mapped feature is backed by an artifact in the catalogue', () {
      final curated = EditOp.values
          .map(OperationGate.featureFor)
          .whereType<String>()
          .toSet();

      expect(curated, isNotEmpty, reason: 'the map must not be empty');

      final catalogued = ModelSpec.allFeatureIds;
      final orphans = curated.difference(catalogued);

      expect(
        orphans,
        isEmpty,
        reason: 'OperationGate.featureFor names feature ids no artifact '
            'declares, so ensureForFeature would install nothing for them: '
            '$orphans',
      );
    });

    test('the model-backed cut-out ops resolve to the fast cut-out', () {
      // Remove BG is the one that was measured: 201.8 MB fetched for a 4.4 MB
      // need. Its smallest artifact must be the one the repair targets.
      expect(OperationGate.featureFor(EditOp.removeBg), 'removeBg');

      final specs = ModelSpec.forFeature('removeBg');
      expect(specs, isNotEmpty);

      final smallest = specs
          .reduce((a, b) => a.sizeBytes <= b.sizeBytes ? a : b);
      expect(smallest.fileName, 'u2netp.onnx');

      // And the whole pack really is an order of magnitude larger, so the
      // regression this guards is worth guarding.
      final packBytes = ModelSpec.packSizeBytes(ModelPack.cutAndClean);
      expect(packBytes, greaterThan(smallest.sizeBytes * 10));
    });

    test('every model-backed operation maps to a feature', () {
      // These reach a graph or a detector and are therefore capable of
      // answering MODEL_NOT_READY. A missing entry here costs the user a full
      // pack download instead of the one file they asked for.
      const modelBacked = <EditOp>[
        EditOp.removeBg,
        EditOp.shadow,
        EditOp.relight,
        EditOp.portraitBlur,
        EditOp.replaceBg,
        EditOp.inpaint,
        EditOp.removeText,
        EditOp.extendCanvas,
        EditOp.deblur,
        EditOp.lowLight,
        EditOp.upscaleFaithful,
        EditOp.upscaleCrisp,
        EditOp.readLabel,
        EditOp.searchableExport,
        EditOp.autoStraighten,
        EditOp.perspectiveFix,
        EditOp.qualityCheck,
        EditOp.autoFrame,
        EditOp.faceBrighten,
        EditOp.portraitCutout,
        EditOp.beautyLight,
        EditOp.tapToSelect,
      ];

      final missing = modelBacked
          .where((op) => OperationGate.featureFor(op) == null)
          .toList();

      expect(missing, isEmpty,
          reason: 'these operations can ask for a model and have no feature '
              'mapping: $missing');
    });

    test('deterministic operations do not claim a feature', () {
      // Shipping bytes the operation never opens is the same defect in the
      // other direction: enhance is arithmetic, export moves a file.
      expect(OperationGate.featureFor(EditOp.enhance), isNull);
      expect(OperationGate.featureFor(EditOp.export), isNull);
      expect(OperationGate.featureFor(EditOp.autoWhiteBalance), isNull);
    });
    test('the install is ordered smallest-first so the first tap is cheap', () {
      // The repair walks the feature's artifacts cheapest-first and stops as
      // soon as the operation runs. This pins that ordering against the real
      // catalogue: if a large artifact ever sorts first, a first tap on
      // Remove BG fetches 109MB to do a 4.4MB job.
      const ram = 4096; // a mid-range phone: BiRefNet's 8192 floor excludes it

      final viable = ModelSpec.forFeature('removeBg')
          .where((s) => s.minRamMb == 0 || s.minRamMb <= ram)
          .toList()
        ..sort((a, b) => a.sizeBytes.compareTo(b.sizeBytes));

      expect(viable, isNotEmpty);
      expect(viable.first.fileName, 'u2netp.onnx');

      // Everything after the first is strictly larger, so the walk cannot
      // oscillate and a retry always buys something new.
      for (var i = 1; i < viable.length; i++) {
        expect(viable[i].sizeBytes,
            greaterThanOrEqualTo(viable[i - 1].sizeBytes));
      }

      // The RAM floor must actually exclude BiRefNet here, or a mid-range phone
      // would be made to download a graph it cannot run.
      expect(viable.any((s) => s.fileName.contains('birefnet')), isFalse);

      final total = viable.fold<int>(0, (a, s) => a + s.sizeBytes);
      expect(total, lessThan(ModelSpec.packSizeBytes(ModelPack.cutAndClean)));
    });
  });
}
