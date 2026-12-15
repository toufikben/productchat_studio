import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../../models/edit_request.dart';
import '../model_manager.dart';
import '../output_paths.dart';
import 'litert_service.dart';
import 'nafnet_service.dart';

/// Single-image restoration: motion deblur, denoise, and low-light rescue.
///
/// ## Why these two graphs are tiled rather than run whole
///
/// NAFNet and CPGA are both exported at a fixed `[1,3,256,256]`. The native
/// bridge resizes whatever it is handed to that exact size, runs, then — only
/// when `restoreSize` is set — scales the result back to the source dimensions.
/// For a segmeter that is fine, because the output is a mask that gets resampled
/// anyway. For a restoration graph it is not: a 12MP photo would be squeezed
/// into 256x256, restored from the detail that survives that squeeze, and then
/// blown back up to 12MP. The result looks smoothed and slightly softer than the
/// original — deblur that removes detail. There is no parameter that fixes it,
/// because the information was discarded before the model ever saw it.
///
/// So the graph is applied to overlapping 256x256 tiles at native resolution and
/// the tiles are blended back with a feathered window. Each output pixel is a
/// weighted average of the tiles that covered it, with weight falling to near
/// zero at each tile's border. Without the feather, every tile seam is a visible
/// line — the classic tiled-upscaler artifact.
///
/// ## The resolution cap
///
/// Accumulating a 12MP float image costs ~150MB, which is more than a mid-range
/// phone will give a single photo operation. The working copy is therefore
/// capped at [maxLongEdge] on its longest side. 1600px is the size the major
/// marketplaces ask for, so the cap costs nothing that a product listing needs,
/// and it keeps the tile count (and the memory) bounded.
class RestorationService {
  final LitertService _litert;
  final NafnetOnnxService _nafnet;

  RestorationService({LitertService? litert, NafnetOnnxService? nafnet})
      : _litert = litert ?? LitertService.shared,
        _nafnet = nafnet ?? NafnetOnnxService();

  /// The graph's fixed contract, from the model card.
  static const _tile = 256;

  /// How much neighbouring tiles share. Small enough that most of the image is
  /// computed once, large enough that the feather has room to reach full weight
  /// before the next seam.
  static const _overlap = 32;

  /// Longest side of the working copy, in pixels.
  static const maxLongEdge = 1600;

  // NAFNet no longer runs as a LitertGraph: the tflite form explodes on
  // dark HDR tiles under Android LiteRT (measured Dec 2026 - confetti
  // mosaic output, GPU and CPU, ARM and x86_64, while the same weights
  // are sane on desktop). Deblur now runs the ONNX form via
  // NafnetOnnxService; see NafnetChannel.

  /// Low-light rescue. 94KB, and unlike NAFNet it is stable in reduced
  /// precision — it is small enough that its activations stay in range.
  static const lowLightGraph = LitertGraph(
    id: 'cpga_lowlight',
    spec: ModelSpec.cpgaLowLight,
    inputShape: [1, 3, _tile, _tile],
    outputShape: [1, 3, _tile, _tile],
    inputLayout: 'nchw',
    output: LitertOutput.unit,
  );

  /// Removes motion blur and compression noise (ONNX NAFNet, tiled).
  Future<EditResult> deblur(String inputPath) =>
      _runTiledOnnx(inputPath, '_sharp');

  /// Lifts a photo taken in a room too dark for the sensor.
  Future<EditResult> lowLight(String inputPath) =>
      // Wider overlap than deblur: CPGA expects exposure per tile, so
      // neighbouring tiles disagree on tone and the 32px feather cannot
      // hide the seam (measured on a real night-market photo: a faint
      // grid survived the blend). 64px costs more tiles of a 94KB graph -
      // cheap - and gives the disagreement room to average out.
      _runTiled(lowLightGraph, inputPath, '_lit', overlap: 64);

  /// Deblur via ONNX NAFNet tiles: same bounded/padded/feathered assembly
  /// as [_runTiled], per-tile inference through [NafnetOnnxService]. The
  /// MAD sanity guard stays as defence in depth: a tile whose output has
  /// diverged from its input falls back to the source tile instead of
  /// blending garbage into the photo.
  Future<EditResult> _runTiledOnnx(String inputPath, String suffix) async {
    final sw = Stopwatch()..start();
    final source = File(inputPath);
    if (inputPath.trim().isEmpty ||
        !await source.exists() ||
        await source.length() <= 0) {
      return const EditResult.failure('Image file was not found');
    }

    Directory? scratch;
    try {
      final decoded = img.decodeImage(await source.readAsBytes());
      if (decoded == null) {
        return EditResult(
          ok: false,
          error: 'Decode failed',
          duration: sw.elapsed,
        );
      }

      final working = _bounded(decoded, maxLongEdge);
      final padded = _padToTile(working);
      final xs = _origins(padded.width);
      final ys = _origins(padded.height);

      final plane = padded.width * padded.height;
      final accR = Float32List(plane);
      final accG = Float32List(plane);
      final accB = Float32List(plane);
      final accW = Float32List(plane);

      final window = Float64List(_tile);
      for (var i = 0; i < _tile; i++) {
        final s = math.sin(math.pi * (i + 0.5) / _tile);
        window[i] = 0.08 + 0.92 * s * s;
      }

      scratch = await Directory.systemTemp.createTemp('pc_restore_');

      for (final oy in ys) {
        for (final ox in xs) {
          final crop = img.copyCrop(
            padded,
            x: ox,
            y: oy,
            width: _tile,
            height: _tile,
          );
          final tileIn = '${scratch.path}${Platform.pathSeparator}'
              'in_${ox}_$oy.png';
          await File(tileIn).writeAsBytes(img.encodePng(crop));

          final ran = await _nafnet.restoreTile(tileIn);
          if (!ran.ok || ran.outputPath == null) {
            return EditResult(
              ok: false,
              error: ran.error ?? 'RESTORE_FAILED',
              duration: sw.elapsed,
            );
          }
          var restored = img.decodeImage(
            await File(ran.outputPath!).readAsBytes(),
          );
          if (restored == null || _tileGarbage(crop, restored)) {
            restored = crop;
          } else {
            // Second pass: measured desktop A/B (Dec 2026) - a single
            // NAFNet pass gains only +3-8% gradient energy on the
            // fixtures that matter here; a second pass roughly triples
            // the blur-tile gain (+22% vs +8%) because the residual
            // blur after pass one is back inside the training
            // distribution. A garbage second pass falls back to pass
            // one, never to the blend.
            final ran2 = await _nafnet.restoreTile(ran.outputPath!);
            if (ran2.ok && ran2.outputPath != null) {
              final again = img.decodeImage(
                await File(ran2.outputPath!).readAsBytes(),
              );
              if (again != null && !_tileGarbage(crop, again)) {
                restored = again;
              }
              try {
                await File(ran2.outputPath!).delete();
              } catch (_) {}
            }
          }

          for (var y = 0; y < _tile; y++) {
            final wy = window[y];
            final rowBase = (oy + y) * padded.width;
            for (var x = 0; x < _tile; x++) {
              final w = wy * window[x];
              final p = restored.getPixel(x, y);
              final i = rowBase + ox + x;
              accR[i] += p.r * w;
              accG[i] += p.g * w;
              accB[i] += p.b * w;
              accW[i] += w;
            }
          }

          try {
            await File(tileIn).delete();
            await File(ran.outputPath!).delete();
          } catch (_) {}
        }
      }

      final out = img.Image(
        width: padded.width,
        height: padded.height,
        numChannels: 4,
      );
      for (var y = 0; y < padded.height; y++) {
        for (var x = 0; x < padded.width; x++) {
          final i = y * padded.width + x;
          final w = accW[i];
          if (w <= 0) {
            final p = padded.getPixel(x, y);
            out.setPixelRgba(x, y, p.r, p.g, p.b, p.a);
            continue;
          }
          final src = padded.getPixel(x, y);
          out.setPixelRgba(
            x,
            y,
            (accR[i] / w).round().clamp(0, 255),
            (accG[i] / w).round().clamp(0, 255),
            (accB[i] / w).round().clamp(0, 255),
            src.a.round().clamp(0, 255),
          );
        }
      }

      final cropped = img.copyCrop(
        out,
        x: 0,
        y: 0,
        width: working.width,
        height: working.height,
      );
      // Unsharp after assembly (not per tile, so no tile-boundary
      // halos). Strength tuned by desktop A/B on both fixtures:
      // 2-pass + unsharp(0.5) gave +41-44% gradient energy - still
      // judged "very weak" by eye on the night fixture; 2-pass +
      // unsharp(1.0, r2) gives +62-75% with halos still mild at tile
      // view. 3 passes adds ~30% runtime for ~+6% more - not worth it.
      final sharpened = _unsharp(cropped, amount: 1.0, radius: 2);
      final finished =
          sharpened.width == decoded.width && sharpened.height == decoded.height
              ? sharpened
              : img.copyResize(
                  sharpened,
                  width: decoded.width,
                  height: decoded.height,
                  interpolation: img.Interpolation.cubic,
                );

      final path = nextOutputPath(inputPath, suffix);
      await File(path).writeAsBytes(img.encodePng(finished));
      return EditResult(
        ok: true,
        outputPath: path,
        creditsUsed: 1,
        duration: sw.elapsed,
      );
    } catch (e) {
      return EditResult(
        ok: false,
        error: 'RESTORE_FAILED: $e',
        duration: sw.elapsed,
      );
    } finally {
      if (scratch != null) {
        try {
          await scratch.delete(recursive: true);
        } catch (_) {}
      }
    }
  }

  /// Applies [graph] tile by tile and writes one blended image.
  Future<EditResult> _runTiled(
    LitertGraph graph,
    String inputPath,
    String suffix, {
    int overlap = _overlap,
    bool sanityCheck = false,
  }) async {
    final sw = Stopwatch()..start();

    if (inputPath.trim().isEmpty) {
      return const EditResult.failure('Invalid image path');
    }
    final source = File(inputPath);
    if (!await source.exists() || await source.length() <= 0) {
      return const EditResult.failure('Image file was not found');
    }

    Directory? scratch;
    try {
      final decoded = img.decodeImage(await source.readAsBytes());
      if (decoded == null) {
        return EditResult(
          ok: false,
          error: 'Decode failed',
          duration: sw.elapsed,
        );
      }

      // Work at a bounded size. Downscaling first is also what makes the tile
      // count predictable: without it a 48MP capture would need over a thousand
      // round trips through the bridge.
      final working = _bounded(decoded, maxLongEdge);

      // Pad (by repeating the edge pixel) up to a whole number of tiles. Every
      // crop is then exactly 256x256, so no tile is ever stretched — a stretched
      // tile would be blended back into the wrong geometry and show as a smear.
      final padded = _padToTile(working);

      final xs = _origins(padded.width, overlap);
      final ys = _origins(padded.height, overlap);

      final plane = padded.width * padded.height;
      final accR = Float32List(plane);
      final accG = Float32List(plane);
      final accB = Float32List(plane);
      final accW = Float32List(plane);

      // Separable feather: near zero at a tile's border, 1 in its middle. The
      // floor keeps the outer border of the whole image from being divided by a
      // weight of almost zero, which would amplify rounding into noise.
      final window = Float64List(_tile);
      for (var i = 0; i < _tile; i++) {
        final s = math.sin(math.pi * (i + 0.5) / _tile);
        window[i] = 0.08 + 0.92 * s * s;
      }

      scratch = await Directory.systemTemp.createTemp('pc_restore_');
      var cpuUsable = true;

      for (final oy in ys) {
        for (final ox in xs) {
          final crop = img.copyCrop(
            padded,
            x: ox,
            y: oy,
            width: _tile,
            height: _tile,
          );

          final tileIn = '${scratch.path}${Platform.pathSeparator}'
              'in_${ox}_$oy.png';
          await File(tileIn).writeAsBytes(img.encodePng(crop));

          // `run` writes its output beside the tile it was given, so the tile
          // path is the handle; nothing about the user's photo is touched.
          final ran = await _litert.run(graph, tileIn, suffix: '_out');
          if (!ran.ok || ran.outputPath == null) {
            return EditResult(
              ok: false,
              error: ran.error ?? 'RESTORE_FAILED',
              duration: sw.elapsed,
            );
          }

          final restoredBytes = await File(ran.outputPath!).readAsBytes();
          var restored = img.decodeImage(restoredBytes);

          // Tile sanity guard (NAFNet only). Measured on the SwiftShader
          // emulator: the FP32 GPU delegate returns confetti-noise tiles
          // instead of erroring, and blending confetti in produces a
          // mosaic photo under a success result. A deblur tile should
          // stay close to its input (sharpening moves pixels a little);
          // a mean abs diff beyond repair range means the delegate, not
          // the photo, is wrong - recompile that graph on CPU and rerun
          // the tile. The CPU session then stays loaded for the rest of
          // the loop, so this costs one recompile, not one per tile.
          if (sanityCheck && restored != null && _tileGarbage(crop, restored)) {
            img.Image? again;
            if (cpuUsable) {
              final reran = await _litert.run(
                graph,
                tileIn,
                suffix: '_out',
                forceCpu: true,
              );
              if (reran.ok && reran.outputPath != null) {
                again = img.decodeImage(
                  await File(reran.outputPath!).readAsBytes(),
                );
                try {
                  await File(reran.outputPath!).delete();
                } catch (_) {}
              }
            }
            if (again != null && !_tileGarbage(crop, again)) {
              // CPU produced a sane tile: the GPU delegate was the
              // problem. The CPU session stays loaded for the rest of
              // the loop, so no per-tile recompile.
              restored = again;
              sanityCheck = false;
            } else {
              // Neither delegate survives this tile type (measured:
              // dark HDR tiles explode in Android LiteRT kernels while
              // the same graph is sane on desktop XNNPACK and on
              // low-contrast tiles). Blending garbage in would destroy
              // the photo under a success result - fall back to the
              // source tile (deblur no-ops here, photo preserved) and
              // stop paying a CPU recompile per garbage tile.
              cpuUsable = false;
              restored = crop;
            }
            try {
              await File(ran.outputPath!).delete();
            } catch (_) {}
          }
          if (restored == null) {
            return EditResult(
              ok: false,
              error: 'RESTORE_OUTPUT_UNREADABLE',
              duration: sw.elapsed,
            );
          }

          for (var y = 0; y < _tile; y++) {
            final wy = window[y];
            final rowBase = (oy + y) * padded.width;
            for (var x = 0; x < _tile; x++) {
              final w = wy * window[x];
              final p = restored.getPixel(x, y);
              final i = rowBase + ox + x;
              accR[i] += p.r * w;
              accG[i] += p.g * w;
              accB[i] += p.b * w;
              accW[i] += w;
            }
          }

          // Tiles are scratch space; deleting each one keeps the scratch
          // directory from holding the whole image twice on a full storage.
          try {
            await File(tileIn).delete();
            await File(ran.outputPath!).delete();
          } catch (_) {
            // Best effort — the directory is removed below regardless.
          }
        }
      }

      // Assemble, then crop the padding back off so the result is the geometry
      // the working copy had.
      final out = img.Image(
        width: padded.width,
        height: padded.height,
        numChannels: 4,
      );
      for (var y = 0; y < padded.height; y++) {
        for (var x = 0; x < padded.width; x++) {
          final i = y * padded.width + x;
          final w = accW[i];
          if (w <= 0) {
            final p = padded.getPixel(x, y);
            out.setPixelRgba(x, y, p.r, p.g, p.b, p.a);
            continue;
          }
          final src = padded.getPixel(x, y);
          out.setPixelRgba(
            x,
            y,
            (accR[i] / w).round().clamp(0, 255),
            (accG[i] / w).round().clamp(0, 255),
            (accB[i] / w).round().clamp(0, 255),
            src.a.round().clamp(0, 255),
          );
        }
      }

      final cropped = img.copyCrop(
        out,
        x: 0,
        y: 0,
        width: working.width,
        height: working.height,
      );

      // The working copy may itself have been downscaled from a bigger photo.
      // Bring the result back to the original dimensions so the caller is not
      // silently handed a smaller image than it passed in.
      final finished =
          cropped.width == decoded.width && cropped.height == decoded.height
              ? cropped
              : img.copyResize(
                  cropped,
                  width: decoded.width,
                  height: decoded.height,
                  interpolation: img.Interpolation.cubic,
                );

      final path = nextOutputPath(inputPath, suffix);
      await File(path).writeAsBytes(img.encodePng(finished));

      return EditResult(
        ok: true,
        outputPath: path,
        creditsUsed: 1,
        duration: sw.elapsed,
      );
    } catch (e) {
      return EditResult(
        ok: false,
        error: 'RESTORE_FAILED: $e',
        duration: sw.elapsed,
      );
    } finally {
      if (scratch != null) {
        try {
          await scratch.delete(recursive: true);
        } catch (_) {
          // The OS clears the temp directory; a leftover folder is not worth
          // turning a successful restoration into a reported failure.
        }
      }
    }
  }

  /// Every tile origin along one axis, ending flush with the far edge.
  /// Unsharp mask: source + amount * (source - gaussian(source)).
  ///
  /// The clone matters: image pkg's gaussianBlur blurs IN PLACE and
  /// returns the same image, so blurring `src` directly makes
  /// (source - blurred) identically zero and the "sharpened" output is
  /// just the blurred source (measured: gradient energy identical to
  /// the pure blur). Blur a copy instead.
  static img.Image _unsharp(
    img.Image src, {
    required double amount,
    required int radius,
  }) {
    final blurred = img.gaussianBlur(img.Image.from(src), radius: radius);
    final out = img.Image(
      width: src.width,
      height: src.height,
      numChannels: src.numChannels,
    );
    for (var y = 0; y < src.height; y++) {
      for (var x = 0; x < src.width; x++) {
        final s = src.getPixel(x, y);
        final b = blurred.getPixel(x, y);
        out.setPixelRgba(
          x,
          y,
          (s.r + amount * (s.r - b.r)).round().clamp(0, 255),
          (s.g + amount * (s.g - b.g)).round().clamp(0, 255),
          (s.b + amount * (s.b - b.b)).round().clamp(0, 255),
          s.a,
        );
      }
    }
    return out;
  }

  /// Mean abs diff over a strided sample; a garbage tile scores far above
  /// any plausible deblur adjustment, a sharpened tile far below it.
  static bool _tileGarbage(img.Image a, img.Image b) {
    if (a.width != b.width || a.height != b.height) return true;
    var sum = 0.0;
    var n = 0;
    for (var y = 0; y < a.height; y += 4) {
      for (var x = 0; x < a.width; x += 4) {
        final pa = a.getPixel(x, y);
        final pb = b.getPixel(x, y);
        sum += (pa.r - pb.r).abs() + (pa.g - pb.g).abs() + (pa.b - pb.b).abs();
        n += 3;
      }
    }
    return n == 0 || sum / n > 40;
  }

  static List<int> _origins(int length, [int overlap = _overlap]) {
    if (length <= _tile) return const [0];
    final stride = _tile - overlap;
    final out = <int>[];
    for (var p = 0; p + _tile < length; p += stride) {
      if (out.isEmpty || p > out.last) out.add(p);
    }
    final last = length - _tile;
    if (out.isEmpty || last > out.last) out.add(last);
    return out;
  }

  /// Longest side capped at [maxEdge], aspect preserved.
  static img.Image _bounded(img.Image src, int maxEdge) {
    final longest = math.max(src.width, src.height);
    if (longest <= maxEdge) return src;
    final scale = maxEdge / longest;
    return img.copyResize(
      src,
      width: math.max(1, (src.width * scale).round()),
      height: math.max(1, (src.height * scale).round()),
      interpolation: img.Interpolation.average,
    );
  }

  /// Grows the image to a whole number of tiles by repeating the edge pixels.
  ///
  /// Zero-padding would put a black band along two edges, and the graph would
  /// treat that band as picture — pulling the restoration toward black near the
  /// border. Replication leaves the border detail intact.
  static img.Image _padToTile(img.Image src) {
    final w = src.width < _tile ? _tile : src.width;
    final h = src.height < _tile ? _tile : src.height;
    if (w == src.width && h == src.height) {
      return src.numChannels == 4 ? src : _withAlpha(src);
    }
    final out = img.Image(width: w, height: h, numChannels: 4);
    for (var y = 0; y < h; y++) {
      final sy = y.clamp(0, src.height - 1);
      for (var x = 0; x < w; x++) {
        final sx = x.clamp(0, src.width - 1);
        final p = src.getPixel(sx, sy);
        out.setPixelRgba(
          x,
          y,
          p.r.round().clamp(0, 255),
          p.g.round().clamp(0, 255),
          p.b.round().clamp(0, 255),
          p.a.round().clamp(0, 255),
        );
      }
    }
    return out;
  }

  /// Copies an RGB image into an RGBA one so the accumulation buffer can carry
  /// alpha uniformly. Opaque input becomes alpha 255.
  static img.Image _withAlpha(img.Image src) {
    final out = img.Image(width: src.width, height: src.height, numChannels: 4);
    for (var y = 0; y < src.height; y++) {
      for (var x = 0; x < src.width; x++) {
        final p = src.getPixel(x, y);
        out.setPixelRgba(
          x,
          y,
          p.r.round().clamp(0, 255),
          p.g.round().clamp(0, 255),
          p.b.round().clamp(0, 255),
          255,
        );
      }
    }
    return out;
  }
}
