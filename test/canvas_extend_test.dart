import 'package:flutter_test/flutter_test.dart';
import 'package:productchat_studio/services/ai/canvas_extend_service.dart';

/// Canvas extension is mostly geometry, and the geometry is where a photo editor
/// usually gets it wrong: an off-centre offset leaves the product against one
/// edge, and an inverted comparison adds height where it meant to add width.
///
/// The model's half - painting a plausible margin - cannot be tested here; it
/// needs the graph. Everything the model is told, though, is decided by
/// `planCanvas`, so that is what these tests pin.
void main() {
  group('planCanvas adds canvas on the axis that is short', () {
    test('a tall photo extended to square gains width, not height', () {
      // 800x1600 is 0.5 aspect; a square needs 1600x1600. The photo must keep
      // its full height and gain 400px on each side.
      final plan = CanvasExtendService.planCanvas(800, 1600, 1.0);

      expect(plan.canvasWidth, 1600);
      expect(plan.canvasHeight, 1600);
      expect(plan.offsetX, 400);
      expect(plan.offsetY, 0,
          reason: 'the photo already fills the height, so adding vertical '
              'offset would shove it out of the middle');
      expect(plan.isNoop, isFalse);
    });

    test('a wide photo extended to square gains height, not width', () {
      final plan = CanvasExtendService.planCanvas(1600, 800, 1.0);

      expect(plan.canvasWidth, 1600);
      expect(plan.canvasHeight, 1600);
      expect(plan.offsetX, 0);
      expect(plan.offsetY, 400);
    });

    test('the photo stays centred', () {
      // The failure this guards against is drifting to one edge: the offcuts on
      // both sides must be equal, or the product looks pushed aside.
      for (final (w, h, aspect) in [
        (800, 1600, 1.0),
        (1600, 800, 1.0),
        (1000, 1000, 9 / 16),
        (1000, 1000, 16 / 9),
      ]) {
        final plan = CanvasExtendService.planCanvas(w, h, aspect);

        expect(plan.offsetX * 2 + w, plan.canvasWidth,
            reason: 'horizontal margins are unequal for ${w}x$h -> $aspect');
        expect(plan.offsetY * 2 + h, plan.canvasHeight,
            reason: 'vertical margins are unequal for ${w}x$h -> $aspect');
      }
    });

    test('the requested aspect is met to within a pixel', () {
      // Rounding is unavoidable, but it must not accumulate: a 4:5 request that
      // comes back 0.799 is fine, one that comes back 0.75 is a different shape.
      for (final aspect in [
        1.0,
        0.8,
        9 / 16,
        16 / 9,
        3 / 4,
        2 / 3,
      ]) {
        for (final (w, h) in [(1200, 1600), (1600, 900), (900, 1600)]) {
          final plan = CanvasExtendService.planCanvas(w, h, aspect);
          final actual = plan.canvasWidth / plan.canvasHeight;

          expect((actual - aspect).abs() / aspect, lessThan(0.005),
              reason: 'requested $aspect on ${w}x$h, got $actual '
                  '(${plan.canvasWidth}x${plan.canvasHeight})');
        }
      }
    });

    test('canvas never shrinks below the photo', () {
      // Every target must be reached by adding, never by cropping. A plan whose
      // canvas is smaller than the photo in either axis would silently drop
      // pixels, which is the thing this operation exists to avoid.
      for (final aspect in [0.1, 0.5, 1.0, 2.0, 10.0]) {
        final plan = CanvasExtendService.planCanvas(1000, 700, aspect);

        expect(plan.canvasWidth, greaterThanOrEqualTo(1000),
            reason: 'aspect $aspect would have cropped the width');
        expect(plan.canvasHeight, greaterThanOrEqualTo(700),
            reason: 'aspect $aspect would have cropped the height');
      }
    });

    test('a photo that already has the shape is a no-op', () {
      final plan = CanvasExtendService.planCanvas(1000, 1000, 1.0);
      expect(plan.isNoop, isTrue);
      expect(plan.offsetX, 0);
      expect(plan.offsetY, 0);
    });

    test('within one percent counts as the same shape', () {
      // 1005x1000 is 1.005. Padding four pixels to make it exactly square would
      // resample the whole photo to add two pixels of generated border - a
      // worse image for no gain.
      final plan = CanvasExtendService.planCanvas(1005, 1000, 1.0);
      expect(plan.isNoop, isTrue,
          reason: 'a 0.5% mismatch is not worth regenerating a photo for');
    });

    test('a real mismatch is not treated as a no-op', () {
      final plan = CanvasExtendService.planCanvas(1040, 1000, 1.0);
      expect(plan.isNoop, isFalse,
          reason: '4% off is visible as a non-square listing image');
    });
  });

  group('addedShare reports how much is generated', () {
    test('extending a square to 9:16 is mostly generated', () {
      // 1000x1000 -> 16:9 needs 1778x1000: the original is 56% of the width, so
      // nearly half the result is model output. A seller should see that.
      final plan = CanvasExtendService.planCanvas(1000, 1000, 16 / 9);
      expect(plan.addedShare, greaterThan(0.4));
      expect(plan.addedShare, lessThan(0.6));
    });

    test('a small correction adds little', () {
      final plan = CanvasExtendService.planCanvas(1000, 1000, 1.1);
      expect(plan.addedShare, lessThan(0.15));
    });

    test('a no-op adds nothing', () {
      final plan = CanvasExtendService.planCanvas(1000, 1000, 1.0);
      expect(plan.addedShare, 0);
    });
  });
}
