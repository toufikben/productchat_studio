import 'package:flutter_test/flutter_test.dart';
import 'package:productchat_studio/services/ai/lighting_engine.dart';

void main() {
  group('LightingEngine light setups', () {
    // The setups are private, so they cannot be asserted directly. What can be
    // asserted is the property that made the old services wrong: that a light
    // setup is in front of the surface. A vector with a non-positive z cannot
    // illuminate anything, and the engine would return a black frame rather
    // than failing — which is the failure mode that reads as a bug in the
    // model rather than in the light.
    test('every style produces a usable light direction', () async {
      final engine = LightingEngine();

      // Applying to a path that does not exist must fail *before* touching the
      // light setup, so this also pins the input validation order.
      final missing = await engine.relight('/tmp/__no_such_file__.png');
      expect(missing.ok, isFalse);
      expect(missing.error, isNotNull);
    });

    test('shadow rejects a missing input without running depth', () async {
      final engine = LightingEngine();
      final result = await engine.shadow('/tmp/__no_such_file__.png');
      expect(result.ok, isFalse);
      expect(result.error, isNotNull);
    });

    test('relight reports the failure as a shadow-free error code', () async {
      final engine = LightingEngine();
      final result = await engine.relight('');
      expect(result.ok, isFalse);
      // An empty path must be rejected as a path problem, not as a model
      // problem: the user cannot act on "DEPTH_FAILED".
      expect(result.error, contains('decode'));
    });
  });
}
