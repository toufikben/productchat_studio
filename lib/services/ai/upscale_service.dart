import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../../models/edit_request.dart';
import '../model_manager.dart';
import '../output_paths.dart';
import 'litert_service.dart';

/// Super-resolution, in two flavours that answer different questions.
///
/// ## Why there are two
///
/// EDSR and Real-ESRGAN-x4v3 both turn a 128x128 crop into 512x512, and on a
/// sharp reference they agree closely. They differ exactly where a product photo
/// lives: ESRGAN was trained against a degradation pipeline (JPEG, resizing,
/// sensor noise), so it *invents* plausible detail to make a compressed
/// thumbnail look crisp. EDSR never saw a degraded image, so it reconstructs
/// rather than invents.
///
/// That is a legal distinction, not a taste one. A seller uploading a zoom shot
/// to a marketplace is making a claim about the product's surface; invented
/// texture is a false claim, while a faithful upscale is not. So both ship, and
/// the caller states which promise it is making:
///
///   - `upscaleFaithful` — EDSR. What you see is what the sensor recorded.
///   - `upscaleCrisp`    — ESRGAN. Looks sharper than the source really is.
///
/// ## Tiling
///
/// The graph holds 128 pixels at a time. Running it once per photo would mean
/// squeezing a 1000px image into 128 and blowing the result back up — the
/// opposite of upscaling. So the source is cut into overlapping 128x128 tiles at
/// *native* resolution, each tile is super-resolved, and the results are blended
/// back by weighted accumulation so no seam shows.
///
/// ## The factor
///
/// A 4x pass on a 1280px photo would produce a 5120px file — 100MB of decoded
/// bitmap that no phone will hold, for output no marketplace accepts. So the
/// factor adapts: 4x while the result stays under [maxOutputEdge], and 2x beyond
/// that, produced by averaging each tile down after it is reconstructed. The
/// model still runs at 4x; the reduction happens afterwards, so 2x carries the
/// detail the reconstruction found rather than the detail a plain resize kept.
class UpscaleService {
  final LitertService _litert;

  UpscaleService({LitertService? litert})
      : _litert = litert ?? LitertService.shared;

  /// The graph's fixed input, from the model card.
  static const _tile = 128;

  /// Low-resolution pixels neighbouring tiles share. At 4x this is 48 output
  /// pixels, which is the room the feather needs to reach full weight.
  static const _overlap = 12;

  /// Longest side of the produced image.
  static const maxOutputEdge = 2560;

  /// Beyond this a photo does not need super-resolution — the model would add
  /// fabricated detail to a picture that already has real detail.
  static const maxInputEdge = maxOutputEdge ~/ 2;

  /// Output rows accumulated at once.
  ///
  /// Weighted accumulation needs three float channels plus a weight per pixel.
  /// Over a full 2560px canvas that is ~105MB, which a mid-range phone will not
  /// give away. A band is a fixed ~10MB and the only cost is that tiles crossing
  /// a band edge are computed twice — about 10% more inference, which is a good
  /// trade for not being killed by the OS.
  static const _bandRows = 256;

  /// Faithful 4x. Input NCHW, output NCHW — one declaration covers the whole
  /// calling convention.
  static const edsrGraph = LitertGraph(
    id: 'edsr',
    spec: ModelSpec.edsr,
    inputShape: [1, 3, _tile, _tile],
    outputShape: [1, 3, _tile * 4, _tile * 4],
    inputLayout: 'nchw',
    output: LitertOutput.unit,
  );

  /// Crisp 4x. The input is NHWC here and the output NCHW — the model card
  /// calls this out, and getting it wrong transposes the image into confetti.
  static const esrganGraph = LitertGraph(
    id: 'esrgan_x4v3',
    spec: ModelSpec.esrganX4v3,
    inputShape: [1, _tile, _tile, 3],
    outputShape: [1, 3, _tile * 4, _tile * 4],
    inputLayout: 'nhwc',
    output: LitertOutput.unit,
  );

  /// Reconstructs what the camera recorded, at up to 4x.
  Future<EditResult> upscaleFaithful(String inputPath) =>
      _upscale(edsrGraph, inputPath, '_x4_faithful');

  /// Reconstructs what the camera recorded plus plausible detail, at up to 4x.
  Future<EditResult> upscaleCrisp(String inputPath) =>
      _upscale(esrganGraph, inputPath, '_x4_crisp');

  Future<EditResult> _upscale(
    LitertGraph graph,
    String inputPath,
    String suffix,
  ) async {
    final sw = Stopwatch()..start();

    if (inputPath.trim().isEmpty) {
      return const EditResult.failure('Invalid image path');
    }
    final sourceFile = File(inputPath);
    if (!await sourceFile.exists() || await sourceFile.length() <= 0) {
      return const EditResult.failure('Image file was not found');
    }

    Directory? scratch;
    try {
      final decoded = img.decodeImage(await sourceFile.readAsBytes());
      if (decoded == null) {
        return EditResult(
          ok: false,
          error: 'Decode failed',
          duration: sw.elapsed,
        );
      }

      final longEdge = math.max(decoded.width, decoded.height);
      if (longEdge > maxInputEdge) {
        // Enlarging this would not recover anything: the detail is already
        // there. Saying so is better than silently producing a 30MB file whose
        // extra pixels are all invented.
        return EditResult(
          ok: false,
          error: 'This photo is already $longEdge px wide. '
              'Upscaling is for small images; use Enhance instead.',
          duration: sw.elapsed,
        );
      }

      // 4x when it fits, 2x otherwise.
      final factor = longEdge * 4 <= maxOutputEdge ? 4 : 2;

      final outW = decoded.width * factor;
      final outH = decoded.height * factor;
      final canvas = img.Image(width: outW, height: outH, numChannels: 4);

      final xs = _origins(decoded.width);
      final ys = _origins(decoded.height);

      // Feather over one tile, in output pixels. A hard tile edge is a visible
      // grid line the moment two tiles disagree anywhere, which they always do
      // slightly — two neighbouring crops of the same surface are not identical
      // inputs to the network.
      final tileOut = _tile * 4;
      final window = Float32List(tileOut);
      for (var i = 0; i < tileOut; i++) {
        final s = math.sin(math.pi * (i + 0.5) / tileOut);
        // 0.05, not 0: the very corner still needs a non-zero vote, because at
        // the image border there is no neighbouring tile to fill in.
        window[i] = 0.05 + 0.95 * s * s;
      }

      scratch = await Directory.systemTemp.createTemp('pc_up_');

      for (var bandStart = 0; bandStart < outH; bandStart += _bandRows) {
        final bandEnd = math.min(bandStart + _bandRows, outH);
        final bandH = bandEnd - bandStart;
        final plane = outW * bandH;
        final accR = Float32List(plane);
        final accG = Float32List(plane);
        final accB = Float32List(plane);
        final accW = Float32List(plane);

        for (final oy in ys) {
          final tileTop = oy * factor;
          final tileBottom = tileTop + _tile * factor;
          if (tileBottom <= bandStart || tileTop >= bandEnd) continue;

          for (final ox in xs) {
            final cx = ox.clamp(0, math.max(0, decoded.width - _tile)).toInt();
            final cy = oy.clamp(0, math.max(0, decoded.height - _tile)).toInt();

            final cropW = math.min(_tile, decoded.width - cx);
            final cropH = math.min(_tile, decoded.height - cy);
            if (cropW <= 0 || cropH <= 0) continue;

            final crop = img.copyCrop(
              decoded,
              x: cx,
              y: cy,
              width: cropW,
              height: cropH,
            );

            final tileIn = '${scratch.path}${Platform.pathSeparator}'
                'in_${cx}_$cy.png';
            await File(tileIn).writeAsBytes(img.encodePng(crop));

            final ran = await _litert.run(graph, tileIn, suffix: '_out');
            if (!ran.ok || ran.outputPath == null) {
              return EditResult(
                ok: false,
                error: ran.error ?? 'UPSCALE_FAILED',
                duration: sw.elapsed,
              );
            }

            final bytes = await File(ran.outputPath!).readAsBytes();
            final raw = img.decodeImage(bytes);

            try {
              await File(tileIn).delete();
              await File(ran.outputPath!).delete();
            } catch (_) {
              // Best effort; the scratch directory is removed below.
            }

            if (raw == null) {
              return EditResult(
                ok: false,
                error: 'UPSCALE_OUTPUT_UNREADABLE',
                duration: sw.elapsed,
              );
            }

            // The bridge stretches whatever crop it is given to 128x128, so the
            // returned tile is always 512px regardless of the crop's real size.
            // Map it back to this crop's own geometry before accumulating, or a
            // photo narrower than one tile lands in the wrong place.
            final wantW = cropW * factor;
            final wantH = cropH * factor;
            final tile = raw.width == wantW && raw.height == wantH
                ? raw
                : img.copyResize(
                    raw,
                    width: wantW,
                    height: wantH,
                    interpolation: img.Interpolation.average,
                  );

            final dstX = cx * factor;
            final dstY = cy * factor;

            // Accumulate only the rows that fall inside this band.
            final yFrom = math.max(dstY, bandStart);
            final yTo = math.min(dstY + tile.height, bandEnd);
            final xTo = math.min(dstX + tile.width, outW);

            // The window is expressed over an ideal 512px tile. A crop smaller
            // than 128px comes back resampled to a smaller tile, so the index
            // is mapped proportionally rather than used directly — otherwise a
            // short tile reads the same weight for its whole width and both of
            // its edges stop being soft.
            for (var gy = yFrom; gy < yTo; gy++) {
              final ty = gy - dstY;
              final wy = window[(ty * tileOut ~/ math.max(1, tile.height))
                  .clamp(0, tileOut - 1)];
              final rowBase = (gy - bandStart) * outW;
              for (var gx = dstX; gx < xTo; gx++) {
                final tx = gx - dstX;
                final wx = window[(tx * tileOut ~/ math.max(1, tile.width))
                    .clamp(0, tileOut - 1)];
                final w = wy * wx;
                final p = tile.getPixel(tx, ty);
                final i = rowBase + gx;
                accR[i] += p.r * w;
                accG[i] += p.g * w;
                accB[i] += p.b * w;
                accW[i] += w;
              }
            }
          }
        }

        // Resolve this band into the canvas.
        for (var y = 0; y < bandH; y++) {
          final gy = bandStart + y;
          final rowBase = y * outW;
          for (var x = 0; x < outW; x++) {
            final i = rowBase + x;
            final w = accW[i];
            if (w <= 0) {
              // No tile reached this pixel. Cannot happen with the origin list
              // covering the whole image, but a black hole is worse than an
              // edge pixel, so fail soft rather than leave transparent.
              final p = decoded.getPixel(
                (x ~/ factor).clamp(0, decoded.width - 1),
                (gy ~/ factor).clamp(0, decoded.height - 1),
              );
              canvas.setPixelRgba(
                x,
                gy,
                p.r.round().clamp(0, 255),
                p.g.round().clamp(0, 255),
                p.b.round().clamp(0, 255),
                p.a.round().clamp(0, 255),
              );
              continue;
            }
            canvas.setPixelRgba(
              x,
              gy,
              (accR[i] / w).round().clamp(0, 255),
              (accG[i] / w).round().clamp(0, 255),
              (accB[i] / w).round().clamp(0, 255),
              255,
            );
          }
        }
      }

      // Carry the source's alpha through. A cut-out product must stay cut out;
      // the upscale graphs emit three channels and know nothing about alpha.
      if (decoded.numChannels >= 4) {
        for (var y = 0; y < outH; y++) {
          final sy = (y ~/ factor).clamp(0, decoded.height - 1);
          for (var x = 0; x < outW; x++) {
            final sx = (x ~/ factor).clamp(0, decoded.width - 1);
            final a = decoded.getPixel(sx, sy).a.round().clamp(0, 255);
            final p = canvas.getPixel(x, y);
            canvas.setPixelRgba(
              x,
              y,
              p.r.round().clamp(0, 255),
              p.g.round().clamp(0, 255),
              p.b.round().clamp(0, 255),
              a,
            );
          }
        }
      }

      final path = nextOutputPath(inputPath, suffix);
      await File(path).writeAsBytes(img.encodePng(canvas));

      return EditResult(
        ok: true,
        outputPath: path,
        creditsUsed: 2,
        duration: sw.elapsed,
      );
    } catch (e) {
      return EditResult(
        ok: false,
        error: 'UPSCALE_FAILED: $e',
        duration: sw.elapsed,
      );
    } finally {
      if (scratch != null) {
        try {
          await scratch.delete(recursive: true);
        } catch (_) {
          // Nothing worth failing a successful upscale over.
        }
      }
    }
  }

  /// Tile origins along one axis.
  ///
  /// The last origin is pinned to `length - _tile` so the far edge is covered
  /// exactly; stepping by a fixed stride would leave a strip narrower than a
  /// tile at the end and either miss it or require padding that invents border
  /// pixels.
  static List<int> _origins(int length) {
    if (length <= _tile) return const [0];
    const stride = _tile - _overlap;
    final out = <int>[];
    for (var p = 0; p + _tile <= length; p += stride) {
      out.add(p);
    }
    final last = length - _tile;
    if (out.isEmpty || out.last != last) out.add(last);
    return out;
  }
}
