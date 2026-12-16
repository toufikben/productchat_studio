import 'package:flutter_test/flutter_test.dart';
import 'package:productchat_studio/services/ai/depth_engine.dart';

/// The portrait-blur curve sharpened the wrong thing.
///
/// It shipped as one inline expression: `t = (d - 0.60) / 0.44` on normalised
/// depth, smoothstepped into a `keep` factor. On paper that reads as a focus
/// band. In practice depth 1.0 is the *nearest* surface, so the sharpest point
/// landed on the single closest pixel - the table edge, the front of the hand -
/// while depth 0.82, which the comment called "the sharp plane", scored
/// `keep = 0.50`. The product the seller was photographing came out half
/// blurred and the irrelevant foreground came out sharp.
///
/// Nothing caught it because the arithmetic lived inside a pixel loop, where no
/// test could call it. These tests pin the extracted curve: where it is sharp,
/// which way `focusShift` moves it, and that it is monotonic.
void main() {
  group('keepAt keeps the subject and blurs behind it', () {
    test('the nearest surface is fully sharp', () {
      // Depth 1.0 is the closest pixel. Whatever is closest must survive:
      // blurring it would mean the operation blurs the thing in focus.
      expect(DepthEngine.keepAt(1.0, 0.18, 0.22), 1.0);
    });

    test('the product plane stays sharp, which is the bug that shipped', () {
      // Depth 0.82 was the documented sharp plane and scored 0.50 under the old
      // curve. It must be fully sharp.
      expect(DepthEngine.keepAt(0.82, 0.18, 0.22), 1.0,
          reason: 'the plane the doc comment calls sharp must actually be '
              'sharp, or the product comes out half blurred');
    });

    test('a distant backdrop is fully blurred', () {
      // Depth 0.0 is the far wall. It must be entirely the blurred copy.
      expect(DepthEngine.keepAt(0.0, 0.18, 0.22), 0.0);
    });

    test('there is a transition rather than a hard edge', () {
      // A hard cut-out edge is the tell of a fake bokeh app; a real lens falls
      // off. With the default plane at 0.55 and band 0.22 the falloff occupies
      // roughly depth 0.45 down to 0.23, so sampling inside it must be partial.
      const plane = DepthEngine.defaultFocusPlane;
      const band = 0.22;
      final inner = DepthEngine.keepAt(1.0 - (plane + band * 0.3), plane, band);
      expect(inner, greaterThan(0.0));
      expect(inner, lessThan(1.0));
    });

    test('keep never increases as depth recedes', () {
      // Monotonicity is what makes the result look like optics instead of a
      // threshold. Sampling the whole range catches an inverted comparison,
      // which is exactly the class of bug that shipped.
      var previous = DepthEngine.keepAt(1.0, 0.18, 0.22);
      for (var d = 1.0; d >= 0.0; d -= 0.01) {
        final v = DepthEngine.keepAt(d, 0.18, 0.22);
        expect(v, lessThanOrEqualTo(previous + 1e-9),
            reason: 'keep rose at depth $d, so the gradient runs backwards');
        previous = v;
      }
    });

    test('keep stays within 0 and 1 everywhere', () {
      for (var d = -0.2; d <= 1.2; d += 0.02) {
        final v = DepthEngine.keepAt(d, 0.18, 0.22);
        expect(v, inInclusiveRange(0.0, 1.0),
            reason: 'keep is out of range at depth $d');
      }
    });

    test('a zero band still produces a usable curve', () {
      // A slider at its minimum must not divide by zero or invert.
      expect(DepthEngine.keepAt(1.0, 0.3, 0.0), 1.0);
      expect(DepthEngine.keepAt(0.0, 0.3, 0.0), 0.0);
      expect(DepthEngine.keepAt(0.3, 0.3, 0.0), isNot(isNaN));
    });

    test('a missing depth map does not blur the photo', () {
      // A flat depth map gives span 1.0 in the caller and every pixel d = 0. A
      // photo with no depth information should come back blurred at the
      // backdrop end rather than half-processed - and nothing here may be NaN.
      final v = DepthEngine.keepAt(0.0, 0.18, 0.22);
      expect(v.isNaN, isFalse);
      expect(v, 0.0);
    });
  });

  group('the shipped curve matches what the operation promises', () {
    test('with the default plane, the product is sharp and the backdrop is not',
        () {
      // These depths are measured, not assumed. On a real product-on-a-table
      // photo the near table edge is the NEAREST thing (0.714), the product sits
      // at mid-depth (0.451), and the far wall is at 0.106. The earlier version
      // of this test claimed "the product is the nearest thing in frame", which
      // is false for exactly this shot - and the stale capture in
      // `docs/evidence/02_portrait_blur` is what that false premise produced.
      const plane = DepthEngine.defaultFocusPlane; // 0.55
      const band = 0.22;

      // Nearest surface: always sharp. The product at its measured depth sits
      // just inside the sharp side (behind = 0.549 <= 0.55) and must survive.
      expect(DepthEngine.keepAt(1.0, plane, band), 1.0);
      expect(DepthEngine.keepAt(0.451, plane, band), 1.0,
          reason: 'the measured product depth of 0.451 must stay sharp');

      // The far wall is gone.
      expect(DepthEngine.keepAt(0.106, plane, band), 0.0);

      // KNOWN FRAGILITY, pinned so it is visible rather than discovered on a
      // device: a product that sits lower than 0.35 falls into the falloff and
      // comes out partly blurred. If this ever needs fixing, anchor the focus
      // plane to the subject's own depth instead of to "nearest 55% of scene".
      final midProduct = DepthEngine.keepAt(0.30, plane, band);
      expect(midProduct, lessThan(1.0),
          reason: 'documents that mid-depth products are at the boundary');
      expect(midProduct, greaterThanOrEqualTo(0.0));
    });

    test('positive focus shift keeps more of the photo sharp', () {
      // The doc comment promises positive widens the sharp band. Counting sharp
      // pixels is the cheapest way to assert a direction that used to be
      // backwards.
      int sharpCount(double shift) {
        final plane = DepthEngine.focusPlane(shift);
        var n = 0;
        for (var d = 0.0; d <= 1.0; d += 0.01) {
          if (DepthEngine.keepAt(d, plane, 0.22) >= 0.99) n++;
        }
        return n;
      }

      final none = sharpCount(0.0);
      final more = sharpCount(0.3);
      final less = sharpCount(-0.15);

      expect(more, greaterThan(none),
          reason: 'positive focusShift must widen the sharp band');
      expect(less, lessThan(none),
          reason: 'negative focusShift must narrow the sharp band');
    });
  });
}
