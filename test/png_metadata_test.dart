import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:productchat_studio/services/png_metadata.dart';

void main() {
  /// A real PNG, encoded by the same library the app uses.
  Uint8List samplePng() {
    final image = img.Image(width: 8, height: 8, numChannels: 3);
    img.fill(image, color: img.ColorRgb8(200, 30, 60));
    return img.encodePng(image);
  }

  group('PngMetadata.withText', () {
    test('the chunk round-trips through readText', () {
      final png = samplePng();
      final withText = PngMetadata.withText(png, 'Description', 'hello');

      expect(PngMetadata.readText(withText)['Description'], 'hello');
    });

    test('the image is still decodable after the chunk is inserted', () {
      // A malformed length or a wrong CRC makes some decoders reject the file
      // outright. This is the check that the bytes are a PNG and not merely
      // bytes that contain the right word.
      final png = samplePng();
      final withText = PngMetadata.withText(png, 'Description', 'hello');

      final decoded = img.decodePng(withText);
      expect(decoded, isNotNull);
      expect(decoded!.width, 8);
      expect(decoded.height, 8);
    });

    test('the pixels survive, not just the structure', () {
      final png = samplePng();
      final withText = PngMetadata.withText(png, 'Description', 'x');
      final decoded = img.decodePng(withText)!;

      final pixel = decoded.getPixel(0, 0);
      expect(pixel.r.toInt(), 200);
      expect(pixel.g.toInt(), 30);
      expect(pixel.b.toInt(), 60);
    });

    test('Arabic round-trips, which is why tEXt could not be used', () {
      // The whole reason for iTXt: PngEncoder writes Latin-1 and throws here.
      const arabic = 'زيت الزيتون البكر';
      final withText = PngMetadata.withText(samplePng(), 'Description', arabic);

      expect(PngMetadata.readText(withText)['Description'], arabic);
    });

    test('Chinese and Japanese round-trip', () {
      for (final text in ['初榨橄榄油', 'エキストラバージン']) {
        final withText = PngMetadata.withText(samplePng(), 'Description', text);
        expect(PngMetadata.readText(withText)['Description'], text,
            reason: 'failed for $text');
      }
    });

    test('the bytes written are the UTF-8 bytes, not the code units', () {
      const arabic = 'زيت';
      final withText = PngMetadata.withText(samplePng(), 'Description', arabic);

      // A naive implementation writes code units through Latin-1 and produces
      // one byte per character where UTF-8 needs two.
      expect(withText, containsAllInOrder(utf8.encode(arabic)));
    });

    test('several chunks coexist', () {
      var png = PngMetadata.withText(samplePng(), 'Description', 'one');
      png = PngMetadata.withText(png, 'Title', 'two');

      final read = PngMetadata.readText(png);
      expect(read['Description'], 'one');
      expect(read['Title'], 'two');
    });

    test('an empty string round-trips as present-but-empty', () {
      final withText = PngMetadata.withText(samplePng(), 'Description', '');
      expect(PngMetadata.readText(withText)['Description'], '');
    });

    test('a non-PNG is returned untouched rather than corrupted', () {
      final notPng = Uint8List.fromList(List.filled(4, 7));
      expect(PngMetadata.withText(notPng, 'k', 'v'), notPng);
    });
  });

  group('PngMetadata.readText', () {
    test('a PNG with no text returns an empty map', () {
      expect(PngMetadata.readText(samplePng()), isEmpty);
    });

    test('truncated data stops rather than reading past the end', () {
      final withText = PngMetadata.withText(samplePng(), 'Description', 'abc');
      // Cut into the middle of the chunk structure.
      final truncated = withText.sublist(0, withText.length ~/ 2);

      // The only requirement is that it does not throw.
      expect(() => PngMetadata.readText(truncated), returnsNormally);
    });
  });

  group('crc32', () {
    test('matches the published check value', () {
      // The standard CRC-32/ISO-HDLC check value, so a wrong polynomial or a
      // wrong final inversion is caught here rather than by a decoder.
      expect(PngMetadata.crc32(utf8.encode('123456789')), 0xCBF43926);
    });

    test('of nothing is zero', () {
      expect(PngMetadata.crc32(const []), 0);
    });
  });
}
