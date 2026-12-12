import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:productchat_studio/services/ai/white_balance_engine.dart';

/// A neutral grey scene rendered under a light of the given colour.
///
/// This is the situation the feature exists for: the objects in frame are grey
/// or white, the light is not. A correct estimator recovers gains that undo the
/// light and leaves the grey grey again.
img.Image _greyUnder(int r, int g, int b, {int size = 64}) {
  final image = img.Image(width: size, height: size, numChannels: 3);
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      // A gradient so the frame has both shadows and highlights, not a flat
      // patch that would make the white-patch estimator trivially equal to the
      // grey-world one.
      final t = y / (size - 1);
      image.setPixelRgb(x, y, (r * (0.35 + 0.65 * t)).round(),
          (g * (0.35 + 0.65 * t)).round(), (b * (0.35 + 0.65 * t)).round());
    }
  }
  return image;
}

/// A frame of one saturated colour, with no neutral reference anywhere.
img.Image _saturated(int r, int g, int b, {int size = 48}) {
  final image = img.Image(width: size, height: size, numChannels: 3);
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      final t = 0.7 + 0.3 * (y / (size - 1));
      image.setPixelRgb(
          x, y, (r * t).round(), (g * t).round(), (b * t).round());
    }
  }
  return image;
}

/// The gap between a frame's brightest and dimmest channel means.
double _spread(img.Image image) {
  final sums = [0.0, 0.0, 0.0];
  for (var y = 0; y < image.height; y++) {
    for (var x = 0; x < image.width; x++) {
      final p = image.getPixel(x, y);
      sums[0] += p.r;
      sums[1] += p.g;
      sums[2] += p.b;
    }
  }
  final n = image.width * image.height;
  final means = sums.map((s) => s / n).toList();
  return means.reduce(math.max) - means.reduce(math.min);
}

void main() {
  final engine = WhiteBalanceEngine();

  group('a cast is measured and named', () {
    test('a warm cast reads as positive warmth', () {
      // An incandescent bulb: red high, blue low. The average is close to
      // neutral in luminance but clearly yellow.
      final photo = _greyUnder(215, 178, 120);
      final c = engine.analyse(photo);

      expect(c.warmth, greaterThan(5),
          reason: 'a warm bulb must read as a warm cast, not as no cast');
      expect(c.confidence, greaterThan(0.2));
      expect(c.shouldApply, isTrue);
    });

    test('a cold cast reads as negative warmth', () {
      // Shade or a blue LED: blue above red.
      final photo = _greyUnder(120, 170, 225);
      final c = engine.analyse(photo);

      expect(c.warmth, lessThan(-5),
          reason:
              'a cold light must read as a cold cast with the opposite sign');
      expect(c.shouldApply, isTrue);
    });

    test('the correction cools a warm photo', () {
      final photo = _greyUnder(215, 178, 120);
      final c = engine.analyse(photo);

      // A yellow cast is too much red and too little blue, so the fix lowers
      // red relative to blue.
      expect(c.redGain, lessThan(c.blueGain),
          reason: 'correcting a warm cast must raise blue more than red');
    });

    test('the correction warms a cold photo', () {
      final photo = _greyUnder(120, 170, 225);
      final c = engine.analyse(photo);

      expect(c.redGain, greaterThan(c.blueGain));
    });

    test('applying the correction brings the scene back towards neutral', () {
      final photo = _greyUnder(215, 178, 120);
      final fixed = engine.applyCorrection(photo, engine.analyse(photo));

      // Mean of each channel after correction, over the same gradient.
      final sums = [0.0, 0.0, 0.0];
      for (var y = 0; y < fixed.height; y++) {
        for (var x = 0; x < fixed.width; x++) {
          final p = fixed.getPixel(x, y);
          sums[0] += p.r;
          sums[1] += p.g;
          sums[2] += p.b;
        }
      }
      final n = fixed.width * fixed.height;
      final means = sums.map((s) => s / n).toList();

      // The spread must SHRINK, not vanish. The correction is deliberately
      // partial - it is capped in stops, damped by the confidence of two
      // disagreeing estimators, and limited when the brightest patch could be a
      // coloured subject. Demanding a perfectly neutral result would also be
      // demanding that a correct orange product be turned grey.
      final before = _spread(photo);
      final after = means.reduce(math.max) - means.reduce(math.min);
      expect(after, lessThan(before * 0.6),
          reason: 'a warm cast must be substantially reduced, '
              'spread was $before became $after (means $means)');
      expect(after, lessThan(before),
          reason: 'the correction must not widen the cast it was given');
    });
  });

  group('a frame with no neutral reference is left alone', () {
    test('a frame of one saturated colour is not corrected to grey', () {
      // A red dress filling the frame. Grey world would turn it grey and then
      // push the background blue. Both estimators AGREE here - a uniform red
      // frame has the same red/blue ratio however you measure it - so confidence
      // alone cannot catch this. What catches it is asking whether the brightest
      // patch could be a white surface at all: at 84% saturation it cannot.
      final photo = _saturated(220, 40, 35);
      final c = engine.analyse(photo);

      // The gains must stay near unity. This is the measure that matters: the
      // correction is what destroys a product's colour, so it is the correction
      // that is checked, not the confidence that produced it.
      for (final gain in [c.redGain, c.greenGain, c.blueGain]) {
        expect((gain - 1).abs(), lessThan(0.06),
            reason: 'a saturated product must not be colour-corrected; '
                'gains were r=${c.redGain} g=${c.greenGain} b=${c.blueGain}');
      }

      final fixed = engine.applyCorrection(photo, c);
      final before = photo.getPixel(photo.width ~/ 2, photo.height ~/ 2);
      final after = fixed.getPixel(fixed.width ~/ 2, fixed.height ~/ 2);

      // The item must still be recognisably red: red well above blue.
      expect(after.r, greaterThan(after.b + 40),
          reason: 'a red product must survive correction as red, '
              'was rgb(${before.r},${before.g},${before.b}) '
              'became rgb(${after.r},${after.g},${after.b})');
    });

    test('a neutral photo reports nothing to do', () {
      final photo = _greyUnder(180, 180, 180);
      final c = engine.analyse(photo);

      expect(c.shouldApply, isFalse,
          reason: 'an already-neutral photo must not be charged an operation');
    });

    test('a pure black frame is not corrected into noise', () {
      final photo = img.Image(width: 32, height: 32, numChannels: 3);
      final c = engine.analyse(photo);

      expect(c.confidence, 0);
      expect(c.shouldApply, isFalse);
    });
  });

  group('the correction is bounded', () {
    test('no channel gain exceeds the stop ceiling', () {
      // An extreme cast, deeper than any real light.
      final photo = _greyUnder(250, 30, 20);
      final c = engine.analyse(photo);
      final limit = math.pow(2, WhiteBalanceEngine.maxGainStops).toDouble();

      for (final gain in [c.redGain, c.greenGain, c.blueGain]) {
        expect(gain, greaterThanOrEqualTo(1 / limit - 1e-9));
        expect(gain, lessThanOrEqualTo(limit + 1e-9));
      }
    });

    test('alpha survives correction on a cut-out', () {
      final photo = img.Image(width: 32, height: 32, numChannels: 4);
      for (var y = 0; y < 32; y++) {
        for (var x = 0; x < 32; x++) {
          // Left half opaque warm grey, right half fully transparent.
          final a = x < 16 ? 255 : 0;
          photo.setPixelRgba(x, y, 200, 170, 120, a);
        }
      }

      final c = engine.analyse(photo);
      final fixed = engine.applyCorrection(photo, c);

      expect(fixed.getPixel(0, 16).a, 255);
      expect(fixed.getPixel(31, 16).a, 0,
          reason: 'a transparent region must stay transparent; '
              'losing alpha turns a cut-out into a rectangle');
    });
  });
}
