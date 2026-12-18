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
  img.fill(bg, color: img.ColorRgb8(255, 255, 255));
  return img.compositeImage(bg, src);
}

/// True when an RGBA result's alpha is degenerate: essentially nothing is
/// opaque. MODNet is a portrait-matting graph; on product-only photos it
/// can return ok=true with an all-transparent matte (measured on device:
/// 99.7% of pixels below alpha 20 on a white-bottle product shot, the
/// subject vanishing entirely). Callers fall back to the border heuristic
/// instead of presenting an empty cut-out as success. Sampled every 8th
/// pixel so the check itself stays cheap on hi-res inputs. Unreadable or
/// alpha-less images are not degenerate (nothing to judge).
bool alphaIsDegenerate(img.Image image) {
  if (image.numChannels < 4) return false;
  var opaque = 0;
  var sampled = 0;
  for (var y = 0; y < image.height; y += 8) {
    for (var x = 0; x < image.width; x += 8) {
      sampled++;
      if (image.getPixel(x, y).a > 200) opaque++;
    }
  }
  if (sampled == 0) return false;
  return opaque / sampled < 0.01;
}

/// True when an RGBA result's alpha is essentially fully opaque: the matte
/// covers the whole frame, so nothing was actually cut out.
///
/// This is the mirror image of [alphaIsDegenerate] and it guards a defect
/// measured on a real phone (Dec 2026): with no model pack installed,
/// `removeBg` fell through to the border heuristic, which wrote the input back
/// unchanged, reported `ok`, charged a Free operation and stamped the
/// watermark. A cut-out that cuts nothing is a failure, not a result.
///
/// Real cut-outs sit far below this ratio (a product on a wall leaves most of
/// the frame transparent), so 0.98 only trips when the alpha was never
/// applied. An image with no alpha channel at all is treated as uncut: every
/// caller of this check is judging a *cut-out*, and a cut-out that cannot be
/// transparent separated nothing.
bool alphaIsUncut(img.Image image) {
  if (image.numChannels < 4) return true;
  var opaque = 0;
  var sampled = 0;
  for (var y = 0; y < image.height; y += 8) {
    for (var x = 0; x < image.width; x += 8) {
      sampled++;
      if (image.getPixel(x, y).a > 200) opaque++;
    }
  }
  if (sampled == 0) return false;
  return opaque / sampled > 0.98;
}
