import 'package:flutter_test/flutter_test.dart';
import 'package:productchat_studio/services/error_messages.dart';

void main() {
  group('friendlyError', () {
    test('turns a missing pack into an instruction with the pack name', () {
      final message = friendlyError(
        'MODEL_NOT_READY: download Light & Shape in Settings → Model packs',
      );

      // The user must be told what to do, not that model_ready is false.
      expect(message, contains('download'));
      expect(message, contains('Light & Shape'));
      expect(message, isNot(contains('MODEL_NOT_READY')));
    });

    test('a missing pack with no instruction still names the destination', () {
      final message = friendlyError('MODEL_NOT_READY');
      expect(message, contains('Model packs'));
    });

    test('a prefixed platform failure is replaced, not appended', () {
      final message = friendlyError(
        'SHADOW_FAILED: FileSystemException: Cannot open file, errno = 2',
      );

      expect(message, isNot(contains('FileSystemException')));
      expect(message, isNot(contains('errno')));
      expect(message, isNot(contains('SHADOW_FAILED')));
      expect(message, contains('shadow'));
    });

    test('every declared family is rewritten', () {
      // A family added to the map but not reachable through a real service is
      // harmless; one that is reachable but missing from the map shows the user
      // an internal label. This pins the families the services actually emit.
      const emitted = [
        'RELIGHT_FAILED: x',
        'PORTRAIT_BLUR_FAILED: x',
        'RESTORE_FAILED: x',
        'UPSCALE_FAILED: x',
        'INFERENCE_FAILED: x',
        'INPAINT_FAILED: x',
        'DEPTH_FAILED: x',
        'OUTPUT_INVALID',
        'OUTPUT_UNREADABLE',
        'DECODE_FAILED: x',
      ];
      for (final raw in emitted) {
        expect(friendlyError(raw), isNot(contains('_')),
            reason: '$raw leaked its internal label');
      }
    });

    test('out of memory says something a user can act on', () {
      final message = friendlyError('java.lang.OutOfMemoryError: bitmap');
      expect(message.toLowerCase(), contains('too large'));
    });

    test('an already-readable sentence is preserved', () {
      const sentence = 'A mask is required for conversational editing';
      expect(friendlyError(sentence), sentence);
    });

    test('empty input falls back rather than showing nothing', () {
      expect(friendlyError(null, fallback: 'Nope.'), 'Nope.');
      expect(friendlyError('   ', fallback: 'Nope.'), 'Nope.');
    });

    test('isMissingModel recognises the label in any case of whitespace', () {
      expect(isMissingModel('MODEL_NOT_READY: download X'), isTrue);
      expect(isMissingModel('  MODEL_NOT_READY'), isTrue);
      expect(isMissingModel('OUTPUT_INVALID'), isFalse);
      expect(isMissingModel(null), isFalse);
    });
  });
}
