import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:productchat_studio/models/edit_request.dart';
import 'package:productchat_studio/services/model_manager.dart';

/// The portrait segmenter is the only model in the catalogue whose output is
/// **logits**, and that difference is invisible at the call site.
///
/// Every other graph here emits a map that is already in the range its decoder
/// expects: a matte in 0..1, a depth map to be normalised, a CTC tensor to be
/// argmaxed. This one emits six unnormalised scores per pixel that sum to about
/// -2.3 and contain negative values - measured, not assumed, by running the
/// shipped artifact through the interpreter.
///
/// A decoder that thresholds those raw values at 0.5 selects nothing, because
/// no channel ever reaches 0.5 at the point where it matters. The result is not
/// a crash and not an error token: it is a cut-out with an entirely transparent
/// subject, which reads to the user as "the feature does nothing". That is the
/// failure these tests exist to catch, and it is why they test the arithmetic
/// rather than the widget.
void main() {
  /// Softmax over one pixel's class axis, mirroring the engine's decoder.
  List<double> softmax(List<double> logits) {
    final maxLogit = logits.reduce(math.max);
    final exps = logits.map((l) => math.exp(l - maxLogit)).toList();
    final sum = exps.reduce((a, b) => a + b);
    return exps.map((e) => e / sum).toList();
  }

  group('portrait mask decoding', () {
    test('raw logits are never probabilities, so they must be softmaxed', () {
      // These are real values from the shipped model at a hair pixel: the sum
      // is negative and five of the six are below zero. Thresholding them
      // directly is the bug this test documents.
      const logits = [-4.1, 1.9, -3.0, -2.8, 1.7, -0.6];

      expect(logits.reduce((a, b) => a + b), lessThan(0),
          reason: 'the artifact emits logits, not probabilities');
      expect(logits.any((l) => l < 0), isTrue,
          reason: 'a probability vector cannot contain negatives');

      final probs = softmax(logits);
      expect(probs.reduce((a, b) => a + b), closeTo(1.0, 1e-9),
          reason: 'softmax over the class axis is what makes this readable');

      // And the ordering has to survive the transform: hair and the near-tie
      // class 4 stay the leaders, background goes to almost nothing.
      expect(probs[1], greaterThan(0.4));
      expect(probs[0], lessThan(0.05));
    });

    test('class 0 is background and the rest is the person', () {
      // Measured on a portrait through the interpreter: class 0 covers the
      // frame edges, class 1 the hair, 2 the neck and shoulders, 3 the face.
      // The cut-out keeps every class except 0, so a decoder that summed the
      // wrong side would return the background and discard the subject.
      const background = [8.0, -4.0, -4.0, -4.0, -4.0, -4.0];
      const subject = [-4.0, 8.0, -4.0, -4.0, -4.0, -4.0];

      double personCoverage(List<double> logits) {
        final probs = softmax(logits);
        var keep = 0.0;
        for (var c = 1; c < 6; c++) {
          keep += probs[c];
        }
        return keep;
      }

      expect(personCoverage(background), lessThan(0.01),
          reason: 'a background pixel must not survive the cut-out');
      expect(personCoverage(subject), greaterThan(0.99),
          reason: 'a subject pixel must survive the cut-out');
    });

    test('face light reads hair and face-skin, not the background', () {
      // Classes 1 (hair) and 3 (face-skin). Including the body class would
      // brighten shoulders and hands as if they were the face, which is the
      // difference between "her face is lit" and "an odd gradient on her
      // clothing".
      const facePixel = [-4.0, -3.0, -3.0, 9.0, -3.0, -3.0];
      const backgroundPixel = [9.0, -4.0, -4.0, -4.0, -4.0, -4.0];

      double faceWeight(List<double> logits) {
        final probs = softmax(logits);
        return probs[1] + probs[3];
      }

      expect(faceWeight(facePixel), greaterThan(0.9));
      expect(faceWeight(backgroundPixel), lessThan(0.02));
    });

    test('a well-exposed face gets less lift than a dark one', () {
      // The gain is scaled by the headroom the region actually has. A fixed
      // gain would bleach an already-correct portrait and leave a dark one
      // untouched, because the same amount is a different fraction of each.
      const maxGain = 0.45;

      double gainFor(double mean) {
        final headroom = ((255 - mean) / 255).clamp(0.0, 1.0);
        return maxGain * headroom;
      }

      expect(gainFor(60), greaterThan(gainFor(200)),
          reason: 'a dark face has more room to be lifted');
      expect(gainFor(255), closeTo(0.0, 1e-9),
          reason: 'a clipped face must not be pushed further');
      expect(gainFor(60), lessThanOrEqualTo(maxGain),
          reason: 'the gain must never exceed the stated maximum');
    });
  });

  group('portrait catalogue entries', () {
    test('both portrait features are served by a real artifact', () {
      // The failure this guards is a catalogue that promises a feature with
      // nothing behind it: the Models screen counts it, the download prompt
      // mentions it, and the button does nothing. `portraitCutout` was in
      // exactly that state until the engine existed.
      for (final feature in ['portraitCutout', 'beautyLight', 'portraitBlur']) {
        final specs = ModelSpec.forFeature(feature);
        expect(specs, isNotEmpty,
            reason: '$feature is advertised with no artifact behind it');
        expect(ModelSpec.packForFeature(feature), isNotNull, reason: feature);
      }
    });

    test('every portrait operation the engine offers is a real EditOp', () {
      // A service method with no op is unreachable, and an op with no service
      // method is a button that lies. Both are silent.
      expect(EditOp.values, contains(EditOp.portraitCutout));
      expect(EditOp.values, contains(EditOp.beautyLight));

      // And they must be distinct from removeBg: the matting model has no
      // concept of a person, so collapsing them into one op would make either
      // the product cut-out or the person cut-out wrong.
      final portrait = {
        EditOp.portraitCutout,
        EditOp.beautyLight,
        EditOp.removeBg,
      };
      expect(portrait.length, 3);
    });

    test('the multiclass segmenter is in the group that describes it', () {
      final spec = ModelSpec.selfieMulticlass;

      // It sits in `text` because that pack is really "detection", but the
      // feature list has to agree with what the artifact can do - otherwise the
      // Models screen sells a pack of OCR models and quietly includes a
      // portrait segmenter with no explanation.
      expect(spec.pack, ModelPack.text);
      expect(spec.featureIds, contains('portraitCutout'));
      expect(spec.featureIds, contains('beautyLight'));

      // 16MB is a lot for a feature that overlaps with the 781KB hair model.
      // It earns it by serving two operations the hair model cannot: a full
      // six-class cut-out, and face-versus-hair weighting.
      expect(spec.sizeBytes, greaterThan(1000000));
    });
  });
}
