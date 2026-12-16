import 'package:flutter_test/flutter_test.dart';
import 'package:productchat_studio/models/edit_request.dart';
import 'package:productchat_studio/services/ai/ocr_engine.dart';

void main() {
  group('OCR alphabet layout', () {
    test('the class count is blank + dictionary + space', () {
      // The recogniser emits 18385 logits per column. This is the number the
      // decoder divides by to recover the sequence length, so it has to be the
      // graph's own count and not an approximation.
      expect(OcrEngine.alphabetSize, 18385);
      expect(OcrEngine.alphabetSize, 1 + 18383 + 1);
    });
  });

  group('OcrBox', () {
    test('right and bottom are exclusive edges', () {
      const box = OcrBox(10, 20, 30, 40);
      expect(box.right, 40);
      expect(box.bottom, 60);
    });
  });

  group('OcrLine', () {
    test('renders its confidence as a percentage', () {
      const line = OcrLine(
        text: 'Milk',
        confidence: 0.92,
        box: OcrBox(0, 0, 10, 10),
      );
      expect(line.toString(), contains('92%'));
      expect(line.toString(), contains('Milk'));
    });
  });

  group('OcrResult', () {
    test('plainText joins one line per row', () {
      final result = OcrResult.ok(const [
        OcrLine(text: 'first', confidence: 1, box: OcrBox(0, 0, 5, 5)),
        OcrLine(text: 'second', confidence: 1, box: OcrBox(0, 20, 5, 5)),
      ]);
      expect(result.plainText, 'first\nsecond');
    });

    test('a failure carries no lines and no text', () {
      final result = OcrResult.failure('OCR_FAILED');
      expect(result.ok, isFalse);
      expect(result.error, 'OCR_FAILED');
      expect(result.lines, isEmpty);
      expect(result.plainText, isEmpty);
    });

    test('an empty successful read is not a failure', () {
      // A product photo with no text is the common case. Reporting it as an
      // error would put a red banner on a photo that has nothing wrong with it.
      final result = OcrResult.ok(const []);
      expect(result.ok, isTrue);
      expect(result.error, isNull);
      expect(result.plainText, isEmpty);
    });
  });

  group('text operations are declared correctly', () {
    test('readLabel returns a document, not a picture', () {
      // The watermark decodes its input as an image, so this fact has to be
      // asked rather than assumed: a .txt result made it fail and turned a
      // successful read into "Unable to apply the Free watermark".
      expect(EditOp.readLabel.producesText, isTrue);
      expect(EditOp.readLabel.canWatermark, isFalse);
    });

    test('erasing and exporting still return pictures', () {
      expect(EditOp.removeText.producesText, isFalse);
      expect(EditOp.removeText.canWatermark, isTrue);
      expect(EditOp.searchableExport.producesText, isFalse);
    });

    test('every picture operation remains watermarkable', () {
      // A regression here silently gives Free users unwatermarked output, which
      // is the one thing the Free tier exists to avoid.
      for (final op in EditOp.values) {
        if (op == EditOp.readLabel) continue;
        expect(op.canWatermark, isTrue, reason: '$op lost its watermark');
      }
    });
  });
}
