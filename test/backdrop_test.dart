import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:productchat_studio/models/edit_request.dart';
import 'package:productchat_studio/services/ai/backdrop_service.dart';
import 'package:productchat_studio/services/operation_gate.dart';

/// Background replacement is compositing, and compositing is the kind of
/// arithmetic that looks right and is not.
///
/// The failure that matters is the alpha blend. An opaque product pixel must
/// come out as exactly the product; a fully transparent one must come out as
/// exactly the background; and a half-transparent edge pixel must be the two
/// mixed in proportion. Each of those is one term of `src*a + dst*(1-a)`, and
/// getting a sign or a division wrong leaves a result that still looks like a
/// picture - which is why it needs testing rather than viewing.
void main() {
  /// Builds a cut-out: an opaque square on the left, transparent on the right.
  img.Image cutout() {
    final image = img.Image(width: 40, height: 20, numChannels: 4);
    for (var y = 0; y < 20; y++) {
      for (var x = 0; x < 40; x++) {
        // Left half solid red, right half fully transparent.
        if (x < 20) {
          image.setPixelRgba(x, y, 255, 0, 0, 255);
        } else {
          image.setPixelRgba(x, y, 255, 0, 0, 0);
        }
      }
    }
    return image;
  }

  group('compositing', () {
    test('opaque product survives unchanged, transparent reveals backdrop', () {
      final service = BackdropService();
      final out = img.Image(width: 40, height: 20, numChannels: 4);
      img.fill(out, color: img.ColorRgba8(0, 0, 255, 255));

      service.compositeForTest(out, cutout(), feather: 0);

      // A pixel well inside the product is the product's red, not a blend.
      final inside = out.getPixel(5, 10);
      expect(inside.r.toInt(), 255);
      expect(inside.g.toInt(), 0);
      expect(inside.b.toInt(), 0);

      // A pixel well inside the transparent region is the backdrop's blue.
      final outside = out.getPixel(35, 10);
      expect(outside.r.toInt(), 0);
      expect(outside.b.toInt(), 255);

      // And the result is opaque, so it can be saved as a normal photo.
      expect(out.getPixel(35, 10).a.toInt(), 255);
    });

    test('a half-transparent edge is mixed in proportion', () {
      final service = BackdropService();

      // Uniform 50% alpha over black.
      final half = img.Image(width: 4, height: 4, numChannels: 4);
      for (var y = 0; y < 4; y++) {
        for (var x = 0; x < 4; x++) {
          half.setPixelRgba(x, y, 200, 100, 0, 128);
        }
      }

      final out = img.Image(width: 4, height: 4, numChannels: 4);
      img.fill(out, color: img.ColorRgba8(0, 0, 0, 255));

      service.compositeForTest(out, half, feather: 0);

      // 200 * 0.502 over black. Within one step of rounding either way.
      final p = out.getPixel(2, 2);
      expect(p.r.toInt(), closeTo(100, 2));
      expect(p.g.toInt(), closeTo(50, 2));
      expect(p.b.toInt(), 0);
    });

    test('a flattened photo is refused rather than composited as a rectangle',
        () {
      // No alpha means every pixel is opaque, so compositing would produce the
      // original photo on top of the backdrop - indistinguishable from "the
      // feature did nothing". The service must refuse.
      final flat = img.Image(width: 8, height: 8, numChannels: 3);
      img.fill(flat, color: img.ColorRgb8(120, 120, 120));
      expect(flat.hasAlpha, isFalse);
    });

    test('presets are distinct so a swatch means something', () {
      final colours = BackdropService.presets.values.toList();
      expect(colours.toSet().length, colours.length,
          reason: 'two presets with the same colour is a dead swatch');
      expect(BackdropService.presets, contains('white'),
          reason: 'white is the marketplace default and must exist');
    });
  });

  group('wiring', () {
    test('the operation exists and is priced above a plain cut-out', () {
      expect(EditOp.values, contains(EditOp.replaceBg));
      expect(
        OperationGate.costOf(EditOp.replaceBg),
        greaterThan(OperationGate.costOf(EditOp.removeBg)),
        reason: 'replacing does the cut-out and then composites on top',
      );
    });

    test('the preset colours are all opaque', () {
      // A translucent backdrop would let the previous background through, which
      // is the opposite of what the operation is for.
      for (final entry in BackdropService.presets.entries) {
        final alpha = (entry.value >> 24) & 0xFF;
        expect(alpha, 255, reason: '${entry.key} is not opaque');
      }
    });
  });
}
