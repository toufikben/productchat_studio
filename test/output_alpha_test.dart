import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:productchat_studio/services/output_paths.dart';

/// Regression cover for the worst defect found on the phone (Dec 2026).
///
/// On a fresh install the app had 0 of 19 model packs. `removeBg` fell through
/// to the border heuristic, which wrote the photo back unchanged and reported
/// success: the canvas was byte-identical before and after, yet History logged
/// "Background removed", the Free quota went 27 -> 26 and the watermark was
/// stamped. The only check that existed, [alphaIsDegenerate], looks for an
/// *empty* matte and cannot see a matte that covers everything.
void main() {
  /// An image whose alpha is [opaqueRatio] opaque, the rest fully clear.
  img.Image matte(double opaqueRatio, {int size = 128}) {
    final image = img.Image(width: size, height: size, numChannels: 4);
    final opaqueRows = (size * opaqueRatio).round();
    for (var y = 0; y < size; y++) {
      final a = y < opaqueRows ? 255 : 0;
      for (var x = 0; x < size; x++) {
        image.setPixelRgba(x, y, 120, 140, 160, a);
      }
    }
    return image;
  }

  group('alphaIsUncut', () {
    test('flags a fully opaque image: the no-op that was billed', () {
      expect(alphaIsUncut(matte(1.0)), isTrue);
    });

    test('flags a real cut-out that kept more than 98% of the frame', () {
      expect(alphaIsUncut(matte(0.99)), isTrue);
    });

    test('accepts a real product cut-out', () {
      // A bottle on a wall: the subject occupies roughly a third of the frame.
      expect(alphaIsUncut(matte(0.34)), isFalse);
    });

    test('accepts a hairline subject', () {
      expect(alphaIsUncut(matte(0.02)), isFalse);
    });

    test('flags an image with no alpha channel at all', () {
      // Every caller is judging a cut-out. A result that cannot be transparent
      // separated nothing, which is exactly the border heuristic's output.
      final rgb = img.Image(width: 32, height: 32, numChannels: 3);
      img.fill(rgb, color: img.ColorRgb8(10, 20, 30));
      expect(alphaIsUncut(rgb), isTrue);
    });
  });

  group('alphaIsDegenerate', () {
    test('flags the all-transparent MODNet failure it was written for', () {
      expect(alphaIsDegenerate(matte(0.0)), isTrue);
    });

    test('does not flag a fully opaque result', () {
      // The two checks are mirrors; neither may cover the other's case, or the
      // gap between them is where a silent no-op survives.
      expect(alphaIsDegenerate(matte(1.0)), isFalse);
    });

    test('does not flag a normal cut-out', () {
      expect(alphaIsDegenerate(matte(0.34)), isFalse);
    });
  });

  test('a normal cut-out passes both checks', () {
    final cut = matte(0.34);
    expect(alphaIsDegenerate(cut), isFalse);
    expect(alphaIsUncut(cut), isFalse);
  });

  test('the exact border-heuristic output trips the guard', () {
    // Simulate what the fallback wrote: the input, re-encoded with an alpha
    // channel that is opaque everywhere.
    final echoed = matte(1.0);
    expect(alphaIsDegenerate(echoed) || alphaIsUncut(echoed), isTrue);
  });
}
