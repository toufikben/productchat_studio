import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../../models/edit_request.dart';
import '../model_manager.dart';
import '../output_paths.dart';
import '../png_metadata.dart';
import 'litert_service.dart';
import 'migan_service.dart';

/// A run of text found in a photo, with the box it occupies.
///
/// [box] is in the coordinates of the image that was examined, so a caller that
/// asked about a 4000px photo can erase at 4000px without rescaling anything.
class OcrLine {
  final String text;

  /// Mean score of the columns that produced [text], 0..1.
  ///
  /// A relative number, not a calibrated probability: the graph emits logits and
  /// [`_ctcDecode`] averages the winning ones. It ranks lines well enough to
  /// order a UI and is not a claim that the text is right 92% of the time.
  final double confidence;

  final OcrBox box;

  const OcrLine({
    required this.text,
    required this.confidence,
    required this.box,
  });

  @override
  String toString() => '"$text" (${(confidence * 100).round()}%)';
}

/// An axis-aligned box, in source pixels.
class OcrBox {
  final int x;
  final int y;
  final int width;
  final int height;

  const OcrBox(this.x, this.y, this.width, this.height);

  int get right => x + width;
  int get bottom => y + height;

  @override
  String toString() => 'OcrBox($x,$y,${width}x$height)';
}

/// Text detection and recognition, on device.
///
/// ## Two graphs, in sequence, independently useful
///
/// A detector that finds text regions and a recogniser that reads each one.
/// They are separate models because they answer different questions, and the
/// split is load-bearing: "erase this label" needs only the detector. Wiring
/// that through recognition would have made a 10MB tool require the recogniser
/// and its dictionary — 17MB more — to find a box it then throws away. So
/// [removeText] runs detection alone and [readText] runs both.
///
/// ## Why the raw tensor channel exists
///
/// The recogniser does not output a picture. It outputs, for each of a run of
/// columns, a score for every character in its alphabet. The bridge's image-out
/// path would have to decide what colour a character is. So it returns the
/// floats and the decoding happens here, where the alphabet lives.
///
/// ## The contract, from the model card
///
/// - Detector: `[1,3,640,640]` NCHW, `/255` then ImageNet mean/std, output
///   `[1,1,640,640]` text probability.
/// - Recogniser: `[1,3,48,320]` NCHW, `(x/255 - 0.5)/0.5`, output `[1,T,18385]`
///   CTC logits, where T depends on the input and is not knowable in advance.
/// - Alphabet: blank, then the 18383 dictionary lines, then a space.
///
/// The reference pipeline resizes a crop to height 48 keeping its aspect ratio
/// and pads the remainder of the 320-wide line with **zeros** — black. Padding
/// with white, which is what the page looks like, would put `+1.0` where the
/// graph was trained to see `-1.0` and pull the first characters of every short
/// label toward nothing. That detail is not intuitive and is easy to get wrong;
/// it is why [_recognise] fills with black.
class OcrEngine {
  static const _detSize = 640;
  static const _recHeight = 48;
  static const _recWidth = 320;

  static const _imagenetMean = [0.485, 0.456, 0.406];
  static const _imagenetStd = [0.229, 0.224, 0.225];

  /// The recogniser's own normalisation, expressed as mean and std so it can use
  /// the same per-channel path the bridge already implements.
  static const _recMean = [0.5, 0.5, 0.5];
  static const _recStd = [0.5, 0.5, 0.5];

  /// Per-pixel probability above which a pixel is part of some text.
  static const _detThreshold = 0.30;

  /// A detected region must average at least this across its area.
  ///
  /// The threshold above is per pixel, so one confident speck inside a large
  /// faint region would otherwise qualify the whole thing. Both numbers are the
  /// model card's own reference pipeline.
  static const _regionMeanThreshold = 0.50;

  /// The recogniser's class count: blank + 18383 dictionary entries + space.
  static const alphabetSize = 18385;

  final LitertService _litert;
  final ModelManager _models;
  final MIGanService _migan;
  List<String>? _alphabetCache;

  OcrEngine({
    LitertService? litert,
    ModelManager? models,
    MIGanService? migan,
  })  : _litert = litert ?? LitertService.shared,
        _models = models ?? ModelManager(),
        _migan = migan ?? MIGanService();

  static const detGraph = LitertGraph(
    id: 'ocr_det',
    spec: ModelSpec.ocrDet,
    inputShape: [1, 3, _detSize, _detSize],
    outputShape: [1, 1, _detSize, _detSize],
    inputLayout: 'nchw',
    output: LitertOutput.gray,
    inputMean: _imagenetMean,
    inputStd: _imagenetStd,
    // Never used: [_detect] reads the raw tensor through `runTensor`, because
    // the probability map is thresholded rather than rendered. Declared so the
    // graph descriptor is complete, and `gray` is the honest reading for a
    // 0..1 single-channel map - unlike depth and saliency, this one really does
    // emit 0..1.
  );

  /// The recogniser's graph descriptor.
  ///
  /// `outputShape` is a placeholder. The real sequence length is a function of
  /// the crop's aspect ratio, and `CompiledModel` offers no way to ask the graph
  /// what it produced — no tensor names, no runtime shape. The declared value is
  /// therefore never trusted; [_recognise] derives the sequence length from the
  /// number of floats it actually received, divided by the class count it knows.
  static const recGraph = LitertGraph(
    id: 'ocr_rec',
    spec: ModelSpec.ocrRec,
    inputShape: [1, 3, _recHeight, _recWidth],
    outputShape: [1, 1, 1],
    inputLayout: 'nchw',
    output: LitertOutput.gray,
  );

  /// Reads every line of text in [inputPath].
  ///
  /// An empty list is a normal answer for a product photo, not a failure.
  Future<OcrResult> readLines(String inputPath) async {
    final detected = await _detect(inputPath);
    if (!detected.ok) {
      return OcrResult.failure(detected.error ?? 'OCR_FAILED');
    }
    final regions = detected.regions;
    if (regions.isEmpty) return const OcrResult.ok([]);

    final source = await _decode(inputPath);
    if (source == null) return OcrResult.failure('Unable to decode image');

    // Load only after a region exists: a photo with no text must not force a
    // 17MB download to discover that it has no text.
    final loadError = await _litert.ensureLoaded(recGraph);
    if (loadError != null) return OcrResult.failure(loadError);

    final alphabet = await _alphabet();
    if (alphabet == null) {
      return OcrResult.failure(
        'MODEL_NOT_READY: download ${ModelPack.text.title} '
        'in Settings → Model packs',
      );
    }

    final lines = <OcrLine>[];
    for (final region in regions) {
      final line = await _recognise(source, region, alphabet);
      if (line != null) lines.add(line);
    }

    lines.sort(_readingOrder);
    return OcrResult.ok(lines);
  }

  /// The text as a file, one detected line per row.
  Future<EditResult> readText(String inputPath) async {
    final sw = Stopwatch()..start();
    final read = await readLines(inputPath);
    if (!read.ok) {
      return EditResult(ok: false, error: read.error, duration: sw.elapsed);
    }
    if (read.lines.isEmpty) {
      return EditResult(
        ok: false,
        error: 'No text was found in this photo.',
        duration: sw.elapsed,
      );
    }

    final path = nextOutputPath(inputPath, '_text', ext: 'txt');
    // UTF-8 with a BOM: the output is meant to be opened in whatever the user
    // has, and without one a Windows editor reads Arabic or Chinese as mojibake.
    await File(path).writeAsBytes(
      <int>[0xEF, 0xBB, 0xBF, ...utf8.encode(read.plainText)],
    );

    return EditResult(
      ok: true,
      outputPath: path,
      creditsUsed: 1,
      duration: sw.elapsed,
    );
  }

  /// Paints out every line of text, leaving the rest of the photo intact.
  ///
  /// Detection only. See the class comment: requiring the recogniser here would
  /// have made "remove the label" cost 27MB of download to produce a box, and
  /// the box is all this operation needs.
  Future<EditResult> removeText(String inputPath) async {
    final sw = Stopwatch()..start();
    final detected = await _detect(inputPath);
    if (!detected.ok) {
      return EditResult(
        ok: false,
        error: detected.error ?? 'OCR_FAILED',
        duration: sw.elapsed,
      );
    }
    if (detected.regions.isEmpty) {
      return EditResult(
        ok: false,
        error: 'No text was found in this photo.',
        duration: sw.elapsed,
      );
    }

    final source = await _decode(inputPath);
    if (source == null) {
      return EditResult(
        ok: false,
        error: 'Unable to decode image',
        duration: sw.elapsed,
      );
    }

    final mask = img.Image(
      width: source.width,
      height: source.height,
      numChannels: 1,
    );
    img.fill(mask, color: img.ColorRgb8(0, 0, 0));
    for (final region in detected.regions) {
      _fillBox(mask, region, source.width, source.height);
    }

    // Erasure is the inpainting graph's job, applied tile by tile at
    // native resolution (see _eraseTiled). A single whole-frame pass
    // squeezes the label into the graph's 512px input, and measured on
    // the dense coffee-sachet label the result is smeared streaks where
    // the table was - the text is gone but the label is ruined. Tiling
    // at native crop size keeps each glyph band at full resolution.
    return _eraseTiled(source, mask, inputPath, sw);
  }

  /// Erases [mask] (white = erase) from [source] with tiled MI-GAN passes:
  /// 512px crops at native resolution, 128px overlap, feather-blended -
  /// the same tiling contract as RestorationService. Tiles whose mask
  /// crop is empty skip inference entirely. Only masked pixels in the
  /// output come from the blend; everything else is the source pixel, so
  /// a tile the graph fills creatively cannot leak outside the boxes.
  Future<EditResult> _eraseTiled(
    img.Image source,
    img.Image mask,
    String inputPath,
    Stopwatch sw,
  ) async {
    const tile = 512;
    const stride = 384;
    const maxEdge = 1600;

    // Bound the working size (memory + tile count), mask resampled with
    // it and kept binary.
    var work = source;
    var workMask = mask;
    final longest = math.max(source.width, source.height);
    if (longest > maxEdge) {
      final s = maxEdge / longest;
      final nw = math.max(1, (source.width * s).round());
      final nh = math.max(1, (source.height * s).round());
      work = img.copyResize(
        source,
        width: nw,
        height: nh,
        interpolation: img.Interpolation.average,
      );
      workMask = img.copyResize(mask, width: nw, height: nh);
      for (var y = 0; y < nh; y++) {
        for (var x = 0; x < nw; x++) {
          final p = workMask.getPixel(x, y);
          final v = p.r > 127 ? 255 : 0;
          workMask.setPixelRgb(x, y, v, v, v);
        }
      }
    }

    final w = work.width;
    final h = work.height;
    final plane = w * h;
    final accR = Float32List(plane);
    final accG = Float32List(plane);
    final accB = Float32List(plane);
    final accW = Float32List(plane);

    final window = Float64List(tile);
    for (var i = 0; i < tile; i++) {
      final s = math.sin(math.pi * (i + 0.5) / tile);
      window[i] = 0.08 + 0.92 * s * s;
    }

    Directory? scratch;
    try {
      scratch = await Directory.systemTemp.createTemp('pc_erase_');
      final xs = _tileOrigins(w, tile, stride);
      final ys = _tileOrigins(h, tile, stride);

      for (final oy in ys) {
        for (final ox in xs) {
          final tw = math.min(tile, w - ox);
          final th = math.min(tile, h - oy);
          final crop = img.copyCrop(work, x: ox, y: oy, width: tw, height: th);
          final cropMask = img.copyCrop(
            workMask,
            x: ox,
            y: oy,
            width: tw,
            height: th,
          );

          var hasMask = false;
          for (var y = 0; y < th && !hasMask; y++) {
            for (var x = 0; x < tw; x++) {
              if (cropMask.getPixel(x, y).r > 127) {
                hasMask = true;
                break;
              }
            }
          }

          img.Image restored = crop;
          if (hasMask) {
            final tileIn = '${scratch.path}${Platform.pathSeparator}'
                'in_${ox}_$oy.png';
            final tileMask = '${scratch.path}${Platform.pathSeparator}'
                'mask_${ox}_$oy.png';
            await File(tileIn).writeAsBytes(img.encodePng(crop));
            await File(tileMask).writeAsBytes(img.encodePng(cropMask));
            final ran = await _migan.inpaint(tileIn, tileMask);
            if (!ran.ok || ran.outputPath == null) {
              return EditResult(
                ok: false,
                error: ran.error ?? 'ERASE_FAILED',
                duration: sw.elapsed,
              );
            }
            final decoded = img.decodeImage(
              await File(ran.outputPath!).readAsBytes(),
            );
            if (decoded == null) {
              return EditResult(
                ok: false,
                error: 'ERASE_OUTPUT_UNREADABLE',
                duration: sw.elapsed,
              );
            }
            restored = (decoded.width == tw && decoded.height == th)
                ? decoded
                : img.copyResize(decoded, width: tw, height: th);
            try {
              await File(tileIn).delete();
              await File(tileMask).delete();
              await File(ran.outputPath!).delete();
            } catch (_) {}
          }

          for (var y = 0; y < th; y++) {
            final wy = window[y];
            final rowBase = (oy + y) * w;
            for (var x = 0; x < tw; x++) {
              final weight = wy * window[x];
              final p = restored.getPixel(x, y);
              final i = rowBase + ox + x;
              accR[i] += p.r * weight;
              accG[i] += p.g * weight;
              accB[i] += p.b * weight;
              accW[i] += weight;
            }
          }
        }
      }

      final out = img.Image(width: w, height: h, numChannels: 4);
      for (var y = 0; y < h; y++) {
        for (var x = 0; x < w; x++) {
          final i = y * w + x;
          final srcPx = work.getPixel(x, y);
          if (workMask.getPixel(x, y).r <= 127 || accW[i] <= 0) {
            out.setPixelRgba(x, y, srcPx.r, srcPx.g, srcPx.b, srcPx.a);
          } else {
            out.setPixelRgba(
              x,
              y,
              (accR[i] / accW[i]).round().clamp(0, 255),
              (accG[i] / accW[i]).round().clamp(0, 255),
              (accB[i] / accW[i]).round().clamp(0, 255),
              srcPx.a,
            );
          }
        }
      }

      // Back to the caller's dimensions if the working copy was bounded.
      final finished =
          (out.width == source.width && out.height == source.height)
              ? out
              : img.copyResize(
                  out,
                  width: source.width,
                  height: source.height,
                  interpolation: img.Interpolation.cubic,
                );

      final path = nextOutputPath(inputPath, '_migan');
      await File(path).writeAsBytes(img.encodePng(finished));
      return EditResult(
        ok: true,
        outputPath: path,
        creditsUsed: 3,
        duration: sw.elapsed,
      );
    } catch (e) {
      return EditResult(
        ok: false,
        error: 'ERASE_FAILED: $e',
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

  /// Every tile origin along one axis, ending flush with the far edge.
  static List<int> _tileOrigins(int length, int tile, int stride) {
    if (length <= tile) return const [0];
    final out = <int>[];
    for (var p = 0; p + tile < length; p += stride) {
      if (out.isEmpty || p > out.last) out.add(p);
    }
    final last = length - tile;
    if (out.isEmpty || last > out.last) out.add(last);
    return out;
  }

  /// The photo, unchanged, carrying its text as metadata.
  ///
  /// A search index needs the words to travel with the picture. Written as a
  /// PNG `iTXt` chunk rather than a sidecar file, because a sidecar is separated
  /// from the photo the first time it is uploaded — which is exactly the moment
  /// the text becomes useful.
  ///
  /// `iTXt` rather than `tEXt` because `tEXt` is Latin-1: the `image` package's
  /// encoder throws on any Arabic or Chinese character, and those are half the
  /// labels this tool exists to read.
  Future<EditResult> searchableExport(String inputPath) async {
    final sw = Stopwatch()..start();
    final read = await readLines(inputPath);
    if (!read.ok) {
      return EditResult(ok: false, error: read.error, duration: sw.elapsed);
    }
    if (read.lines.isEmpty) {
      return EditResult(
        ok: false,
        error: 'No text was found in this photo.',
        duration: sw.elapsed,
      );
    }

    final source = await _decode(inputPath);
    if (source == null) {
      return EditResult(
        ok: false,
        error: 'Unable to decode image',
        duration: sw.elapsed,
      );
    }

    final path = nextOutputPath(inputPath, '_searchable');
    await PngMetadata.writeWithText(
        path, source, {'Description': read.plainText});

    return EditResult(
      ok: true,
      outputPath: path,
      creditsUsed: 1,
      duration: sw.elapsed,
      metadata: {'Description': read.plainText},
    );
  }

  // ---------------------------------------------------------------------------
  // Detection
  // ---------------------------------------------------------------------------

  /// Found text regions, in source-image pixels.
  ///
  /// The detector works on a 640x640 copy, so every box is scaled back by the
  /// source-to-640 ratio. That ratio is the exact inverse of the stretch the
  /// bridge applies when it fills the graph's input, which is why a non-square
  /// photo still lands its boxes in the right place.
  Future<({bool ok, String? error, List<OcrBox> regions})> _detect(
    String inputPath,
  ) async {
    final source = await _decode(inputPath);
    if (source == null) {
      return (ok: false, error: 'Unable to decode image', regions: <OcrBox>[]);
    }

    final loadError = await _litert.ensureLoaded(detGraph);
    if (loadError != null) {
      return (ok: false, error: loadError, regions: <OcrBox>[]);
    }

    final raw = await _litert.runTensor(detGraph, inputPath);
    if (!raw.ok || raw.tensor == null) {
      return (
        ok: false,
        error: raw.error ?? 'OCR_DETECT_FAILED',
        regions: <OcrBox>[],
      );
    }

    final data = raw.tensor!.data;
    if (data.length < _detSize * _detSize) {
      return (ok: false, error: 'OCR_DETECT_SHORT', regions: <OcrBox>[]);
    }

    final regions = _components(
      data,
      _detSize,
      _detSize,
      source.width,
      source.height,
    );
    return (ok: true, error: null, regions: regions);
  }

  /// Connected components over the thresholded probability map.
  ///
  /// A flood fill rather than a rectangle scan, because one label is often two
  /// blobs — "500 g" with the g sitting under the 500 — and a bounding box over
  /// both would also cover the product between them.
  List<OcrBox> _components(
    Float32List prob,
    int w,
    int h,
    int sourceWidth,
    int sourceHeight,
  ) {
    final visited = Uint8List(w * h);
    final sx = sourceWidth / w;
    final sy = sourceHeight / h;
    final boxes = <OcrBox>[];
    final stack = <int>[];

    for (var start = 0; start < prob.length; start++) {
      if (visited[start] != 0 || prob[start] < _detThreshold) continue;

      var minX = w, minY = h, maxX = 0, maxY = 0;
      var count = 0;
      var sum = 0.0;

      stack
        ..clear()
        ..add(start);
      visited[start] = 1;

      while (stack.isNotEmpty) {
        final i = stack.removeLast();
        final x = i % w;
        final y = i ~/ w;
        count++;
        sum += prob[i];
        if (x < minX) minX = x;
        if (y < minY) minY = y;
        if (x > maxX) maxX = x;
        if (y > maxY) maxY = y;

        // 8-neighbours: a thin digit's strokes are diagonal from each other, and
        // 4-neighbour connectivity splits one character into two boxes.
        for (var dy = -1; dy <= 1; dy++) {
          final ny = y + dy;
          if (ny < 0 || ny >= h) continue;
          for (var dx = -1; dx <= 1; dx++) {
            final nx = x + dx;
            if (nx < 0 || nx >= w) continue;
            final j = ny * w + nx;
            if (visited[j] != 0 || prob[j] < _detThreshold) continue;
            visited[j] = 1;
            stack.add(j);
          }
        }
      }

      // A handful of pixels is JPEG noise, not text.
      if (count < 24) continue;
      if (sum / count < _regionMeanThreshold) continue;

      final bw = maxX - minX + 1;
      final bh = maxY - minY + 1;
      if (bw < 4 || bh < 4) continue;

      // DB-style unclip: the probability map covers the glyph strokes, not the
      // air around them, so a box drawn tight to it clips the first and last
      // character once the crop is taken.
      final pad = (0.35 * math.min(bw, bh)).clamp(2.0, 24.0);
      final x0 = ((minX - pad) * sx).floor().clamp(0, sourceWidth - 1).toInt();
      final y0 = ((minY - pad) * sy).floor().clamp(0, sourceHeight - 1).toInt();
      final x1 = ((maxX + pad + 1) * sx).ceil().clamp(1, sourceWidth).toInt();
      final y1 = ((maxY + pad + 1) * sy).ceil().clamp(1, sourceHeight).toInt();

      boxes.add(OcrBox(x0, y0, x1 - x0, y1 - y0));
    }

    return boxes;
  }

  // ---------------------------------------------------------------------------
  // Recognition
  // ---------------------------------------------------------------------------

  /// Reads one region. Null when it decodes to nothing.
  Future<OcrLine?> _recognise(
    img.Image source,
    OcrBox box,
    List<String> alphabet,
  ) async {
    final crop = img.copyCrop(
      source,
      x: box.x,
      y: box.y,
      width: box.width,
      height: box.height,
    );
    if (crop.width < 2 || crop.height < 2) return null;

    // Height 48, width by aspect ratio, the rest of the 320-wide line left as
    // black. Squashing the crop to the full width would change every
    // character's aspect ratio and turn a narrow "1" into an "l".
    final scaledWidth =
        (48 * crop.width / crop.height).round().clamp(1, _recWidth);
    final resized = img.copyResize(
      crop,
      width: scaledWidth,
      height: _recHeight,
      interpolation: img.Interpolation.linear,
    );

    final line =
        img.Image(width: _recWidth, height: _recHeight, numChannels: 3);
    img.fill(line, color: img.ColorRgb8(0, 0, 0));
    img.compositeImage(line, resized, dstX: 0, dstY: 0);

    final scratchDir = Directory.systemTemp;
    final lineFile = File(
      '${scratchDir.path}${Platform.pathSeparator}'
      'ocr_line_${DateTime.now().microsecondsSinceEpoch}.png',
    );
    try {
      await lineFile.writeAsBytes(img.encodePng(line));

      final raw = await _litert.runTensor(
        recGraph,
        lineFile.path,
        mean: _recMean,
        std: _recStd,
      );
      if (!raw.ok || raw.tensor == null) return null;

      // `[1,T,C]`: T columns, C characters. T is derived from what actually
      // arrived, because the graph cannot be asked and the declared shape is a
      // placeholder. A float count that is not a whole number of columns means
      // this is not the graph this code was written for.
      final classes = alphabet.length;
      final tensor = raw.tensor!;
      if (tensor.length % classes != 0) return null;
      final steps = tensor.length ~/ classes;
      if (steps <= 0) return null;

      return _ctcDecode(tensor.data, steps, classes, alphabet, box);
    } finally {
      try {
        if (await lineFile.exists()) await lineFile.delete();
      } catch (_) {
        // Best effort: a leftover scratch crop in temp costs nothing.
      }
    }
  }

  /// Greedy CTC: best class per column, collapse runs, drop blanks.
  ///
  /// This is the whole decoding rule, and it is this short because the graph did
  /// the hard part. A beam search would do marginally better on ambiguous
  /// characters but needs a language model; the model's own reference pipeline
  /// uses greedy, and so does this.
  OcrLine? _ctcDecode(
    Float32List logits,
    int steps,
    int classes,
    List<String> alphabet,
    OcrBox box,
  ) {
    final buffer = StringBuffer();
    var previous = -1;
    var scoreSum = 0.0;
    var emitted = 0;

    for (var t = 0; t < steps; t++) {
      final offset = t * classes;

      var best = 0;
      var bestScore = logits[offset];
      for (var c = 1; c < classes; c++) {
        final score = logits[offset + c];
        if (score > bestScore) {
          bestScore = score;
          best = c;
        }
      }

      // 0 is blank. A character repeated across adjacent columns without a blank
      // between is one character, which is what CTC means by a blank — so
      // dropping the blank is not the same as dropping repeated characters.
      if (best != 0 && best != previous) {
        buffer.write(alphabet[best]);
        scoreSum += bestScore;
        emitted++;
      }
      previous = best;
    }

    final text = buffer.toString().trim();
    if (text.isEmpty) return null;

    return OcrLine(
      text: text,
      confidence: emitted == 0 ? 0 : (scoreSum / emitted).clamp(0.0, 1.0),
      box: box,
    );
  }

  // ---------------------------------------------------------------------------
  // Alphabet and plumbing
  // ---------------------------------------------------------------------------

  /// The recogniser's alphabet, loaded once per process.
  ///
  /// Layout, from the model card: index 0 is CTC blank, then the dictionary's
  /// 18383 lines in order, then a space.
  ///
  /// Measured against the shipped `ppocrv5_dict.txt` (74,012 bytes): it holds
  /// exactly 18,383 lines with no CR, so `1 + 18383 + 1 == 18385` matches the
  /// graph's class count and nothing is shifted. The dictionary's first line is
  /// U+3000 IDEOGRAPHIC SPACE rather than an ASCII space, and the trailing entry
  /// here is an ASCII space - that is the model's own convention (`use_space_char`
  /// appends one), not a duplicate. Removing it would shift every index after it
  /// by one and turn every character into its neighbour.
  Future<List<String>?> _alphabet() async {
    if (_alphabetCache != null) return _alphabetCache;

    final path = await _models.readyPath(ModelSpec.ocrDict);
    if (path == null) return null;

    final content = await File(path).readAsString();
    final entries = content.split(RegExp(r'\r?\n'));
    // A trailing newline yields an empty last entry; keeping it would make the
    // alphabet one longer than the graph's class count.
    if (entries.isNotEmpty && entries.last.isEmpty) entries.removeLast();
    if (entries.length + 2 != alphabetSize) return null;

    return _alphabetCache = ['', ...entries, ' '];
  }

  /// Fills [mask] white over [box], with a small margin.
  ///
  /// The margin exists because a detected box follows the strokes: without it
  /// the inpainting leaves a one-pixel dark outline where the antialiased edge
  /// of the glyph was, which reads as a drop shadow of the erased word.
  void _fillBox(img.Image mask, OcrBox box, int width, int height) {
    final margin = math.max(2, (box.height * 0.12).round());
    final x0 = math.max(0, box.x - margin);
    final y0 = math.max(0, box.y - margin);
    final x1 = math.min(width, box.right + margin);
    final y1 = math.min(height, box.bottom + margin);

    for (var y = y0; y < y1; y++) {
      for (var x = x0; x < x1; x++) {
        mask.setPixelRgb(x, y, 255, 255, 255);
      }
    }
  }

  /// Down the page, then across: the order a person reads.
  int _readingOrder(OcrLine a, OcrLine b) {
    final sameRow = (a.box.y - b.box.y).abs() <= (a.box.height / 2);
    return sameRow ? a.box.x - b.box.x : a.box.y - b.box.y;
  }

  Future<img.Image?> _decode(String path) async {
    if (path.trim().isEmpty) return null;
    final file = File(path);
    if (!await file.exists() || await file.length() <= 0) return null;
    return img.decodeImage(await file.readAsBytes());
  }
}

/// The outcome of a detection or recognition pass.
class OcrResult {
  final bool ok;
  final String? error;
  final List<OcrLine> lines;

  const OcrResult.ok(this.lines)
      : ok = true,
        error = null;

  const OcrResult._failure(this.error)
      : ok = false,
        lines = const [];

  factory OcrResult.failure(String error) => OcrResult._failure(error);

  /// One detected line per row, in reading order.
  String get plainText => lines.map((l) => l.text).join('\n');
}
