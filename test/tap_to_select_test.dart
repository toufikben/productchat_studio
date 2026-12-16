import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:productchat_studio/models/edit_request.dart';
import 'package:productchat_studio/services/model_manager.dart';
import 'package:productchat_studio/services/operation_gate.dart';

/// Tap to select is the only operation whose input is a gesture, and that makes
/// two things worth pinning down: the operation has to be reachable and priced,
/// and the tap has to be converted into photo pixels rather than screen pixels.
///
/// The conversion is where this goes wrong quietly. A tap arrives in the local
/// box of a widget that shows the photo with `BoxFit.contain`, so the photo is
/// letterboxed inside it. Using the box coordinates directly - the obvious
/// implementation - puts the selection off by the letterbox inset, which on a
/// portrait photo in a square box can be a third of the height. The user taps
/// the bottle and a different object gets cut out, and nothing throws.
void main() {
  /// The same arithmetic the screen uses, isolated so it can be tested.
  Offset? toImagePixels(Offset local, Size box, Size image) {
    if (box.width <= 0 || box.height <= 0) return null;
    final scale = (box.width / image.width) < (box.height / image.height)
        ? box.width / image.width
        : box.height / image.height;
    final dx = (box.width - image.width * scale) / 2;
    final dy = (box.height - image.height * scale) / 2;

    final x = (local.dx - dx) / scale;
    final y = (local.dy - dy) / scale;
    if (x < 0 || y < 0 || x >= image.width || y >= image.height) return null;
    return Offset(x, y);
  }

  group('tap coordinate conversion', () {
    test('a square photo in a square box maps one to one, scaled', () {
      const box = Size(400, 400);
      const image = Size(1000, 1000);
      final out = toImagePixels(const Offset(200, 200), box, image);

      expect(out, isNotNull);
      // Centre maps to centre regardless of the scale factor.
      expect(out!.dx, closeTo(500, 0.5));
      expect(out.dy, closeTo(500, 0.5));
    });

    test('a portrait photo is letterboxed horizontally, not stretched', () {
      // 1000x2000 in a 400x400 box: the photo is drawn 200 wide and 400 tall,
      // so 100dp of empty space sits on each side. A tap at the box's centre is
      // still the photo's centre, but a tap 100dp in is the photo's left edge.
      const box = Size(400, 400);
      const image = Size(1000, 2000);

      final centre = toImagePixels(const Offset(200, 200), box, image);
      expect(centre!.dx, closeTo(500, 0.5));
      expect(centre.dy, closeTo(1000, 0.5));

      final leftEdge = toImagePixels(const Offset(100, 200), box, image);
      expect(leftEdge!.dx, closeTo(0, 0.5),
          reason: 'the photo starts at x=100, so that is its left edge');

      // A tap in the letterbox - outside the photo - must select nothing rather
      // than clamping to an edge and pretending the user pointed there.
      expect(toImagePixels(const Offset(50, 200), box, image), isNull);
      expect(toImagePixels(const Offset(350, 200), box, image), isNull);
    });

    test('a landscape photo is letterboxed vertically', () {
      const box = Size(400, 400);
      const image = Size(2000, 1000);

      final topEdge = toImagePixels(const Offset(200, 100), box, image);
      expect(topEdge!.dy, closeTo(0, 0.5));
      expect(topEdge.dx, closeTo(1000, 0.5));

      expect(toImagePixels(const Offset(200, 50), box, image), isNull);
    });

    test('the mapping is monotonic, so a tap never lands behind its neighbour',
        () {
      // A conversion with a sign error or a missing inset still maps the centre
      // correctly and still returns numbers in range. Monotonicity catches that:
      // moving right on screen must move right in the photo.
      const box = Size(400, 600);
      const image = Size(1200, 1600);

      var previous = -1.0;
      for (var px = 0.0; px <= 400; px += 20) {
        final out = toImagePixels(Offset(px, 300), box, image);
        if (out == null) continue;
        expect(out.dx, greaterThan(previous));
        previous = out.dx;
      }
    });
  });

  group('tap to select wiring', () {
    test('the operation exists and is priced', () {
      expect(EditOp.values, contains(EditOp.tapToSelect));

      // Priced above the single-pass operations: it runs two graphs.
      expect(OperationGate.costOf(EditOp.tapToSelect),
          greaterThan(OperationGate.costOf(EditOp.portraitCutout)));
    });

    test('its artifact is a multi-graph task bundle, not a plain tflite', () {
      final spec = ModelSpec.magicTouch;

      // The runtime field is the only place this is recorded, and it is what
      // explains why the channel is separate: a `.task` is a zip of two graphs.
      expect(spec.runtime, ModelRuntime.litertTask);
      expect(spec.fileName, endsWith('.task'));

      // And it must be the only one, because the bridge that compiles a single
      // file cannot open it.
      final taskBundles =
          ModelSpec.all.where((m) => m.runtime == ModelRuntime.litertTask);
      expect(taskBundles.length, 1,
          reason: 'a second .task bundle would need its own channel');
    });

    test(
        'the bridge feeds the image to the encoder and a canvas to the decoder',
        () {
      // This is the defect the first version of the bridge shipped with. Both
      // graphs take a `[1,768,768,3]` tensor, so it is natural to hand the photo
      // to both - but the decoder's first input is a *prompt canvas*, a black
      // image with the tap drawn into red, and the picture reaches it only
      // through the encoder's five feature maps.
      //
      // Feeding the photo into the prompt slot produces a mask over most of the
      // frame no matter where the user tapped, and nothing throws: the output is
      // a plausible-looking matte of the wrong thing. Reading the source is the
      // only check that catches it without a device.
      final source = File(
        'android/app/src/main/kotlin/com/productchat/aiphotostudio/native/'
        'MagicTouchChannel.kt',
      ).readAsStringSync();

      // The encoder stage must write the normalised image, not the canvas.
      final encoderWrite =
          source.indexOf('current.encoder.createInputBuffers()');
      expect(encoderWrite, greaterThan(0));
      final afterEncoder = source.substring(encoderWrite);
      final firstEncoderWrite =
          afterEncoder.indexOf('writeFloat(') + 'writeFloat('.length;
      expect(
        afterEncoder.substring(firstEncoderWrite, firstEncoderWrite + 20),
        contains('imageFloats'),
        reason: 'the encoder must see the photo',
      );

      // The decoder stage must write the canvas first, then the five maps.
      final decoderWrite =
          source.indexOf('current.decoder.createInputBuffers()');
      final afterDecoder = source.substring(decoderWrite);
      final firstDecoderWrite =
          afterDecoder.indexOf('writeFloat(') + 'writeFloat('.length;
      expect(
        afterDecoder.substring(firstDecoderWrite, firstDecoderWrite + 20),
        contains('promptFloats'),
        reason: 'the decoder takes the stroke canvas, not the photo',
      );

      // And the canvas must draw into red - that is the positive-stroke channel.
      expect(source, contains('strokeCanvas'));
      final canvas =
          source.substring(source.indexOf('private fun strokeCanvas'));
      expect(
        canvas.substring(0, canvas.indexOf('return out')),
        contains('out[(y * EDGE + x) * 3] = 1f'),
        reason: 'red is the positive-stroke channel',
      );
    });

    test('the feature it advertises is the feature it serves', () {
      // `tapToSelect` was advertised by this artifact from the start; the point
      // of the test is that the id did not drift away from the op name.
      expect(ModelSpec.magicTouch.featureIds, contains('tapToSelect'));
      expect(ModelSpec.forFeature('tapToSelect'), isNotEmpty);
    });
  });
}
