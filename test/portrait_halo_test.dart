import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:productchat_studio/services/ai/depth_engine.dart';

/// The portrait blur must not paint a glowing rim around the subject.
///
/// The shipped version blurred the whole photo and blended it by depth. The
/// blurred copy contained the subject's own bright edge smeared outward, so in
/// the falloff band around a bright subject on a dark background, the result
/// showed a halo brighter than the backdrop. That is the classic tell of a fake
/// bokeh, and it was invisible to tests because the blend lived inside a pixel
/// loop.
///
/// `DepthEngine.bokehComposite` is that blend extracted and fixed: it blurs a
/// background-only plate via normalised convolution, so subject pixels carry
/// zero weight and cannot bleed out. These tests pin that.
void main() {
  /// A dark field with a bright square in the middle: the worst case for a halo.
  ({img.Image source, Float32List keep}) brightSubjectOnDark() {
    const w = 64, h = 64;
    const lo = 22, hi = 42; // the subject square
    final src = img.Image(width: w, height: h, numChannels: 3);
    final keep = Float32List(w * h);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final inSubject = x >= lo && x < hi && y >= lo && y < hi;
        final v = inSubject ? 255 : 30;
        src.setPixelRgb(x, y, v, v, v);
        keep[y * w + x] = inSubject ? 1.0 : 0.0;
      }
    }
    return (source: src, keep: keep);
  }

  group('bokehComposite does not bleed the subject into the backdrop', () {
    test('the band just outside a bright subject stays dark', () {
      final f = brightSubjectOnDark();
      final out = DepthEngine.bokehComposite(f.source, f.keep, 14);

      // A pixel two columns outside the bright square, at its vertical centre.
      final rim = out.getPixel(45, 32).r.toDouble();
      final far = out.getPixel(2, 2).r.toDouble();

      // Without the fix (blur-the-whole-photo) the rim is pulled most of the
      // way toward 255 by the smeared subject; with it, the rim is essentially
      // the backdrop again.
      expect(rim, lessThan(70),
          reason: 'a glowing rim around the subject means the bright edge bled '
              'into the background (rim was $rim)');
      expect((rim - far).abs(), lessThan(25),
          reason: 'the band beside the subject ($rim) should match the far '
              'backdrop ($far), not lift toward the subject');
    });

    test('the subject itself stays sharp and bright', () {
      final f = brightSubjectOnDark();
      final out = DepthEngine.bokehComposite(f.source, f.keep, 14);
      expect(out.getPixel(32, 32).r.toDouble(), greaterThan(250),
          reason: 'keep=1 means the subject must be untouched');
      // A corner of the square, still inside keep=1.
      expect(out.getPixel(23, 23).r.toDouble(), greaterThan(250));
    });

    test('there is no dark halo either', () {
      final f = brightSubjectOnDark();
      final out = DepthEngine.bokehComposite(f.source, f.keep, 14);
      // The background must not be darkened toward black by the weight falling
      // to zero on one side of the silhouette: normalised convolution fills from
      // the surrounding backdrop.
      final rim = out.getPixel(45, 32).r.toDouble();
      expect(rim, greaterThan(20),
          reason:
              'a value near 0 would be a dark halo from dividing by a small '
              'weight without normalising');
    });
  });
}
