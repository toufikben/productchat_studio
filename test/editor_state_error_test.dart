import 'package:flutter_test/flutter_test.dart';
import 'package:productchat_studio/features/editor/editor_controller.dart';

/// A failed operation used to leave the screen looking like a dead button.
///
/// `EditorState.copyWith` rebuilt the `error` field from its own parameter, so
/// every `copyWith` - including the `finally { busy: false }` at the end of
/// `_apply` - erased whatever message the failure had just set. The editor
/// draws `localisedError(s.error, ...)` under the canvas, which means the
/// message was gone before any frame could render it. Measured on the phone
/// Dec 2026: Remove BG, Shadow and Enhance each showed a spinner and then
/// silence, with no error anywhere.
///
/// These tests pin the state contract, not the wording: the screen is the layer
/// that translates, and it can only translate what reaches it.
void main() {
  group('EditorState.copyWith', () {
    test('carries a previous error forward when nothing is passed', () {
      // This is the exact sequence _apply performs: set the message, then clear
      // busy in `finally`. The second copyWith must not take the first one's
      // work away.
      const failed = EditorState(error: 'SHADOW_FAILED', busy: true);
      final afterSpinner = failed.copyWith(busy: false);

      expect(afterSpinner.error, 'SHADOW_FAILED',
          reason: 'the finally block clearing busy must not drop the message');
      expect(afterSpinner.busy, isFalse);
    });

    test('a new error replaces the old one', () {
      const failed = EditorState(error: 'SHADOW_FAILED');
      expect(failed.copyWith(error: 'RELIGHT_FAILED').error, 'RELIGHT_FAILED');
    });

    test('clearing is explicit and opt-in', () {
      // The next attempt wants a clean slate without the previous failure
      // sitting under the canvas while the new one runs. That is the only
      // caller allowed to erase it, and it has to say so.
      const failed = EditorState(error: 'SHADOW_FAILED');
      expect(failed.copyWith(clearError: true).error, isNull);
    });

    test('clearError wins over a passed error, so a start is never stale', () {
      // _apply starts with `copyWith(busy: true, clearError: true)`. A stray
      // `error:` argument on that same call must not resurrect the old message
      // on top of a fresh attempt.
      const failed = EditorState(error: 'SHADOW_FAILED');
      final started = failed.copyWith(busy: true, clearError: true);
      expect(started.error, isNull);
      expect(started.busy, isTrue);
    });

    test('an unrelated copyWith keeps the error', () {
      // Undo, redo, moving a text layer and opening the layers panel all
      // copyWith. None of them fixed the failure, so none of them may hide it.
      const failed = EditorState(error: 'GATE_QUOTA_EXHAUSTED:30');
      expect(failed.copyWith(showLayers: true).error, 'GATE_QUOTA_EXHAUSTED:30');
      expect(failed.copyWith(showBefore: true).error, 'GATE_QUOTA_EXHAUSTED:30');
      expect(failed.copyWith(readText: 'hello').error,
          'GATE_QUOTA_EXHAUSTED:30');
    });
  });

  group('error tokens the state carries', () {
    test('the fallback token is a token, not a sentence', () {
      // The screen classifies tokens. A sentence here would be English printed
      // verbatim in an Arabic UI.
      expect(errFallbackToken, 'ERR_FALLBACK');
      expect(errFallbackToken.contains(' '), isFalse);
    });
  });
}
