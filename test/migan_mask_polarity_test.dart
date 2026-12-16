import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// MI-GAN's mask polarity is the opposite of the app's, and nothing said so.
///
/// Measured on the real graph (onnxruntime, `migan.onnx`, 512x512, a textured
/// test image): a fully white mask returns the input unchanged - 0.0 of 255
/// changed - while a fully black mask repaints the whole frame, 74.6 changed.
/// So the model reads white as KEEP and black as PAINT.
///
/// Every mask producer in this app uses the other reading. The mask painter
/// brushes white strokes on black, and the OCR eraser fills text boxes white on
/// a black mask. Both mean "this is the hole". Passing either straight to the
/// graph asked it to keep the hole and repaint everything else: `inpaint`
/// returned the subject untouched and replaced the surrounding photo, and
/// "remove text" erased the label and kept the text.
///
/// The inversion therefore has to happen exactly once, at the boundary where a
/// mask becomes the model's tensor. These tests pin that boundary so the
/// inversion cannot be lost, doubled, or moved.
void main() {
  final channel = File(
    'android/app/src/main/kotlin/com/productchat/aiphotostudio/native/MIGanChannel.kt',
  );

  String read() {
    expect(channel.existsSync(), isTrue,
        reason: 'the MI-GAN bridge was moved or renamed, so these assertions '
            'would be checking nothing');
    return channel.readAsStringSync();
  }

  test('the bridge inverts the mask before it reaches the graph', () {
    final src = read();

    // The inversion is a polarity swap at the binary threshold: a bright pixel
    // in the app's mask (the hole) must arrive as 0, and everything else as 255.
    //
    // Matched with `\s*` throughout rather than by exact layout: a Kotlin
    // formatter is free to put the brace on the next line, and a test that
    // breaks on whitespace would fail for the one reason that means nothing.
    final inverted = RegExp(
            r'gray\s*>=\s*128\s*\)\s*\{\s*0\s*\.\s*toByte\(\)\s*\}\s*else\s*\{\s*255\s*\.\s*toByte\(\)')
        .hasMatch(src);

    expect(inverted, isTrue,
        reason: 'the mask buffer does not invert. MI-GAN keeps white and '
            'paints black, so without this every erase operation works on '
            'everything except the part the user selected');
  });

  test('the pattern the old, broken code used is gone', () {
    final src = read();

    // The un-inverted form is `gray >= 128 -> 255`. Its presence means the
    // original bug is back, regardless of whether an inverted branch also
    // exists somewhere.
    final broken = RegExp(
            r'gray\s*>=\s*128\s*\)\s*\{\s*255\s*\.\s*toByte\(\)\s*\}\s*else\s*\{\s*0\s*\.\s*toByte\(\)')
        .hasMatch(src);

    expect(broken, isFalse,
        reason: 'the un-inverted polarity is back in the mask buffer, so '
            'remove-object and remove-text are painting the wrong region again');
  });

  test('the app-side mask producers all use white as the hole', () {
    // If someone "fixes" a producer to compensate for a believed inversion, and
    // the bridge also inverts, the two cancel and the bug returns silently.
    // Keeping every producer on the white-is-the-hole reading is what lets the
    // single inversion be correct.

    final painter =
        File('lib/features/editor/mask_painter_screen.dart').readAsStringSync();
    expect(painter.contains('..color = Colors.white'), isTrue,
        reason: 'the mask painter no longer brushes white, so the brush colour '
            'and the bridge inversion no longer agree');

    final ocr = File('lib/services/ai/ocr_engine.dart').readAsStringSync();
    // The box fill writes 255,255,255 - the hole - on a mask filled 0.
    expect(ocr.contains('setPixelRgb(x, y, 255, 255, 255)'), isTrue,
        reason: 'the OCR eraser no longer fills its boxes white, so it and the '
            'bridge no longer agree on which pixels are the hole');
    expect(
        ocr.contains('img.fill(mask, color: img.ColorRgb8(0, 0, 0))'), isTrue,
        reason: 'the OCR mask is no longer zero-filled, so white boxes are no '
            'longer the only marked region');
  });
}
