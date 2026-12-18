import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:productchat_studio/services/ai/portrait_engine.dart' as engine;

int matte(int a) => engine.matteFloor(a);

/// Builds the bytes the composite isolate takes.
Uint8List pngOf(img.Image image) => Uint8List.fromList(img.encodePng(image));

void main() {
  group('cut-out matte floor', () {
    test('alpha at or below the floor becomes fully clear', () {
      // Measured on a real 1050x1400 fixture: the multiclass mask parked the
      // whole background at exactly alpha 20 across 63% of the frame.
      for (final a in [0, 1, 12, 19, 20]) {
        expect(matte(a), 0, reason: 'a=$a');
      }
    });

    test('the subject interior is left alone', () {
      // The floor must not dim a correct matte. U2Netp plateaus at 254 and the
      // segmenter's subject sits at 254..255; both survive unchanged.
      expect(matte(254), 254);
      expect(matte(255), 255);
    });

    test('the feather band stays a ramp, not a step', () {
      final band = [25, 40, 80, 130, 180].map(matte).toList();

      expect(band.toSet().length, greaterThan(3),
          reason: 'a hard alpha edge on hair is the clearest sign of an '
              'automatic cut-out, so the band has to survive as a ramp');
      final sorted = List.of(band)..sort();
      expect(band, orderedEquals(sorted),
          reason: 'monotonic: stronger coverage must never come out weaker');
      expect(band.first, greaterThan(0),
          reason: 'a pixel above the floor is not background yet');
      expect(band.last, lessThan(255),
          reason: 'a pixel below the top of the band is not fully opaque yet');
    });

    test('the remap is one-to-one, so no coverage is lost', () {
      final seen = <int>{};
      for (var a = 21; a <= 255; a++) {
        expect(seen.add(matte(a)), isTrue, reason: 'a=$a collided');
      }
      expect(seen.length, 235);
      expect(matte(21), 1, reason: 'off-by-one at the floor seam');
    });
  });

  group('cut-out composite', () {
    test('a masked-out background cannot survive as a ghost', () {
      // The shipped defect: `person_cutout` returned RGB byte-identical to its
      // input with the background at alpha 20. Composited on a white page that
      // is a 13-level grey wash - the wall behind the subject stayed visible,
      // so the tool had not cut anything out. It reached every gate green
      // because "has an alpha channel" was never the question.
      const w = 64;
      const h = 64;
      final src = img.Image(width: w, height: h);
      for (var y = 0; y < h; y++) {
        for (var x = 0; x < w; x++) {
          src.setPixelRgb(x, y, 200, 150, 100);
        }
      }
      final mask = img.Image(width: w, height: h, numChannels: 1);
      for (var y = 0; y < h; y++) {
        for (var x = 0; x < w; x++) {
          final v = y < h ~/ 2 ? 20 : 254; // background / subject
          mask.setPixelRgb(x, y, v, 0, 0);
        }
      }

      final out = img.decodeImage(engine.compositeCutoutForTest(
        source: pngOf(src),
        mask: pngOf(mask),
      ))!;
      expect(out.numChannels, 4);

      var clear = 0;
      var opaque = 0;
      for (var y = 0; y < h; y++) {
        for (var x = 0; x < w; x++) {
          final a = out.getPixel(x, y).a.round();
          if (y < h ~/ 2) {
            expect(a, 0,
                reason: 'background pixel ($x,$y) survived at alpha $a');
            clear++;
          } else {
            expect(a, greaterThan(200),
                reason: 'subject pixel ($x,$y) came out at alpha $a');
            opaque++;
          }
        }
      }
      expect(clear, w * h ~/ 2);
      expect(opaque, w * h ~/ 2);
    });

    test('the composite never touches colour', () {
      // The seller's product pixels are the one thing a cut-out must not
      // change - only what is around them.
      const w = 8;
      const h = 8;
      final src = img.Image(width: w, height: h);
      final mask = img.Image(width: w, height: h, numChannels: 1);
      for (var y = 0; y < h; y++) {
        for (var x = 0; x < w; x++) {
          src.setPixelRgb(x, y, 17 * x, 31 * y, 200);
          mask.setPixelRgb(x, y, y < 4 ? 20 : 130, 0, 0);
        }
      }

      final out = img.decodeImage(engine.compositeCutoutForTest(
        source: pngOf(src),
        mask: pngOf(mask),
      ))!;

      for (var y = 0; y < h; y++) {
        for (var x = 0; x < w; x++) {
          final o = out.getPixel(x, y);
          expect(o.r.round(), 17 * x, reason: 'R at ($x,$y)');
          expect(o.g.round(), 31 * y, reason: 'G at ($x,$y)');
          expect(o.b.round(), 200, reason: 'B at ($x,$y)');
        }
      }
    });

    test('feathering keeps the floor at zero outside the subject', () {
      // The blur runs *after* the floor. If the order were reversed the blur
      // would smear the background back up off zero and reopen the ghost, so
      // this pins the sequence rather than just the arithmetic.
      const w = 96;
      const h = 96;
      final src = img.Image(width: w, height: h);
      final mask = img.Image(width: w, height: h, numChannels: 1);
      for (var y = 0; y < h; y++) {
        for (var x = 0; x < w; x++) {
          src.setPixelRgb(x, y, 90, 90, 90);
          final inside = x > 24 && x < 72 && y > 24 && y < 72;
          mask.setPixelRgb(x, y, inside ? 255 : 20, 0, 0);
        }
      }

      final out = img.decodeImage(engine.compositeCutoutForTest(
        source: pngOf(src),
        mask: pngOf(mask),
        radius: 4,
      ))!;

      // Corners are as far from the silhouette as the frame allows.
      for (final p in [(0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1)]) {
        expect(out.getPixel(p.$1, p.$2).a.round(), 0,
            reason: 'corner ${p.$1},${p.$2} lifted off zero by the feather');
      }
    });
  });
}
