import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// PNG text chunks, written by hand because the `image` package cannot.
///
/// ## Why not the encoder that is already here
///
/// `img.encodePng` writes text through `PngEncoder._writeTextChunk`, which
/// encodes into Latin-1. Arabic, Chinese, Japanese, Korean, Cyrillic and Greek
/// are outside Latin-1, so `latin1.encode` throws — for exactly the scripts a
/// label-reading tool exists to handle. The `tEXt` chunk is Latin-1 by
/// specification, so the encoder is not wrong; the chunk choice is. `iTXt` is
/// the standard chunk for UTF-8 text and every real PNG reader understands it.
///
/// ## Why this survives the Free watermark
///
/// A searchable export is a picture whose value is the words inside it. The
/// Free tier draws a watermark by decoding and re-encoding, and a re-encode
/// keeps only the chunks the encoder knows how to write — so the words would be
/// dropped and the file would look right while being useless. [withText]
/// exists so the words can be put back after the watermark is drawn.
class PngMetadata {
  const PngMetadata._();

  /// Returns [png] with [text] embedded under [keyword] as UTF-8.
  ///
  /// The chunk is inserted before `IEND`, the only position the PNG spec
  /// permits, and carries a CRC over its type and data as every chunk must.
  /// Returns the input unchanged when it is not a PNG this can extend.
  static Uint8List withText(
    Uint8List png,
    String keyword,
    String text,
  ) {
    // IEND is always the final 12 bytes: a zero length, the literal "IEND",
    // and its CRC. Anything shorter cannot be a complete PNG.
    final insertAt = png.length - 12;
    if (insertAt <= 0) return png;

    // iTXt data, field by field: keyword, NUL, compression flag, compression
    // method, language tag, NUL, translated keyword, NUL, then the UTF-8 text.
    // The tag and the translation are empty here, so each is one NUL byte —
    // the terminator is required, the content is not.
    final chunkData = (BytesBuilder()
          ..add(latin1.encode(keyword))
          ..addByte(0)
          ..addByte(0) // compression flag: uncompressed
          ..addByte(0) // compression method: deflate, ignored when flag is 0
          ..addByte(0) // end of empty language tag
          ..addByte(0) // end of empty translated keyword
          ..add(utf8.encode(text)))
        .toBytes();

    final typeAndData = Uint8List(4 + chunkData.length)
      ..setRange(0, 4, 'iTXt'.codeUnits)
      ..setRange(4, 4 + chunkData.length, chunkData);

    return (BytesBuilder()
          ..add(png.sublist(0, insertAt))
          // The length covers the data only; the CRC covers type *and* data.
          ..add(u32(chunkData.length))
          ..add(typeAndData)
          ..add(u32(crc32(typeAndData)))
          ..add(png.sublist(insertAt)))
        .toBytes();
  }

  /// Writes [image] to [path] as PNG with [text] embedded.
  static Future<void> writeWithText(
    String path,
    img.Image image,
    Map<String, String> text,
  ) async {
    var bytes = img.encodePng(image);
    for (final entry in text.entries) {
      bytes = withText(bytes, entry.key, entry.value);
    }
    await File(path).writeAsBytes(bytes);
  }

  /// The text chunks in [png], keyed by keyword.
  ///
  /// Reads `iTXt` only, because that is the only chunk this app writes and the
  /// only one that can hold the scripts it writes. A full reader would also
  /// handle `tEXt`; nothing here needs to read other apps' files.
  static Map<String, String> readText(Uint8List png) {
    final out = <String, String>{};
    var offset = 8; // PNG signature
    while (offset + 8 <= png.length) {
      final length = _readU32(png, offset);
      if (length < 0 || offset + 12 + length > png.length) break;
      final type = String.fromCharCodes(png.sublist(offset + 4, offset + 8));
      if (type == 'IEND') break;
      if (type == 'iTXt') {
        final data = png.sublist(offset + 8, offset + 8 + length);
        // Layout: keyword NUL, compression flag, compression method, language
        // tag NUL, translated keyword NUL, text. So the language tag begins
        // three bytes past the keyword's terminator — the flag and the method
        // sit between them, and skipping only one of the two shifts every
        // later field by a byte and makes the text start on a NUL.
        final keyEnd = data.indexOf(0);
        if (keyEnd > 0 && keyEnd + 3 <= data.length) {
          final keyword = latin1.decode(data.sublist(0, keyEnd));
          final rest = data.sublist(keyEnd + 3);
          final langEnd = rest.indexOf(0);
          if (langEnd >= 0) {
            final afterLang = rest.sublist(langEnd + 1);
            final transEnd = afterLang.indexOf(0);
            if (transEnd >= 0) {
              out[keyword] = utf8.decode(
                afterLang.sublist(transEnd + 1),
                allowMalformed: true,
              );
            }
          }
        }
      }
      offset += 12 + length;
    }
    return out;
  }

  static Uint8List u32(int value) => Uint8List(4)
    ..[0] = (value >> 24) & 0xFF
    ..[1] = (value >> 16) & 0xFF
    ..[2] = (value >> 8) & 0xFF
    ..[3] = value & 0xFF;

  static int _readU32(Uint8List bytes, int offset) =>
      (bytes[offset] << 24) |
      (bytes[offset + 1] << 16) |
      (bytes[offset + 2] << 8) |
      bytes[offset + 3];

  /// CRC-32/ISO-HDLC, the checksum every PNG chunk carries.
  ///
  /// Its own implementation rather than a dependency: it is a dozen lines, and
  /// this is the only place in the app that writes a PNG chunk by hand.
  static int crc32(List<int> bytes) {
    var crc = 0xFFFFFFFF;
    for (final byte in bytes) {
      crc ^= byte;
      for (var bit = 0; bit < 8; bit++) {
        crc = (crc & 1) != 0 ? (crc >> 1) ^ 0xEDB88320 : crc >> 1;
      }
    }
    return crc ^ 0xFFFFFFFF;
  }
}
