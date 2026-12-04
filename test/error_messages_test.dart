import 'package:flutter_test/flutter_test.dart';
import 'package:productchat_studio/services/error_messages.dart';
import 'package:productchat_studio/services/operation_gate.dart';

/// Guards the classifier.
///
/// `error_messages.dart` used to hold twenty-seven finished English sentences.
/// It now answers only "what happened"; `error_l10n.dart` supplies the words.
/// These tests pin the classification, because a misclassified error shows the
/// user the wrong sentence - and a wrong sentence about a failure is worse than
/// a vague one.
void main() {
  group('classifyError', () {
    test('a missing pack keeps the pack name', () {
      final e = classifyError(
        'MODEL_NOT_READY: download Light & Shape in Settings → Model packs',
      );
      expect(e.kind, ErrorKind.modelMissing);
      // The pack name is data the sentence needs; the surrounding English is
      // discarded, because the sentence is rebuilt in the user's language.
      expect(e.detail.packName, 'Light & Shape');
    });

    test('a missing pack with no instruction still classifies', () {
      final e = classifyError('MODEL_NOT_READY');
      expect(e.kind, ErrorKind.modelMissing);
      expect(e.detail.packName, isNull);
    });

    test('a prefixed platform failure is classified, not passed through', () {
      final e = classifyError(
        'SHADOW_FAILED: FileSystemException: Cannot open file, errno = 2',
      );
      expect(e.kind, ErrorKind.shadowFailed);
    });

    test('every declared family is classified', () {
      // A family the services emit but the map lacks would show the user the
      // generic sentence instead of the specific one.
      const emitted = {
        'SHADOW_FAILED: x': ErrorKind.shadowFailed,
        'RELIGHT_FAILED: x': ErrorKind.relightFailed,
        'PORTRAIT_BLUR_FAILED: x': ErrorKind.portraitBlurFailed,
        'RESTORE_FAILED: x': ErrorKind.restoreFailed,
        'UPSCALE_FAILED: x': ErrorKind.upscaleFailed,
        'INFERENCE_FAILED: x': ErrorKind.inferenceFailed,
        'INPAINT_FAILED: x': ErrorKind.inpaintFailed,
        'DEPTH_FAILED: x': ErrorKind.depthFailed,
        'OUTPUT_INVALID': ErrorKind.outputInvalid,
        'OUTPUT_UNREADABLE': ErrorKind.outputUnreadable,
        'RESTORE_OUTPUT_UNREADABLE': ErrorKind.restoreOutputUnreadable,
        'DECODE_FAILED: x': ErrorKind.decodeFailed,
        'ENCODE_FAILED: x': ErrorKind.encodeFailed,
        'NO_STRAIGHT_LINES': ErrorKind.noStraightLines,
        'ALREADY_LEVEL': ErrorKind.alreadyLevel,
        'NO_QUADRILATERAL': ErrorKind.noQuadrilateral,
        'SALIENCY_FAILED': ErrorKind.saliencyFailed,
        'SALIENCY_UNREADABLE': ErrorKind.saliencyUnreadable,
        'NO_SALIENT_REGION': ErrorKind.noSalientRegion,
        'NO_COLOR_CAST': ErrorKind.noColorCast,
        'NO_FACE_FOUND': ErrorKind.noFaceFound,
        'FACE_FAILED': ErrorKind.faceFailed,
        '$gateProRequired': ErrorKind.gateProRequired,
        '$gateCredits': ErrorKind.gateCredits,
      };
      for (final entry in emitted.entries) {
        expect(classifyError(entry.key).kind, entry.value,
            reason: '${entry.key} classified wrongly');
      }
    });

    test('RESTORE_OUTPUT_UNREADABLE is not shadowed by RESTORE_FAILED', () {
      // Both start with RESTORE. If the shorter prefix is tested first, the
      // longer one is unreachable and the user is told the wrong thing.
      expect(
        classifyError('RESTORE_OUTPUT_UNREADABLE').kind,
        ErrorKind.restoreOutputUnreadable,
      );
    });

    test('the quota token carries its count', () {
      final e = classifyError('$gateQuotaExhausted:20');
      expect(e.kind, ErrorKind.gateQuotaExhausted);
      expect(e.detail.count, 20);
    });

    test('the quota token falls back to the constant when bare', () {
      final e = classifyError(gateQuotaExhausted);
      expect(e.kind, ErrorKind.gateQuotaExhausted);
      // Must be the constant, never a typed literal - the same rule the Free
      // tier subtitle follows.
      expect(e.detail.count, isNotNull);
      expect(e.detail.count, greaterThan(0));
    });

    test('out of memory is recognised through several spellings', () {
      for (final raw in [
        'java.lang.OutOfMemoryError: bitmap',
        'OutOfMemory',
        'failed to allocate 64MB',
      ]) {
        expect(classifyError(raw).kind, ErrorKind.outOfMemory, reason: raw);
      }
    });

    test('an already-readable sentence is passed through', () {
      const sentence = 'A mask is required for conversational editing';
      final e = classifyError(sentence);
      expect(e.kind, ErrorKind.passthrough);
      expect(e.detail.sentence, sentence);
    });

    test('empty input is unknown rather than a crash', () {
      expect(classifyError(null).kind, ErrorKind.unknown);
      expect(classifyError('   ').kind, ErrorKind.unknown);
    });

    test('an unrecognisable label is unknown, not passthrough', () {
      // Passthrough would print the label at the user. Unknown lets the caller
      // supply a screen-specific fallback instead.
      expect(classifyError('WEIRD_INTERNAL_LABEL').kind, ErrorKind.unknown);
    });
  });

  group('isMissingModel', () {
    test('recognises the label in any whitespace', () {
      expect(isMissingModel('MODEL_NOT_READY: download X'), isTrue);
      expect(isMissingModel('  MODEL_NOT_READY'), isTrue);
      expect(isMissingModel('OUTPUT_INVALID'), isFalse);
      expect(isMissingModel(null), isFalse);
    });
  });

  group('missingModelResult', () {
    test('emits a token the classifier understands, not a sentence', () {
      // The result travels to a screen that may be in any language, so it must
      // not carry English.
      final result = missingModelResult();
      expect(result.ok, isFalse);
      final e = classifyError(result.error);
      expect(e.kind, ErrorKind.modelMissing);
      expect(result.error, contains('MODEL_NOT_READY'));
    });
  });
}
