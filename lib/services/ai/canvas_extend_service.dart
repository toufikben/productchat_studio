import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

import '../../core/constants.dart';
import '../../models/edit_request.dart';
import '../output_paths.dart';
import 'migan_service.dart';

/// Grows the frame around a photo so it fits a different shape.
///
/// ## Why this is not a crop
///
/// A seller with a square-ish product shot who needs a 4:5 listing has two
/// options: crop the product, or add canvas. Cropping removes product, which is
/// the thing being sold. Adding canvas is what every photo editor does and what
/// this does - and it needs a model, because the added margin must look like
/// the photo continued rather than like a coloured band.
///
/// ## Why MI-GAN and not a fill colour
///
/// A flat margin reads as a mistake: white bands on a grey backdrop, grey bands
/// on a white one. The inpainting graph is exactly the tool for this - the new
/// margin is a region to be painted with plausible continuation of the edges -
/// and it is already downloaded for object removal, so this adds no bytes to the
/// app.
///
/// ## The mask convention
///
/// This service writes its mask the way every other producer in the app does:
/// **white where the graph should paint**. `MIGanChannel.createMaskBuffer`
/// inverts it on the way into the tensor, because the graph itself reads white
/// as keep. Both halves of that agree only because the inversion is stated in
/// one place; see `test/migan_mask_polarity_test.dart`.
///
/// ## Why the work is done at a capped resolution
///
/// The graph runs at whatever size it is handed, and its cost grows with area.
/// Extending a 4000px photo directly would take minutes on a phone for a margin
/// that is mostly soft gradient. The canvas is therefore rendered at [workEdge]
/// and the result resampled back to full size; the added margin is a low
/// frequency continuation, so it survives the resample, while the original
/// photo is composited back at full resolution and never loses detail.
class CanvasExtendService {
  CanvasExtendService({MIGanService? migan}) : _migan = migan ?? MIGanService();

  final MIGanService _migan;

  /// Longest edge the graph is asked to run at.
  ///
  /// Measured on the real graph: 512x512 runs in ~5.8s and 640x960 in ~6.4s on
  /// a desktop CPU, so a phone is slower than that per pixel. 1024 keeps a
  /// single call in the same order of magnitude as the other tiled operations
  /// rather than several minutes.
  static const workEdge = 1024;

  /// Aspect ratios the screen offers, as width / height.
  static const aspects = <String, double>{
    'original': 0, // sentinel: no change, the caller does not call us
    'square': 1.0,
    'portrait45': 0.8,
    'story916': 9 / 16,
    'wide169': 16 / 9,
  };

  Future<EditResult> extend(
    String inputPath, {
    required double aspect,
    double? fillStrength,
  }) async {
    final sw = Stopwatch()..start();

    try {
      final source = img.decodeImage(await File(inputPath).readAsBytes());
      if (source == null) {
        return EditResult(
          ok: false,
          error: 'EXTEND_DECODE_FAILED',
          duration: sw.elapsed,
        );
      }
      if (aspect <= 0) {
        return EditResult(
          ok: false,
          error: 'EXTEND_NEEDS_ASPECT',
          duration: sw.elapsed,
        );
      }

      final plan = planCanvas(source.width, source.height, aspect);
      if (plan.isNoop) {
        // Already the requested shape. Returning the input unchanged would look
        // like a successful edit that did nothing, which is worse than saying
        // so: the seller would save it believing it had been reframed.
        return EditResult(
          ok: false,
          error: 'EXTEND_ALREADY_MATCHES',
          duration: sw.elapsed,
        );
      }

      // The canvas the graph sees, scaled so its long edge is at most workEdge.
      final scale = math.min(1.0, workEdge / plan.longestEdge);
      final cw = math.max(1, (plan.canvasWidth * scale).round());
      final ch = math.max(1, (plan.canvasHeight * scale).round());
      final pw = math.max(1, (source.width * scale).round());
      final ph = math.max(1, (source.height * scale).round());
      final ox = ((cw - pw) / 2).round();
      final oy = ((ch - ph) / 2).round();

      final photo = img.copyResize(
        source,
        width: pw,
        height: ph,
        interpolation: img.Interpolation.average,
      );

      // The canvas is seeded with a stretched copy of the photo rather than a
      // flat colour. The graph paints the margin, but it conditions on what is
      // there, and a neutral seed gives the model no colour to continue from -
      // which is how "extend a warm wood table" comes back as a grey band.
      final canvas = _seedCanvas(photo, cw, ch);
      img.compositeImage(canvas, photo, dstX: ox, dstY: oy);

      // White is the paint request everywhere in this app; the bridge inverts it
      // for the graph's own convention.
      final mask = _marginMask(cw, ch, ox, oy, pw, ph);
      final maskPath = '${Directory.systemTemp.path}${Platform.pathSeparator}'
          'extend_mask_${DateTime.now().microsecondsSinceEpoch}.png';
      final canvasPath = '${Directory.systemTemp.path}${Platform.pathSeparator}'
          'extend_canvas_${DateTime.now().microsecondsSinceEpoch}.png';

      try {
        await File(canvasPath).writeAsBytes(img.encodePng(canvas));
        await File(maskPath).writeAsBytes(img.encodePng(mask));

        final filled = await _migan.inpaint(canvasPath, maskPath);
        if (!filled.ok || filled.outputPath == null) {
          return EditResult(
            ok: false,
            error: filled.error ?? 'EXTEND_INPAINT_FAILED',
            duration: sw.elapsed,
          );
        }

        final extended = img.decodeImage(
          await File(filled.outputPath!).readAsBytes(),
        );
        if (extended == null) {
          return EditResult(
            ok: false,
            error: 'EXTEND_OUTPUT_UNREADABLE',
            duration: sw.elapsed,
          );
        }

        // Resample the painted canvas to the size the seller asked for, then lay
        // the ORIGINAL photo back on top at full resolution. The margin is
        // generated content and can be soft; the product cannot.
        final out = img.copyResize(
          extended,
          width: plan.canvasWidth,
          height: plan.canvasHeight,
          interpolation: img.Interpolation.cubic,
        );
        img.compositeImage(out, source, dstX: plan.offsetX, dstY: plan.offsetY);

        final outPath = nextOutputPath(inputPath, '_extend');
        await File(outPath).writeAsBytes(img.encodePng(out), flush: true);

        return EditResult(
          ok: true,
          outputPath: outPath,
          creditsUsed: AppConstants.creditsPerInpaint,
          duration: sw.elapsed,
        );
      } finally {
        for (final p in [maskPath, canvasPath]) {
          try {
            final f = File(p);
            if (await f.exists()) await f.delete();
          } catch (_) {
            // A leftover temp file costs nothing.
          }
        }
      }
    } catch (e) {
      return EditResult(
        ok: false,
        error: 'EXTEND_FAILED: $e',
        duration: sw.elapsed,
      );
    }
  }

  /// Where the photo sits inside the new canvas.
  ///
  /// Exposed so the arithmetic can be tested without a model: this is the only
  /// part of the operation that can be wrong in a way a test can see.
  static ExtendPlan planCanvas(int width, int height, double aspect) {
    final current = width / height;
    // Within a percent the shapes are the same, and padding by four pixels to
    // "fix" a ratio would be a worse image for no gain.
    if ((current - aspect).abs() / aspect < 0.01) {
      return ExtendPlan(
        canvasWidth: width,
        canvasHeight: height,
        offsetX: 0,
        offsetY: 0,
        isNoop: true,
      );
    }

    int cw, chh;
    if (current < aspect) {
      // Too tall and narrow: add width.
      chh = height;
      cw = math.max(width, (height * aspect).round());
    } else {
      // Too wide and short: add height.
      cw = width;
      chh = math.max(height, (width / aspect).round());
    }

    return ExtendPlan(
      canvasWidth: cw,
      canvasHeight: chh,
      offsetX: ((cw - width) / 2).round(),
      offsetY: ((chh - height) / 2).round(),
      isNoop: false,
    );
  }

  /// A blurred, stretched copy of the photo, used as the margin's starting point.
  img.Image _seedCanvas(img.Image photo, int width, int height) {
    final stretched = img.copyResize(
      photo,
      width: width,
      height: height,
      interpolation: img.Interpolation.average,
    );
    // A blur is what turns "the photo, squashed" into "the colours in the
    // photo". The graph paints over it anyway; this only decides which way the
    // continuation leans.
    return img.gaussianBlur(stretched, radius: math.max(8, width ~/ 24));
  }

  /// White over the new margin, black over the photo.
  ///
  /// Pure white rather than a soft ramp: the model paints the region it is
  /// asked to paint, and a feathered edge would leave it guessing where the
  /// photo ends, which shows up as a halo along the seam.
  img.Image _marginMask(int width, int height, int ox, int oy, int pw, int ph) {
    final mask = img.Image(width: width, height: height, numChannels: 1);
    img.fill(mask, color: img.ColorRgb8(255, 255, 255));

    for (var y = oy; y < oy + ph; y++) {
      if (y < 0 || y >= height) continue;
      for (var x = ox; x < ox + pw; x++) {
        if (x < 0 || x >= width) continue;
        mask.setPixelRgb(x, y, 0, 0, 0);
      }
    }
    return mask;
  }
}

/// The geometry of one extension: the canvas size and where the photo sits.
class ExtendPlan {
  final int canvasWidth;
  final int canvasHeight;
  final int offsetX;
  final int offsetY;
  final bool isNoop;

  const ExtendPlan({
    required this.canvasWidth,
    required this.canvasHeight,
    required this.offsetX,
    required this.offsetY,
    required this.isNoop,
  });

  int get longestEdge =>
      canvasWidth > canvasHeight ? canvasWidth : canvasHeight;

  /// How much canvas was added, as a fraction of the new area.
  ///
  /// Shown in the UI so "extend to square" can say how much of the result is
  /// generated rather than photographed - a seller should know when a third of
  /// their listing image is model output.
  double get addedShare {
    final area = canvasWidth * canvasHeight;
    if (area == 0) return 0;
    return 1.0 -
        (canvasWidth - 2 * offsetX) * (canvasHeight - 2 * offsetY) / area;
  }

  @override
  String toString() =>
      'ExtendPlan($canvasWidth x $canvasHeight at $offsetX,$offsetY'
      '${isNoop ? ', noop' : ''})';
}
