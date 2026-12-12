import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:productchat_studio/services/ai/frame_engine.dart';

/// Tests for the crop decision, which is the whole feature.
///
/// The model produces a heatmap; everything that turns that into a rectangle can
/// be wrong without a phone, and a wrong rectangle is destructive: it crops the
/// product out of its own photo.

typedef Attn = ({List<double> grid, int width, int height});

/// A [w]x[h] grid with attention only inside the given box.
Attn peakAt(int w, int h, int x0, int y0, int x1, int y1) {
  final g = List<double>.filled(w * h, 0);
  for (var y = y0; y < y1; y++) {
    for (var x = x0; x < x1; x++) {
      g[y * w + x] = 1.0;
    }
  }
  return (grid: g, width: w, height: h);
}

void main() {
  group('computeFrame', () {
    test('an object in the lower left is framed there, not in the centre', () {
      // The standard untrained-seller snapshot: product in the corner, empty
      // table everywhere else. A centre crop cuts it off.
      final attn = peakAt(64, 64, 4, 44, 20, 60);
      final r = FrameEngine.computeFrame(
        attention: attn,
        imageWidth: 1200,
        imageHeight: 1200,
        attentionShare: 0.9,
      );
      expect(r, isNotNull);
      // Centre of the crop must be in the lower-left quadrant.
      final cx = r!.x + r.width / 2;
      final cy = r.y + r.height / 2;
      expect(cx, lessThan(600));
      expect(cy, greaterThan(600));
    });

    test('the crop contains the whole salient object', () {
      final attn = peakAt(64, 64, 20, 20, 40, 40);
      final r = FrameEngine.computeFrame(
        attention: attn,
        imageWidth: 640,
        imageHeight: 640,
        attentionShare: 0.9,
      );
      expect(r, isNotNull);
      // Map cell 20..40 of 64 is source 200..400 of 640. Allow the aspect
      // expansion, but the core must be inside.
      expect(r!.x, lessThanOrEqualTo(200));
      expect(r.y, lessThanOrEqualTo(200));
      expect(r.right, greaterThanOrEqualTo(400));
      expect(r.bottom, greaterThanOrEqualTo(400));
    });

    test('attention spread over everything yields the whole frame', () {
      final g = List<double>.filled(32 * 32, 1.0);
      final r = FrameEngine.computeFrame(
        attention: (grid: g, width: 32, height: 32),
        imageWidth: 800,
        imageHeight: 600,
      );
      expect(r, isNotNull);
      expect(r!.x, 0);
      expect(r.y, 0);
      expect(r.width, 800);
      expect(r.height, 600);
    });

    test('a square target on a wide photo produces a square crop', () {
      final attn = peakAt(64, 64, 20, 20, 40, 40);
      final r = FrameEngine.computeFrame(
        attention: attn,
        imageWidth: 1600,
        imageHeight: 800,
        targetAspect: 1.0,
      );
      expect(r, isNotNull);
      expect(r!.width, closeTo(r.height, 1));
    });

    test('a 4:3 target produces a 4:3 crop', () {
      final attn = peakAt(64, 64, 24, 24, 40, 40);
      final r = FrameEngine.computeFrame(
        attention: attn,
        imageWidth: 1200,
        imageHeight: 1200,
        targetAspect: 4 / 3,
      );
      expect(r, isNotNull);
      expect(r!.width / r.height, closeTo(4 / 3, 0.02));
    });

    test('the crop never leaves the photo', () {
      // Attention in the extreme corner plus a wide aspect: the expansion has
      // to be clamped by moving the box, not by shrinking it or overflowing.
      for (final corner in [
        [0, 0, 8, 8],
        [56, 0, 64, 8],
        [0, 56, 8, 64],
        [56, 56, 64, 64],
      ]) {
        final attn = peakAt(64, 64, corner[0], corner[1], corner[2], corner[3]);
        final r = FrameEngine.computeFrame(
          attention: attn,
          imageWidth: 1000,
          imageHeight: 700,
          targetAspect: 16 / 9,
        );
        expect(r, isNotNull, reason: '$corner');
        expect(r!.x, greaterThanOrEqualTo(0), reason: '$corner');
        expect(r.y, greaterThanOrEqualTo(0), reason: '$corner');
        expect(r.right, lessThanOrEqualTo(1000), reason: '$corner');
        expect(r.bottom, lessThanOrEqualTo(700), reason: '$corner');
        expect(r.width, greaterThan(0));
        expect(r.height, greaterThan(0));
      }
    });

    test('a crop larger than the photo shrinks to the photo', () {
      // A tiny source with a wide target: the requested aspect cannot be met
      // and fitting inside wins, because a rejected dimension is worse.
      final attn = peakAt(16, 16, 0, 0, 16, 16);
      final r = FrameEngine.computeFrame(
        attention: attn,
        imageWidth: 40,
        imageHeight: 40,
        targetAspect: 16 / 9,
      );
      expect(r, isNotNull);
      expect(r!.width, lessThanOrEqualTo(40));
      expect(r.height, lessThanOrEqualTo(40));
    });

    test('two separate objects are framed together, not between them', () {
      // This is the case a centroid gets wrong: the mean of two peaks lands in
      // the empty gap. A span-based box has to cover both.
      final g = List<double>.filled(64 * 64, 0);
      for (var y = 20; y < 28; y++) {
        for (var x = 8; x < 16; x++) {
          g[y * 64 + x] = 1.0;
        }
        for (var x = 48; x < 56; x++) {
          g[y * 64 + x] = 1.0;
        }
      }
      final r = FrameEngine.computeFrame(
        attention: (grid: g, width: 64, height: 64),
        imageWidth: 640,
        imageHeight: 640,
        attentionShare: 0.98,
      );
      expect(r, isNotNull);
      // Both objects are at x 80..160 and 480..560 in source pixels.
      expect(r!.x, lessThanOrEqualTo(80));
      expect(r.right, greaterThanOrEqualTo(560));
    });

    test('an all-zero map is refused rather than cropping arbitrarily', () {
      final g = List<double>.filled(32 * 32, 0.0);
      final r = FrameEngine.computeFrame(
        attention: (grid: g, width: 32, height: 32),
        imageWidth: 100,
        imageHeight: 100,
      );
      expect(r, isNull);
    });

    test('degenerate inputs are refused', () {
      final attn = peakAt(8, 8, 1, 1, 4, 4);
      expect(
        FrameEngine.computeFrame(
            attention: attn, imageWidth: 0, imageHeight: 100),
        isNull,
      );
      expect(
        FrameEngine.computeFrame(
            attention: attn, imageWidth: 100, imageHeight: 0),
        isNull,
      );
      expect(
        FrameEngine.computeFrame(
            attention: attn,
            imageWidth: 100,
            imageHeight: 100,
            attentionShare: 0),
        isNull,
      );
      expect(
        FrameEngine.computeFrame(
            attention: attn,
            imageWidth: 100,
            imageHeight: 100,
            attentionShare: 1.5),
        isNull,
      );
      expect(
        FrameEngine.computeFrame(
            attention: attn,
            imageWidth: 100,
            imageHeight: 100,
            targetAspect: 0),
        isNull,
      );
    });
  });

  group('the reading decides the crop (measured regression)', () {
    // The graph localises the subject perfectly and the geometry is sound; the
    // only thing that can be wrong is how the raw floats become a grid. On the
    // device it *was* wrong: UniSal's logits were min-max stretched, the empty
    // background came back mid-range instead of ~0, and the crop stayed in the
    // centre while the subject sat untouched in the corner.
    //
    // The fixture is deliberately *not* a hand-drawn box. A binary box does not
    // reproduce the failure - min-max scaling of a two-valued map still leaves a
    // sharp peak and the box comes out correct - which is exactly why this bug
    // survived the existing tests. UniSal emits a smooth field whose background
    // is already positive: measured median -5.17 with 91% of pixels below the
    // 0.5 decision boundary. It is that broad positive background that min-max
    // promotes into competing mass.
    //
    // So the fixture is a gaussian subject on a low-frequency background, tuned
    // to the measured extrema. Measured on it: min-max leaves the background at
    // 0.17..0.21 of the peak, sigmoid at 0.007.

    const size = 256;
    const subjectX = 70.0;
    const subjectY = 52.0;
    const subjectSigmaX = 30.0;
    const subjectSigmaY = 26.0;
    const subjectAmp = 18.0;

    /// The raw logits, shaped like the measured UniSal output.
    final logits = List<double>.generate(size * size, (i) {
      final x = (i % size).toDouble();
      final y = (i ~/ size).toDouble();
      final subject = subjectAmp *
          math.exp(-(math.pow((x - subjectX) / subjectSigmaX, 2) +
                  math.pow((y - subjectY) / subjectSigmaY, 2)) /
              2);
      final background =
          -5.56 - 3.0 * (0.6 * math.cos(y / 70.0) + 0.4 * math.cos(x / 95.0));
      return background + subject;
    });

    /// Exactly what `_attentionGrid` does once a value has been rendered to 0..1:
    /// normalise by the max, square, renormalise. Kept in the test so the
    /// assertion is about the *rendered* values rather than a helper's internals.
    Attn attentionFrom(List<double> rendered) {
      final g = List<double>.filled(size * size, 0);
      var max = 0.0;
      for (var i = 0; i < rendered.length; i++) {
        if (rendered[i] > max) max = rendered[i];
      }
      if (max <= 0) return (grid: g, width: size, height: size);
      var total = 0.0;
      for (var i = 0; i < rendered.length; i++) {
        final v = rendered[i] / max;
        g[i] = v * v;
        total += g[i];
      }
      for (var i = 0; i < g.length; i++) {
        g[i] /= total;
      }
      return (grid: g, width: size, height: size);
    }

    /// min-max, i.e. `LitertOutput.auto` - the wrong reading for a BCE map.
    final minMax = () {
      final lo = logits.reduce((a, b) => a < b ? a : b);
      final hi = logits.reduce((a, b) => a > b ? a : b);
      return attentionFrom([for (final v in logits) (v - lo) / (hi - lo)]);
    }();

    /// sigmoid, i.e. `LitertOutput.logit` - the correct reading.
    final sigmoid = attentionFrom([
      for (final v in logits)
        1.0 / (1.0 + math.exp(-(v < -20 ? -20.0 : (v > 20 ? 20.0 : v)))),
    ]);

    test('min-max promotes the background and the crop swallows the frame', () {
      final r = FrameEngine.computeFrame(
        attention: minMax,
        imageWidth: 900,
        imageHeight: 1200,
        attentionShare: 0.80,
      );
      expect(r, isNotNull);
      // Measured on this field: 899x900 of a 900x1200 photo - the whole frame,
      // give or take the aspect clamp. On the device the same failure surfaced
      // as a 900x900 centre crop for the same reason.
      expect(r!.width, greaterThan(800),
          reason:
              'min-max stretched a positive background into competing mass');
      expect(r.height, greaterThan(800),
          reason: 'the box covers the photo, so the subject is not framed');
    });

    test('the sigmoid reads the background as background and crops tight', () {
      final r = FrameEngine.computeFrame(
        attention: sigmoid,
        imageWidth: 900,
        imageHeight: 1200,
        attentionShare: 0.80,
      );
      expect(r, isNotNull);
      // Measured: x=120 y=98 264x309, around a subject centred at (246, 244).
      expect(r!.width, lessThan(500), reason: 'the box must be on the subject');
      expect(r.height, lessThan(500));
      final cx = r.x + r.width / 2;
      final cy = r.y + r.height / 2;
      expect(cx, closeTo(246, 90), reason: 'subject centre x');
      expect(cy, closeTo(244, 90), reason: 'subject centre y');
    });

    test('the two readings disagree, which is the whole point', () {
      final a = FrameEngine.computeFrame(
          attention: minMax,
          imageWidth: 900,
          imageHeight: 1200,
          attentionShare: 0.80);
      final b = FrameEngine.computeFrame(
          attention: sigmoid,
          imageWidth: 900,
          imageHeight: 1200,
          attentionShare: 0.80);
      expect(a, isNotNull);
      expect(b, isNotNull);
      expect(b!.width * 1.5, lessThan(a!.width),
          reason: 'if these agreed the test would prove nothing about the '
              'reading, because a flat map and a peaked one would be '
              'indistinguishable');
    });
  });

  group('graph contract', () {
    test('declares ImageNet-normalised 256 NCHW input and a mask output', () {
      expect(FrameEngine.graph.inputShape, [1, 3, 256, 256]);
      expect(FrameEngine.graph.inputLayout, 'nchw');
      expect(FrameEngine.graph.inputMean, [0.485, 0.456, 0.406]);
      expect(FrameEngine.graph.outputShape, [1, 1, 256, 256]);
    });
  });

  group('FrameRect', () {
    test('area share is relative to the photo', () {
      const r = FrameRect(0, 0, 50, 50);
      expect(r.areaShare(100, 100), closeTo(0.25, 1e-9));
      expect(r.areaShare(0, 100), 0);
    });

    test('right and bottom are exclusive edges', () {
      const r = FrameRect(10, 20, 30, 40);
      expect(r.right, 40);
      expect(r.bottom, 60);
    });
  });
}
