import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

import '../../models/edit_request.dart';
import '../model_manager.dart';
import '../output_paths.dart';
import 'litert_service.dart';

/// A face YuNet found, in source-image pixels.
class DetectedFace {
  final int x, y, width, height;

  /// The five landmarks: right eye, left eye, nose tip, right mouth corner,
  /// left mouth corner. In source pixels.
  final List<({double x, double y})> landmarks;

  /// How sure the detector is, 0..1.
  final double score;

  const DetectedFace({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.landmarks,
    required this.score,
  });

  int get centerX => x + width ~/ 2;
  int get centerY => y + height ~/ 2;

  /// Half the face's diagonal - a radius that contains the whole face.
  ///
  /// A face box in YuNet is tight around the features; brightening only that
  /// rectangle leaves a hard edge at the jaw and hairline. A circle is the right
  /// shape for the falloff, and the radius must cover the corners or the falloff
  /// clips the box.
  double get radius => math.sqrt(width * width + height * height) / 2;
}

/// The outcome of one face-detection pass.
///
/// [error] is non-null when the detector could not run at all - most importantly
/// `MODEL_NOT_READY` when YuNet is not installed, which `OperationGate` needs
/// to see so it can install the 256KB pack and retry. An empty [faces] with a
/// null [error] means the graph ran and found nobody.
class FaceDetection {
  final List<DetectedFace> faces;
  final String? error;

  const FaceDetection({this.faces = const [], this.error});

  bool get ok => error == null;
}

/// Finds faces, and brightens them without touching the rest of the photo.
///
/// ## Why the face specifically
///
/// A portrait shot on a phone is usually lit from above: the forehead is bright
/// and the eyes, cheeks and chin are in shadow that the camera exposes for the
/// highlights. The result is a face nobody recognises as themselves. Global
/// brightening makes the background blow out before the face comes up; local
/// brightening is the only fix, and it needs to know where the face is.
///
/// ## Why this is not a segmentation model
///
/// Selfie-multiclass-segmentation (16MB) would also work, and it is in the
/// catalogue. But a face detector answers the question with 256KB and gives
/// landmarks, which the falloff needs. The segmentation model's advantage - a
/// mask that follows hair - is worth 16MB only when the operation is a cut-out
/// or a background blur; for a brightness lift around a face, an ellipse on a
/// detected box is the same picture.
///
/// ## The graph
///
/// YuNet takes `[1,3,640,640]` in **BGR bytes, 0..255, no normalisation**, and
/// returns 12 tensors: for each of strides 8, 16 and 32, a classification map,
/// an objectness map and a box/landmark map. Score is `cls * obj`; the box is
/// centre plus `exp(wh) * stride`. Getting this wrong does not throw - it
/// returns boxes in the wrong places - which is why the decode below is written
/// against the reference pipeline rather than guessed.
class FaceEngine {
  /// Score under which a detection is discarded.
  ///
  /// 0.6 rather than YuNet's default 0.9: a seller's photo is taken at arm's
  /// length with soft focus, and the reference pipeline's threshold is tuned for
  /// faces filling the frame. A missed face is worse than a false one here,
  /// because a false positive only brightens a corner that was probably shadowed
  /// anyway.
  static const double scoreThreshold = 0.6;

  /// NMS overlap above which the weaker of two boxes is dropped. The three
  /// stride heads all see the same face at different scales.
  static const double nmsThreshold = 0.3;

  final LitertService _litert;

  FaceEngine({LitertService? litert})
      : _litert = litert ?? LitertService.shared;

  /// Detects faces in [imagePath], in source pixels.
  ///
  /// A failure to run the graph is carried in [FaceDetection.error] and never
  /// collapsed into an empty list: empty means "the detector ran and found
  /// nobody". Swallowing the error made a missing YuNet pack surface as
  /// NO_FACE_FOUND, so `OperationGate` never recognised `MODEL_NOT_READY` and
  /// declined to install the 256KB file the operation needed.
  Future<FaceDetection> detect(String imagePath) async {
    final decoded = img.decodeImage(await File(imagePath).readAsBytes());
    if (decoded == null) {
      return const FaceDetection(error: 'DECODE_FAILED');
    }

    final result = await _litert.runTensor(
      _graph(),
      imagePath,
      // YuNet is fully convolutional and handles any size that is a multiple of
      // 32. 640 is what the reference uses; a smaller input loses small faces,
      // a larger one costs time for no gain on a phone photo.
      height: 640,
      width: 640,
    );
    if (!result.ok) {
      return FaceDetection(error: result.error ?? 'INFERENCE_FAILED');
    }
    final tensor = result.tensor;
    if (tensor == null || tensor.data.isEmpty) {
      return const FaceDetection(error: 'OUTPUT_INVALID');
    }

    return FaceDetection(
      faces: _decode(
        tensor.data,
        sourceWidth: decoded.width,
        sourceHeight: decoded.height,
        inputSize: 640,
        sizes: tensor.sizes,
      ),
    );
  }

  /// Lifts the brightness of every detected face, leaving the rest untouched.
  ///
  /// Returns the original size. The work happens on a downscaled copy only when
  /// the photo is larger than the work edge, because a brightness curve is smooth
  /// and resampling it does not lose the thing being applied.
  Future<EditResult> brightenFaces(
    String inputPath, {
    double amount = 0.5,
  }) async {
    final sw = Stopwatch()..start();

    final detection = await detect(inputPath);
    if (detection.error != null) {
      return EditResult(
        ok: false,
        error: detection.error,
        duration: sw.elapsed,
      );
    }
    final detected = detection.faces;
    if (detected.isEmpty) {
      return EditResult(
        ok: false,
        error: 'NO_FACE_FOUND',
        duration: sw.elapsed,
      );
    }

    // Drop spurious detections: YuNet at 0.6 also fires on wall
    // texture, and each false box lifts its own little circle -
    // measured on the schoolboy fixture as a field of bright spots
    // across the background, lifting the wall MORE than the face.
    // A size-relative filter backfired (a giant false box set the
    // scale and nearly filtered the real face out), so filter by
    // score instead: keep detections within 15% of the best score -
    // real faces score near the top, texture false positives sit at
    // the 0.6 floor. (face_light uses the selfie segmenter, not
    // YuNet, and is unaffected.)
    final topScore = detected.map((f) => f.score).reduce(math.max);
    final faces = detected.where((f) => f.score >= topScore * 0.85).toList();
    if (faces.isEmpty) {
      return EditResult(
        ok: false,
        error: 'NO_FACE_FOUND',
        duration: sw.elapsed,
      );
    }

    final sourceBytes = await File(inputPath).readAsBytes();
    final source = img.decodeImage(sourceBytes);
    if (source == null) {
      return EditResult(
          ok: false, error: 'DECODE_FAILED', duration: sw.elapsed);
    }

    final safe = amount.clamp(0.0, 1.0).toDouble();
    // The lift loops over every pixel (plus a sqrt per in-box pixel). On the
    // UI isolate that ANR-kills the app on hi-res portraits - measured on
    // device: input dispatch timed out after 10s during brighten (exit-info
    // reason ANR), freezing the Working dialog until the system killed the
    // process. Same treatment as PortraitEngine: background isolate.
    final png = await compute(_applyLiftIsolate, <String, Object>{
      'source': sourceBytes,
      'faces': <List<double>>[
        for (final f in faces)
          <double>[f.centerX.toDouble(), f.centerY.toDouble(), f.radius],
      ],
      'amount': safe,
    });

    final path = nextOutputPath(inputPath, '_faces');
    await File(path).writeAsBytes(png, flush: true);

    return EditResult(
      ok: true,
      outputPath: path,
      creditsUsed: 1,
      duration: sw.elapsed,
      metadata: {'faces': faces.length.toString()},
    );
  }

  /// Decodes YuNet's outputs into boxes in source pixels.
  ///
  /// Exposed for testing: the arithmetic is the part that fails silently.
  List<DetectedFace> decodeForTest(
    List<double> numbers, {
    required int sourceWidth,
    required int sourceHeight,
    int inputSize = 640,
    List<int> sizes = const [],
  }) =>
      _decode(
        numbers,
        sourceWidth: sourceWidth,
        sourceHeight: sourceHeight,
        inputSize: inputSize,
        sizes: sizes,
      );

  /// ## Why the heads are found by size
  ///
  /// YuNet emits four heads per stride - classification, objectness, box,
  /// landmark - across three strides, so twelve buffers arrive. LiteRT exposes
  /// neither names nor shapes, and the graph's output order is an implementation
  /// detail that can change between exports. What is stable is the element
  /// count: at stride s the grid has (640/s)² cells, so a cls or obj head is
  /// exactly that many values and the box/landmark head is four times it. That
  /// makes each head identifiable from its own size alone.
  ///
  /// Reading them in arrival order would work today and break silently on the
  /// next export: the decoder would multiply a box map by an objectness map,
  /// get plausible small numbers, and find no faces without reporting anything.
  List<DetectedFace> _decode(
    List<double> numbers, {
    required int sourceWidth,
    required int sourceHeight,
    required int inputSize,
    List<int> sizes = const [],
  }) {
    // Each stride has four heads: cls and obj at one value per cell, box at
    // four, landmarks at ten.
    const boxValues = 4;
    const landmarkValues = 10;
    const perCell = boxValues + landmarkValues;

    // Positions within `numbers` where each head starts, resolved from `sizes`
    // when the bridge reported them. Without sizes the buffers are assumed to
    // arrive stride-major in cls, obj, box order with landmarks folded into box,
    // which is the older single-buffer layout.
    final heads = <({
      int stride,
      int cells,
      int cls,
      int obj,
      int box,
      int boxStride,
      int? landmarks
    })>[];

    var cursor = 0;
    if (sizes.length == 12) {
      // Head-major pattern (measured on the current export, Dec 2026):
      // the twelve buffers arrive grouped by head kind - three cls
      // (strides 8/16/32), three obj, three box, three landmarks -
      // NOT stride-major. The windowed search below assumes
      // stride-major and finds no complete head set in this layout,
      // silently falling through to the legacy single-buffer decode
      // and its garbage boxes (bright spots across the background).
      // When the sizes match the head-major pattern exactly, assign
      // by group position instead.
      final cellsOf = <int>[
        for (final s in const [8, 16, 32]) (inputSize ~/ s) * (inputSize ~/ s),
      ];
      final headMajor = <int>[
        cellsOf[0],
        cellsOf[1],
        cellsOf[2],
        cellsOf[0],
        cellsOf[1],
        cellsOf[2],
        cellsOf[0] * boxValues,
        cellsOf[1] * boxValues,
        cellsOf[2] * boxValues,
        cellsOf[0] * landmarkValues,
        cellsOf[1] * landmarkValues,
        cellsOf[2] * landmarkValues,
      ];
      var patternMatches = true;
      for (var i = 0; i < 12; i++) {
        if (sizes[i] != headMajor[i]) patternMatches = false;
      }
      if (patternMatches) {
        final startsHM = <int>[];
        var cur = 0;
        for (final s in sizes) {
          startsHM.add(cur);
          cur += s;
        }
        for (var si = 0; si < 3; si++) {
          heads.add((
            stride: const [8, 16, 32][si],
            cells: cellsOf[si],
            cls: startsHM[si],
            obj: startsHM[3 + si],
            box: startsHM[6 + si],
            boxStride: boxValues,
            landmarks: startsHM[9 + si],
          ));
        }
      }
    }
    if (heads.isEmpty && sizes.length == 12) {
      // Walk the reported buffers, grouping by element count. A stride's cls and
      // obj are both `cells`; its box is `cells * 4`; its landmarks `cells * 10`.
      final starts = <int>[];
      for (final s in sizes) {
        starts.add(cursor);
        cursor += s;
      }

      // Sizes alone are ambiguous: stride 32 has 400 cells, so its box head is
      // 1600 values - exactly the cell count of stride 16. Matching by size
      // globally therefore assigns stride 16's cls to stride 32's box. The
      // stride windows partition the buffer, so each head is searched for only
      // within its own window, and the ambiguity disappears.
      final perStride = sizes.length ~/ 3;
      for (var si = 0; si < 3; si++) {
        final stride = const [8, 16, 32][si];
        final cols = inputSize ~/ stride;
        final cells = cols * cols;
        final from = si * perStride;
        final to = from + perStride;

        int? cls, obj, box, kps;
        for (var i = from; i < to; i++) {
          final n = sizes[i];
          if (n == cells) {
            // The score is cls * obj and multiplication commutes, so which of
            // the two `cells` buffers arrives first does not matter.
            if (cls == null) {
              cls = i;
            } else if (obj == null) {
              obj = i;
            }
          } else if (n == cells * boxValues) {
            box = i;
          } else if (n == cells * landmarkValues) {
            kps = i;
          }
        }
        if (cls == null || obj == null || box == null) continue;
        heads.add((
          stride: stride,
          cells: cells,
          cls: starts[cls],
          obj: starts[obj],
          box: starts[box],
          boxStride: boxValues,
          // Landmarks are optional: the box is enough to brighten a face, and
          // some exports fold them into the box head.
          landmarks: kps == null ? null : starts[kps],
        ));
      }
    }

    if (heads.isEmpty) {
      // Legacy single-buffer layout: three blocks per stride, with the ten
      // landmark values interleaved after each cell's four box values, so the
      // box head advances 14 per cell rather than 4.
      var offset = 0;
      for (final stride in const [8, 16, 32]) {
        final cols = inputSize ~/ stride;
        final cells = cols * cols;
        if (offset + cells * 3 > numbers.length) return const [];
        heads.add((
          stride: stride,
          cells: cells,
          cls: offset,
          obj: offset + cells,
          box: offset + cells * 2,
          boxStride: perCell,
          landmarks: null,
        ));
        offset += cells * 3;
      }
    } else {
      // Sizes were reported; make sure the concatenation actually holds them.
      final needed = heads
          .map((h) => h.box + h.cells * h.boxStride)
          .reduce((a, b) => a > b ? a : b);
      if (needed > numbers.length) return const [];
    }

    final candidates = <DetectedFace>[];
    final sx = sourceWidth / inputSize;
    final sy = sourceHeight / inputSize;

    for (final head in heads) {
      final stride = head.stride;
      final cols = inputSize ~/ stride;
      final rows = inputSize ~/ stride;
      final cells = head.cells;

      for (var r = 0; r < rows; r++) {
        for (var c = 0; c < cols; c++) {
          final i = r * cols + c;
          // YuNet's heads are already sigmoid-activated in the graph, so the
          // values are probabilities and multiplying them is the reference
          // score. Applying a sigmoid here would compress every score towards
          // 0.5 and either lose every face or accept every cell.
          final score = numbers[head.cls + i] * numbers[head.obj + i];
          if (score < scoreThreshold) continue;

          final base = head.box + i * head.boxStride;
          if (base + boxValues > numbers.length) continue;

          // The offset is the stride's own cell size, not 1: predictions are in
          // feature-map units and must be scaled back to input pixels.
          final cx = (c + numbers[base + 0]) * stride;
          final cy = (r + numbers[base + 1]) * stride;
          // Width and height are log-scaled in the reference; exp() is what
          // turns them into a size. A raw value here gives boxes a few pixels
          // wide on every face.
          final w = math.exp(numbers[base + 2]) * stride;
          final h = math.exp(numbers[base + 3]) * stride;

          final x = (cx - w / 2) * sx;
          final y = (cy - h / 2) * sy;
          final scaledW = w * sx;
          final scaledH = h * sy;

          if (scaledW < 8 || scaledH < 8) continue;

          final landmarks = <({double x, double y})>[];
          final kpsBase = head.landmarks;
          if (kpsBase != null) {
            final at = kpsBase + i * landmarkValues;
            if (at + landmarkValues <= numbers.length) {
              for (var k = 0; k < 5; k++) {
                landmarks.add((
                  x: (cx + numbers[at + k * 2] * stride) * sx,
                  y: (cy + numbers[at + k * 2 + 1] * stride) * sy,
                ));
              }
            }
          } else {
            // Legacy layout keeps the ten landmark values inside the box head,
            // after the four box values.
            for (var k = 0; k < 5; k++) {
              landmarks.add((
                x: (cx + numbers[base + 4 + k * 2] * stride) * sx,
                y: (cy + numbers[base + 5 + k * 2] * stride) * sy,
              ));
            }
          }

          candidates.add(DetectedFace(
            x: x.round().clamp(0, sourceWidth - 1),
            y: y.round().clamp(0, sourceHeight - 1),
            width: scaledW.round().clamp(1, sourceWidth),
            height: scaledH.round().clamp(1, sourceHeight),
            landmarks: landmarks,
            score: score,
          ));
        }
      }
      // Silence the unused warning for the local that documents the grouping.
      assert(cells > 0);
    }

    return _nms(candidates);
  }

  /// Drops boxes that overlap a stronger one. The three strides detect the same
  /// face at three scales, so without this a single face is brightened three
  /// times and the lift is visibly uneven.
  List<DetectedFace> _nms(List<DetectedFace> boxes) {
    final sorted = [...boxes]..sort((a, b) => b.score.compareTo(a.score));
    final kept = <DetectedFace>[];

    for (final candidate in sorted) {
      var overlaps = false;
      for (final winner in kept) {
        if (_iou(candidate, winner) > nmsThreshold) {
          overlaps = true;
          break;
        }
      }
      if (!overlaps) kept.add(candidate);
    }
    return kept;
  }

  double _iou(DetectedFace a, DetectedFace b) {
    final ax2 = a.x + a.width, ay2 = a.y + a.height;
    final bx2 = b.x + b.width, by2 = b.y + b.height;

    final ix = math.max(0, math.min(ax2, bx2) - math.max(a.x, b.x));
    final iy = math.max(0, math.min(ay2, by2) - math.max(a.y, b.y));
    final intersection = ix * iy;
    if (intersection == 0) return 0;

    final union = a.width * a.height + b.width * b.height - intersection;
    return union <= 0 ? 0 : intersection / union;
  }

  LitertGraph _graph() {
    // `runTensor` resolves the on-disk path from the spec itself, so the graph
    // only has to describe the tensor contract.
    return const LitertGraph(
      id: 'yunet',
      spec: ModelSpec.yuNet,
      // NCHW [1,3,640,640]. YuNet's reference pipeline uses NCHW.
      inputShape: const [1, 3, 640, 640],
      inputLayout: 'nchw',
      // Twelve outputs of different shapes arrive as one flat buffer, so the
      // shape declared here is a placeholder: the decoder locates each stride
      // head by its offset in the sequence, which is the only structure the
      // bridge can report.
      outputShape: const [1, 21200],
      inputColor: 'bgr',
      inputScale: 1.0,
    );
  }
}

/// The lift itself, for a background isolate. Faces arrive as
/// `[centerX, centerY, radius]` triples in source pixels.
///
/// A gamma lift, not a multiply: multiplying a shadowed face by 1.4 clips
/// the forehead first (already correctly exposed) and leaves the eyes
/// dark; gamma raises the dark end more than the bright end. Each face
/// contributes a weight that is 1 at the centre and 0 at its radius,
/// combined by maximum (summing makes overlapping circles patchy).
img.Image _applyLiftTop(
  img.Image source,
  List<List<double>> faces,
  double amount,
) {
  final out = img.Image(
    width: source.width,
    height: source.height,
    numChannels: source.numChannels,
  );

  final gamma = 1.0 / (1.0 + amount * 1.2);
  final lifted = Uint8List(256);
  for (var v = 0; v < 256; v++) {
    lifted[v] =
        (255.0 * math.pow(v / 255.0, gamma)).round().clamp(0, 255).toInt();
  }

  var minX = source.width, minY = source.height, maxX = 0, maxY = 0;
  for (final f in faces) {
    final r = f[2].ceil();
    minX = math.min(minX, f[0].toInt() - r);
    minY = math.min(minY, f[1].toInt() - r);
    maxX = math.max(maxX, f[0].toInt() + r);
    maxY = math.max(maxY, f[1].toInt() + r);
  }
  minX = math.max(0, minX);
  minY = math.max(0, minY);
  maxX = math.min(source.width, maxX);
  maxY = math.min(source.height, maxY);

  for (var y = 0; y < source.height; y++) {
    for (var x = 0; x < source.width; x++) {
      final p = source.getPixel(x, y);

      var weight = 0.0;
      if (x >= minX && x <= maxX && y >= minY && y <= maxY) {
        for (final f in faces) {
          final dx = x - f[0];
          final dy = y - f[1];
          final r = f[2];
          if (r <= 0) continue;
          final d = math.sqrt(dx * dx + dy * dy) / r;
          if (d >= 1) continue;
          // Smoothstep, so the edge of the lift is not a visible circle.
          final t = 1 - d;
          final w = t * t * (3 - 2 * t);
          if (w > weight) weight = w;
        }
      }

      if (weight <= 0) {
        out.setPixelRgba(
          x,
          y,
          p.r.toInt(),
          p.g.toInt(),
          p.b.toInt(),
          source.numChannels == 4 ? p.a.toInt() : 255,
        );
        continue;
      }

      // Blend by the spatial weight only. The gamma curve above already
      // encodes `amount`; multiplying by amount again double-attenuated
      // the lift (measured: face ROI +4/255 at the old defaults, where
      // the curve alone promised +30 at the centre).
      final w = weight;
      final r = p.r.toInt();
      final g = p.g.toInt();
      final b = p.b.toInt();

      out.setPixelRgba(
        x,
        y,
        (r + (lifted[r] - r) * w).round().clamp(0, 255).toInt(),
        (g + (lifted[g] - g) * w).round().clamp(0, 255).toInt(),
        (b + (lifted[b] - b) * w).round().clamp(0, 255).toInt(),
        source.numChannels == 4 ? p.a.toInt() : 255,
      );
    }
  }
  return out;
}

/// Isolate entry for the face lift (see FaceEngine.brightenFaces).
Uint8List _applyLiftIsolate(Map<String, Object> args) {
  final source = img.decodeImage(args['source']! as Uint8List)!;
  final faces = (args['faces']! as List<List<double>>);
  final amount = args['amount']! as double;
  final out = _applyLiftTop(source, faces, amount);
  return Uint8List.fromList(img.encodePng(out));
}
