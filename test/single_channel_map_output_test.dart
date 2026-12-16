import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:productchat_studio/services/ai/depth_engine.dart';
import 'package:productchat_studio/services/ai/frame_engine.dart';
import 'package:productchat_studio/services/ai/litert_service.dart';

/// A single-channel map was being composited back onto the photo.
///
/// `LitertChannel.buildBitmap` writes a one-channel result in one of two shapes:
///
///   * `alpha` mode - value in the **alpha** channel, RGB forced to pure white;
///   * `gray`/`auto` - value in **RGB**, alpha forced to 255.
///
/// The caller then chose the output file with
///
///   `outC == 1 && alphaSuffix`               -> composite the matte onto the source
///   `restoreSize && size differs && outC==1` -> composite it too
///
/// The second branch was the bug. For depth and saliency the source is a photo
/// and the "matte" is a grey map whose alpha is 255, so `DST_IN` keeps every
/// pixel: the app received **the original photo**, at the right size, as a valid
/// PNG. Nothing errored.
///
/// Consequences, both silent:
///
///   * `DepthEngine` read the photo's red channel as depth, so portrait blur
///     blurred by brightness rather than by distance.
///   * `FrameEngine` read the same thing as saliency, and under `alpha` mode it
///     read RGB, which is white -> a perfectly uniform attention grid -> every
///     auto-frame request cropped to the centre.
///
/// A second, independent defect sat in the scaling: `gray` clamps raw values to
/// 0..1, but depth runs roughly 1.8..4.9 and saliency is unbounded logits, so
/// even a correctly-returned map collapsed to a single byte value.
void main() {
  final channel = File(
    'android/app/src/main/kotlin/com/productchat/aiphotostudio/native/LitertChannel.kt',
  );

  String bridge() {
    expect(channel.existsSync(), isTrue,
        reason: 'the LiteRT bridge was moved or renamed, so these assertions '
            'would be checking nothing');
    return channel.readAsStringSync();
  }

  group('the bridge does not composite a data map onto the photo', () {
    test('restoreSize scales a single-channel output instead of DST_IN', () {
      final src = bridge();

      // The exact regression: a single-channel output must never reach
      // `applyMatteToSource` through the resize branch.
      final scaling = RegExp(
        r'restoreSize\s*&&\s*\(?\s*produced\.width\s*!=\s*bmp\.width[\s\S]{0,160}?'
        r'Bitmap\.createScaledBitmap\(',
      );
      expect(scaling.hasMatch(src), isTrue,
          reason: 'the resize branch must scale the map, not composite it; '
              'compositing returns the untouched photo and nothing errors');

      // And the old shape must be gone: `outC == 1` inside the resize branch
      // selecting `applyMatteToSource`.
      final oldCompositing = RegExp(
        r'restoreSize\s*&&[^{]*\{\s*if\s*\(\s*outC\s*==\s*1\s*\)\s*\{\s*'
        r'applyMatteToSource',
      );
      expect(oldCompositing.hasMatch(src), isFalse,
          reason: 'a single-channel map is data; compositing it returns the '
              'source photo and the caller reads that as model output');
    });

    test('only alphaSuffix may route a one-channel result to the matte path',
        () {
      final src = bridge();
      // `applyMatteToSource` must be reachable from exactly one condition.
      final sites = RegExp(r'applyMatteToSource\(').allMatches(src).length;
      // One definition plus one call site.
      expect(sites, 2,
          reason: 'a second call site means some single-channel map is being '
              'composited again; found $sites occurrences in the file');
    });
  });

  group('an unbounded map is scaled, not clamped', () {
    test('gray does not claim to be safe for an unbounded map', () {
      final src = bridge();
      // "auto" is the grey rendering path as well; without this the min-max
      // normalisation would write a white image and the alpha byte would be
      // the value, which no Dart consumer reads.
      expect(
        RegExp(r'asGray\s*=\s*mode\s*==\s*"gray"\s*\|\|\s*mode\s*==\s*"auto"')
            .hasMatch(src),
        isTrue,
        reason: '`auto` must render into RGB or the scaled map is unreadable '
            'by a consumer that samples a colour channel',
      );
    });

    test('the two unbounded maps ask for different readings', () {
      // Both are outside 0..1, but only one of them has a meaningful zero.
      //
      // Measured: depth runs 1.808..4.903 - it is a regression output with no
      // decision boundary, so a 0..1 clamp blanks it and min-max is right.
      // UniSal emits logits -16.6..+2.8 from a binary cross-entropy loss, so its
      // zero *is* the 0.5 boundary: min-max puts the background at 0.59 and the
      // map reads as uniform, while sigmoid keeps it at 0.
      //
      // Getting this backwards is silent. `auto` on UniSal produced a 900x1200
      // -> 900x900 centre crop with the subject untouched; `logit` produced a
      // box on the subject. The graphs are pinned individually for that reason.
      expect(DepthEngine.graph.output, LitertOutput.auto,
          reason:
              'depth raw range is 1.8..4.9, so a 0..1 clamp blanks the map');
      expect(FrameEngine.graph.output, LitertOutput.logit,
          reason:
              'saliency is BCE logits: min-max leaves the background in the '
              'middle of the range and the crop never moves');
    });

    test('a map is never declared as a matte', () {
      // `alpha` puts the value in the alpha channel. Every consumer of either
      // graph samples a colour channel, so `alpha` reads a constant.
      expect(DepthEngine.graph.output, isNot(LitertOutput.alpha));
      expect(FrameEngine.graph.output, isNot(LitertOutput.alpha));
    });

    test('the graph keeps restoreSize so crop coordinates stay meaningful', () {
      // The map must come back on the photo's own geometry: `computeFrame`
      // works in source pixels, and depth is sampled at source coordinates.
      expect(FrameEngine.graph.restoreSize, isTrue);
      expect(DepthEngine.graph.restoreSize, isTrue);
    });
  });
}
