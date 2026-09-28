import 'package:image/image.dart' as img;

/// Shared output-path and encoding helpers for every image operation.
///
/// Using `input.replaceAll(RegExp(r'\.[^.]+$'), suffix)` directly has two
/// production hazards this helper removes:
///  • a file with no extension never matches the regex, so the output path
///    equals the input path and the user's ORIGINAL image gets overwritten;
///  • fixed suffixes (`_wm.png`, `_cropped.png`) make repeated operations on
///    the same file collide and destroy earlier results.
///
/// [suffix] must start with `_` (e.g. `_blur`).
String nextOutputPath(String input, String suffix, {String ext = 'png'}) {
  final slash = input.lastIndexOf(RegExp(r'[/\\]'));
  final baseStart = slash < 0 ? 0 : slash + 1;
  final dot = input.lastIndexOf('.');
  final stem = dot > baseStart ? input.substring(0, dot) : input;
  final unique = DateTime.now().microsecondsSinceEpoch;
  return '$stem${suffix}_$unique.$ext';
}

/// Composites [src] onto a white background. JPEG and HEIC have no alpha
/// channel; encoding an RGBA image directly puts BLACK where the image was
/// transparent, which destroyed transparent remove-bg/shadow results.
img.Image flattenOntoWhite(img.Image src) {
  final bg = img.Image(width: src.width, height: src.height, numChannels: 3);
  img.fill(image: bg, color: img.ColorRgb8(255, 255, 255));
  return img.compositeImage(bg, src);
}
