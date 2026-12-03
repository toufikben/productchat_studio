import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:productchat_studio/services/ai/quality_engine.dart';

/// Tests for the scoring arithmetic and the graph contract.
///
/// The models themselves need a phone. What can be wrong without one is the
/// conversion from a distribution to a number and from two numbers to a verdict
/// - and both of those decide whether the tool tells the truth.

/// A distribution concentrated on one bin.
Float32List peaked(int bin) {
  final d = Float32List(10);
  d[bin] = 1.0;
  return d;
}

void main() {
  group('scoreOf', () {
    test('a distribution peaked at bin 0 scores 1, not 0', () {
      // Bins are 1..10, so index 0 is a score of 1. An off-by-one here would
      // shift every judgement in the app by a whole point.
      expect(QualityEngine.scoreOf(peaked(0)), closeTo(1.0, 1e-9));
    });

    test('a distribution peaked at the last bin scores 10', () {
      expect(QualityEngine.scoreOf(peaked(9)), closeTo(10.0, 1e-9));
    });

    test('a flat distribution scores the midpoint of the scale', () {
      final d = Float32List(10)..fillRange(0, 10, 0.1);
      expect(QualityEngine.scoreOf(d), closeTo(5.5, 1e-9));
    });

    test('the score is the expectation, not the argmax', () {
      // 0.5 at 2 and 0.5 at 9 must read 5.5. An argmax would call this a 9.
      final d = Float32List(10);
      d[1] = 0.5;
      d[8] = 0.5;
      expect(QualityEngine.scoreOf(d), closeTo(5.5, 1e-9));
    });

    test('a distribution that does not sum to one is normalised', () {
      // A quantised model emits mass slightly off 1.0. Dividing by ten instead
      // of by the real mass biases every score by a percent or two - small, but
      // it is a bias, and it appears on every photo.
      final d = Float32List(10)..fillRange(0, 10, 0.11); // sums to 1.1
      expect(QualityEngine.scoreOf(d), closeTo(5.5, 1e-9));
    });

    test('a short distribution scores zero rather than throwing', () {
      expect(QualityEngine.scoreOf(Float32List(3)), 0);
    });

    test('an empty distribution scores zero', () {
      expect(QualityEngine.scoreOf(Float32List(0)), 0);
    });

    test('a NaN bin is ignored, not propagated', () {
      final d = Float32List(10);
      d[0] = 0.5;
      d[1] = double.nan;
      d[9] = 0.5;
      expect(QualityEngine.scoreOf(d), closeTo(5.5, 1e-9));
    });
  });

  group('graph contract', () {
    test('both graphs declare 224 NHWC at -1..1', () {
      for (final g in [
        QualityEngine.aestheticGraph,
        QualityEngine.technicalGraph,
      ]) {
        expect(g.inputShape, [1, 224, 224, 3]);
        expect(g.inputLayout, 'nhwc');
        // (v - 0.5) / 0.5 maps 0..1 onto -1..1 exactly, which is the card's
        // scale.
        expect(g.inputMean, [0.5, 0.5, 0.5]);
        expect(g.inputStd, [0.5, 0.5, 0.5]);
      }
    });

    test('the two graphs are distinct models', () {
      expect(
        QualityEngine.aestheticGraph.spec,
        isNot(same(QualityEngine.technicalGraph.spec)),
      );
    });
  });

  group('QualityReport', () {
    test('the listing score is the minimum, so one weakness is not hidden', () {
      // Technical 9 and aesthetic 3 is a bad listing. A mean of 6 would pass.
      const r = QualityReport(
        aesthetic: 3.0,
        technical: 9.0,
        advice: 'framing',
        primaryIssue: QualityIssue.composition,
      );
      expect(r.listingScore, 3.0);
      expect(r.isGood, isFalse);
    });

    test('both scores above six is good', () {
      const r = QualityReport(
        aesthetic: 6.5,
        technical: 7.0,
        advice: null,
        primaryIssue: QualityIssue.none,
      );
      expect(r.isGood, isTrue);
    });

    test('metadata carries both scores and the advice', () {
      const r = QualityReport(
        aesthetic: 6.25,
        technical: 4.5,
        advice: 'Try Sharpen.',
        primaryIssue: QualityIssue.sharpness,
      );
      final m = r.toMetadata();
      expect(m['QualityAesthetic'], '6.25');
      expect(m['QualityTechnical'], '4.50');
      expect(m['QualitySummary'], 'Try Sharpen.');
    });
  });
}
