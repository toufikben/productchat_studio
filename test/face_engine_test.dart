import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:productchat_studio/services/ai/face_engine.dart';
import 'package:productchat_studio/services/ai/litert_service.dart';

/// Builds a flat YuNet output buffer with one planted detection.
///
/// The layout the decoder expects: for each stride, first the classification
/// map, then the objectness map, then 14 values per cell (4 box + 10 landmark).
/// Total cells: (640/8)² + (640/16)² + (640/32)² = 6400 + 1600 + 400.
Float32List _bufferWith({
  required int stride,
  required int row,
  required int col,
  required double score,
  double offsetX = 0.5,
  double offsetY = 0.5,
  double logWidth = 0.0,
  double logHeight = 0.0,
}) {
  const inputSize = 640;
  const perCell = 14;
  const strides = [8, 16, 32];

  final total = <double>[];
  for (final s in strides) {
    final cells = (inputSize ~/ s) * (inputSize ~/ s);
    // cls
    total.addAll(List<double>.filled(cells, 0.0));
    // obj
    total.addAll(List<double>.filled(cells, 0.0));
    // box + landmarks
    total.addAll(List<double>.filled(cells * perCell, 0.0));
  }

  // Wander to the block for the requested stride.
  var offset = 0;
  for (final s in strides) {
    final cols = inputSize ~/ s;
    final cells = cols * cols;
    if (s == stride) {
      final i = row * cols + col;
      total[offset + i] = 1.0; // cls: probability 1
      total[offset + cells + i] = score; // obj: score is the product
      final base = offset + cells * 2 + i * perCell;
      total[base + 0] = offsetX;
      total[base + 1] = offsetY;
      total[base + 2] = logWidth;
      total[base + 3] = logHeight;
      for (var k = 0; k < 5; k++) {
        total[base + 4 + k * 2] = 0.1 * (k + 1);
        total[base + 5 + k * 2] = 0.1 * (k + 1);
      }
      return Float32List.fromList(total);
    }
    offset += cells * 3;
  }
  return Float32List.fromList(total);
}

void main() {
  final engine = FaceEngine();

  group('decode maps a detection back to source pixels', () {
    test('a planted box at stride 8 lands where it was planted', () {
      // Cell (10, 20) at stride 8, offset half a cell, size exp(0)=1 stride.
      // Centre in input px = ((20 + 0.5) * 8, (10 + 0.5) * 8) = (164, 84).
      final buffer = _bufferWith(
        stride: 8,
        row: 10,
        col: 20,
        score: 1.0,
      );

      final faces = engine.decodeForTest(
        buffer,
        sourceWidth: 640,
        sourceHeight: 640,
      );

      expect(faces, hasLength(1));
      final f = faces.first;
      expect(f.centerX, closeTo(164, 2));
      expect(f.centerY, closeTo(84, 2));
      // exp(0) * 8 = 8 px in input space, which at 1:1 is 8 px here.
      expect(f.width, closeTo(8, 2));
      expect(f.height, closeTo(8, 2));
    });

    test('a box scales back to the source resolution', () {
      // The same detection on a 1280x960 photo: the graph still ran at 640, so
      // every coordinate doubles horizontally and grows 1.5x vertically.
      final buffer = _bufferWith(stride: 8, row: 10, col: 20, score: 1.0);

      final faces = engine.decodeForTest(
        buffer,
        sourceWidth: 1280,
        sourceHeight: 960,
      );

      expect(faces, hasLength(1));
      final f = faces.first;
      expect(f.centerX, closeTo(328, 4),
          reason: '164 input px at a 2x scale is 328 source px');
      expect(f.centerY, closeTo(126, 4),
          reason: '84 input px at a 1.5x scale is 126 source px');
    });

    test('a low score is discarded', () {
      final buffer = _bufferWith(stride: 8, row: 10, col: 20, score: 0.1);

      final faces = engine.decodeForTest(
        buffer,
        sourceWidth: 640,
        sourceHeight: 640,
      );

      expect(faces, isEmpty,
          reason: 'a detection under the threshold must not brighten anything');
    });

    test('the box size follows exp(), not the raw value', () {
      // log(w) = log(32/8) = log(4) means 4 strides = 32 px at stride 8. If the
      // decoder used the raw value, the box would be 1.386 px wide.
      final buffer = _bufferWith(
        stride: 8,
        row: 10,
        col: 20,
        score: 1.0,
        logWidth: math.log(4),
        logHeight: math.log(4),
      );

      final faces = engine.decodeForTest(
        buffer,
        sourceWidth: 640,
        sourceHeight: 640,
      );

      expect(faces[0].width, closeTo(32, 2),
          reason: 'width is exp(w) * stride; a raw read gives ~1.4px');
    });

    test('an all-zero buffer returns nothing rather than inventing a face', () {
      final buffer = Float32List(21200);
      final faces = engine.decodeForTest(
        buffer,
        sourceWidth: 640,
        sourceHeight: 640,
      );

      expect(faces, isEmpty);
    });

    test('a truncated buffer is refused, not read past the end', () {
      final buffer = Float32List(100);
      final faces = engine.decodeForTest(
        buffer,
        sourceWidth: 640,
        sourceHeight: 640,
      );

      expect(faces, isEmpty);
    });
  });

  group('the twelve-buffer layout the bridge actually reports', () {
    /// Builds the real YuNet output shape: four heads per stride.
    ///
    /// sizes = [cells, cells, cells*4, cells*10] per stride, stride-major.
    ({Float32List data, List<int> sizes}) twelveBuffers({
      int plantStride = 8,
      int row = 10,
      int col = 20,
      double score = 1.0,
    }) {
      const inputSize = 640;
      final sizes = <int>[];
      final data = <double>[];

      for (final stride in const [8, 16, 32]) {
        final cols = inputSize ~/ stride;
        final cells = cols * cols;
        sizes.addAll([cells, cells, cells * 4, cells * 10]);
        final plant = stride == plantStride;

        // cls
        final cls = List<double>.filled(cells, 0.0);
        if (plant) cls[row * cols + col] = 1.0;
        data.addAll(cls);

        // obj
        final obj = List<double>.filled(cells, 0.0);
        if (plant) obj[row * cols + col] = score;
        data.addAll(obj);

        // box: four values per cell
        final box = List<double>.filled(cells * 4, 0.0);
        if (plant) {
          final b = (row * cols + col) * 4;
          box[b + 0] = 0.5; // centre x offset
          box[b + 1] = 0.5; // centre y offset
          box[b + 2] = math.log(4); // width = 4 * stride
          box[b + 3] = math.log(4);
        }
        data.addAll(box);

        // landmarks: ten values per cell
        final kps = List<double>.filled(cells * 10, 0.0);
        if (plant) {
          final k = (row * cols + col) * 10;
          for (var p = 0; p < 5; p++) {
            kps[k + p * 2] = 0.1 * (p + 1);
            kps[k + p * 2 + 1] = 0.1 * (p + 1);
          }
        }
        data.addAll(kps);
      }

      return (data: Float32List.fromList(data), sizes: sizes);
    }

    test('heads are found by size, not by arrival order', () {
      final layout = twelveBuffers();

      final faces = engine.decodeForTest(
        layout.data,
        sourceWidth: 640,
        sourceHeight: 640,
        sizes: layout.sizes,
      );

      expect(faces, hasLength(1));
      final f = faces.first;
      // Cell (20, 10) at stride 8, offset 0.5: centre = (164, 84).
      expect(f.centerX, closeTo(164, 2));
      expect(f.centerY, closeTo(84, 2));
      expect(f.width, closeTo(32, 2));
    });

    test('a shuffled buffer order decodes the same face', () {
      // The graph's output order is not a contract. Swap cls and obj for the
      // stride-8 pair: the score is their product, so the result must not move.
      final layout = twelveBuffers();
      final cells8 = 6400;
      final swapped = Float32List.fromList(layout.data);

      for (var i = 0; i < cells8; i++) {
        final t = swapped[i];
        swapped[i] = swapped[cells8 + i];
        swapped[cells8 + i] = t;
      }

      final faces = engine.decodeForTest(
        swapped,
        sourceWidth: 640,
        sourceHeight: 640,
        sizes: layout.sizes,
      );

      expect(faces, hasLength(1),
          reason: 'cls and obj are interchangeable: score is cls * obj');
      expect(faces.first.centerX, closeTo(164, 2));
    });

    test('landmarks come from their own buffer, not from inside the box', () {
      final layout = twelveBuffers();

      final faces = engine.decodeForTest(
        layout.data,
        sourceWidth: 640,
        sourceHeight: 640,
        sizes: layout.sizes,
      );

      final l = faces.first.landmarks;
      expect(l, hasLength(5));
      // Planted at (0.1,0.1)..(0.5,0.5) offsets from the centre cell.
      expect(l[0].x, closeTo((164 + 0.1 * 8), 2));
      expect(l[4].y, closeTo((84 + 0.5 * 8), 2));
    });

    test('the sizes list is trusted over the flat layout when both fit', () {
      // Both decoders would accept this buffer, so if the size path were not
      // taken the counts below would not line up and no face would be found.
      final layout = twelveBuffers();

      expect(layout.sizes, hasLength(12),
          reason: 'four heads times three strides');
      expect(layout.sizes.reduce((a, b) => a + b), layout.data.length);

      final faces = engine.decodeForTest(
        layout.data,
        sourceWidth: 640,
        sourceHeight: 640,
        sizes: layout.sizes,
      );
      expect(faces, isNotEmpty);
    });
  });

  group('landmarks come back in source pixels', () {
    test('five points are returned, inside the source frame', () {
      final buffer = _bufferWith(stride: 8, row: 10, col: 20, score: 1.0);

      final faces = engine.decodeForTest(
        buffer,
        sourceWidth: 640,
        sourceHeight: 640,
      );

      expect(faces.first.landmarks, hasLength(5),
          reason: 'YuNet returns two eyes, a nose and two mouth corners');
      for (final p in faces.first.landmarks) {
        expect(p.x, greaterThanOrEqualTo(0));
        expect(p.y, greaterThanOrEqualTo(0));
      }
    });
  });

  group('overlapping detections collapse to one face', () {
    test('the same face at two strides is kept once', () {
      // Plant the identical detection at stride 8 and stride 16. At stride 16
      // the cell is twice as large, so row 5 / col 10 is the same place.
      const inputSize = 640;
      const perCell = 14;
      const strides = [8, 16, 32];

      final total = <double>[];
      for (final s in strides) {
        final cells = (inputSize ~/ s) * (inputSize ~/ s);
        total.addAll(List<double>.filled(cells, 0.0));
        total.addAll(List<double>.filled(cells, 0.0));
        total.addAll(List<double>.filled(cells * perCell, 0.0));
      }

      void plant(
        int stride,
        int row,
        int col,
        double score, {
        double offsetX = 0.5,
        double offsetY = 0.5,
      }) {
        var offset = 0;
        for (final s in strides) {
          final cols = inputSize ~/ s;
          final cells = cols * cols;
          if (s == stride) {
            final i = row * cols + col;
            total[offset + i] = 1.0;
            total[offset + cells + i] = score;
            final base = offset + cells * 2 + i * perCell;
            total[base + 0] = offsetX;
            total[base + 1] = offsetY;
            // 32 px wide at stride 8 == 2 cells at stride 16.
            total[base + 2] = math.log(stride == 8 ? 4.0 : 2.0);
            total[base + 3] = math.log(stride == 8 ? 4.0 : 2.0);
            return;
          }
          offset += cells * 3;
        }
      }

      // Both heads must land on the SAME centre or the test proves nothing:
      // two boxes 28px apart overlap by 6% and NMS correctly keeps both.
      //
      // Stride 8, cell (20,10), offset 0.5 -> centre (164, 84).
      // Stride 16 needs col + 0.25 = 164/16 = 10.25, row + 0.25 = 84/16 = 5.25.
      plant(8, 10, 20, 1.0);
      plant(16, 5, 10, 0.9, offsetX: 0.25, offsetY: 0.25);

      final faces = engine.decodeForTest(
        Float32List.fromList(total),
        sourceWidth: 640,
        sourceHeight: 640,
      );

      expect(faces, hasLength(1),
          reason: 'two heads seeing one face must not brighten it twice, '
              'which would make the lift visibly uneven');
    });
  });

  group('a face pass reports why it could not run', () {
    late Directory dir;
    late File photo;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('face_engine_test_');
      photo = File('${dir.path}/photo.png');
      await photo.writeAsBytes(img.encodePng(img.Image(width: 32, height: 32)));
    });

    tearDown(() async {
      if (await dir.exists()) await dir.delete(recursive: true);
    });

    test('MODEL_NOT_READY propagates to brightenFaces, not NO_FACE_FOUND',
        () async {
      // The missing 256KB YuNet file used to come back as an empty detection
      // list, so the screen said "no face" and OperationGate never saw the
      // token that triggers the just-in-time install.
      const missing =
          'MODEL_NOT_READY: download Light & Shape in Settings → Model packs';
      final engine = FaceEngine(
        litert: _ScriptedLitert((ok: false, error: missing, tensor: null)),
      );

      final detection = await engine.detect(photo.path);
      expect(detection.ok, isFalse);
      expect(detection.error, missing);
      expect(detection.faces, isEmpty);

      final result = await engine.brightenFaces(photo.path);
      expect(result.ok, isFalse);
      expect(result.error, missing);
      expect(result.error!.startsWith('MODEL_NOT_READY'), isTrue);
    });

    test('an empty tensor reports OUTPUT_INVALID instead of "no face"',
        () async {
      final engine = FaceEngine(
        litert: _ScriptedLitert((
          ok: true,
          error: null,
          tensor: LitertTensor(
            data: Float32List(0),
            shape: const [0],
          ),
        )),
      );

      final result = await engine.brightenFaces(photo.path);
      expect(result.ok, isFalse);
      expect(result.error, 'OUTPUT_INVALID');
    });

    test('a graph that ran and saw nobody still says NO_FACE_FOUND', () async {
      final engine = FaceEngine(
        litert: _ScriptedLitert((
          ok: true,
          error: null,
          tensor: LitertTensor(
            data: Float32List.fromList(List<double>.filled(21200, 0)),
            shape: const [1, 21200],
          ),
        )),
      );

      final detection = await engine.detect(photo.path);
      expect(detection.ok, isTrue);
      expect(detection.faces, isEmpty);

      final result = await engine.brightenFaces(photo.path);
      expect(result.ok, isFalse);
      expect(result.error, 'NO_FACE_FOUND');
    });
  });
}

class _ScriptedLitert extends LitertService {
  _ScriptedLitert(this.response);

  final ({bool ok, String? error, LitertTensor? tensor}) response;

  @override
  Future<({bool ok, String? error, LitertTensor? tensor})> runTensor(
    LitertGraph graph,
    String inputPath, {
    List<double>? mean,
    List<double>? std,
    int? height,
    int? width,
  }) async =>
      response;
}
