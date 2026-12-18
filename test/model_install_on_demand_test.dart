import 'package:flutter_test/flutter_test.dart';
import 'package:productchat_studio/models/edit_request.dart';
import 'package:productchat_studio/services/error_messages.dart';
import 'package:productchat_studio/services/model_manager.dart';
import 'package:productchat_studio/services/operation_gate.dart';

/// Cover for the just-in-time install (defect D3, measured on the phone
/// Dec 2026): a released build ships with 0 of 19 model packs, so the first
/// tap on a model-backed tool used to be answered with "download Cut & Clean
/// in Settings" for an app that could have done the work itself.
///
/// The gate now installs the pack named in the failure and retries once. These
/// tests pin the parts that decide *whether* to install, because the wrong
/// answer there either hides a real failure behind a download or spends the
/// user's data on a pack the operation never asked for.
void main() {
  group('pack title lookup', () {
    test('every pack title resolves back to its pack', () {
      // The title travels from the service (as an error) to the gate (as a
      // repair action). If these ever drift, the gate silently stops
      // installing and the user is back to being told to go to Settings.
      for (final pack in ModelPack.values) {
        expect(ModelSpec.packForTitle(pack.title), pack,
            reason: '${pack.title} must round-trip');
      }
    });

    test('lookup is case and whitespace tolerant', () {
      expect(ModelSpec.packForTitle('  cut & clean '), ModelPack.cutAndClean);
    });

    test('an unknown title resolves to nothing, not to a guess', () {
      // Guessing would install a pack the failure never named.
      expect(ModelSpec.packForTitle('Some Other Pack'), isNull);
      expect(ModelSpec.packForTitle(''), isNull);
    });
  });

  group('classifyError reads the pack name without trusting the sentence', () {
    test('a pack-missing failure carries the pack name', () {
      final c = classifyError(
        'MODEL_NOT_READY: download Cut & Clean in Settings → Model packs',
      );
      expect(c.kind, ErrorKind.modelMissing);
      expect(c.detail?.packName, 'Cut & Clean');
    });

    test('a bare token still classifies as a missing model', () {
      final c = classifyError('MODEL_NOT_READY');
      expect(c.kind, ErrorKind.modelMissing);
      expect(c.detail?.packName, isNull);
    });

    test('a real failure is not mistaken for a missing model', () {
      // If this returned true, the gate would download a pack and retry a
      // photo that was never going to work.
      expect(isMissingModel('CUTOUT_FAILED: no subject was separated'), isFalse);
      expect(isMissingModel('OUT_OF_MEMORY'), isFalse);
      expect(isMissingModel(null), isFalse);
    });
  });
}
