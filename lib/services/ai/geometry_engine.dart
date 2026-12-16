import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../../models/edit_request.dart';
import '../model_manager.dart';
import '../output_paths.dart';
import 'litert_service.dart';

/// A straight line segment found in the 512-space the detector works in.
///
/// Kept as doubles rather than rounded to ints because the horizon estimate
/// averages many of these and rounding first would bias the result by up to
/// half a pixel per segment - which is a visible tilt at the end of a long
/// average.
class DetectedLine {
  final double x0, y0, x1, y1;

  /// The detector's own confidence for this segment, highest first.
  final double score;

  const DetectedLine(this.x0, this.y0, this.x1, this.y1, this.score);

  double get dx => x1 - x0;
  double get dy => y1 - y0;
  double get length => math.sqrt(dx * dx + dy * dy);

  /// Angle in degrees, normalised to (-90, 90].
  ///
  /// A line and its reverse are the same line, so a segment detected from
  /// right to left would otherwise report an angle 180° away from the same
  /// segment detected left to right and drag every average toward zero.
  double get angleDegrees {
    var deg = math.atan2(dy, dx) * 180.0 / math.pi;
    while (deg <= -90) {
      deg += 180;
    }
    while (deg > 90) {
      deg -= 180;
    }
    return deg;
  }

  @override
  String toString() => 'DetectedLine(${x0.toStringAsFixed(1)},'
      '${y0.toStringAsFixed(1)}) -> (${x1.toStringAsFixed(1)},'
      '${y1.toStringAsFixed(1)}) @${score.toStringAsFixed(2)}';
}

/// The dominant geometry a photo's straight lines agree on.
///
/// Both public features here are the same question asked twice: do the lines
/// in this picture share a direction, and does that direction match the frame?
/// A product photographed flat on a table has a horizon; a document held up
/// has four borders that converge. When the lines agree, the disagreement is a
/// measurement and can be corrected. When they do not, there is nothing to
/// correct and guessing would crop the product.
class FrameGeometry {
  /// Rotation that would make the dominant line set level, in degrees.
  ///
  /// Positive means the picture must be turned clockwise to level it.
  final double tiltDegrees;

  /// How much of the detected line length agrees with [tiltDegrees], 0..1.
  ///
  /// Low confidence is not a failure - it is the honest answer for a photo
  /// with no straight structure in it, and the caller must not rotate those.
  final double confidence;

  /// Total length of the segments that were trusted, in 512-space pixels.
  final double agreedLength;

  /// The four corners of the detected quadrilateral, in 512-space, ordered
  /// top-left, top-right, bottom-right, bottom-left.
  ///
  /// Null when the lines do not form a plausible quadrilateral - which is the
  /// common case and must be reported as such rather than approximated with a
  /// rectangle.
  final List<PointD>? quad;

  /// True when the agreed group is the near-vertical one. The 512-square
  /// stretch transforms a horizontal deviation and a vertical deviation
  /// in opposite directions (see autoStraighten), so the caller needs to
  /// know which axis dominated before un-stretching the angle.
  final bool dominantVertical;

  const FrameGeometry({
    required this.tiltDegrees,
    required this.confidence,
    required this.agreedLength,
    this.quad,
    this.dominantVertical = false,
  });

  /// Whether this geometry is strong enough to act on.
  ///
  /// The thresholds are deliberately conservative. A wrong auto-straighten is
  /// visible instantly and destroys the framing the seller chose; a refused
  /// one costs nothing but a tap.
  bool get isActionable => confidence >= 0.35 && agreedLength >= 120;

  bool get hasQuad => quad != null;

  static const empty = FrameGeometry(
    tiltDegrees: 0,
    confidence: 0,
    agreedLength: 0,
  );

  @override
  String toString() => 'FrameGeometry(tilt ${tiltDegrees.toStringAsFixed(2)}°, '
      'conf ${confidence.toStringAsFixed(2)}, '
      'length ${agreedLength.toStringAsFixed(0)}, '
      'quad ${quad == null ? "none" : "yes"})';
}

class PointD {
  final double x, y;
  const PointD(this.x, this.y);
  @override
  String toString() => '(${x.toStringAsFixed(1)},${y.toStringAsFixed(1)})';
}

/// Straightens and squares photos using detected straight lines.
///
/// ## Why line detection rather than edge detection
///
/// A product photo is mostly curves - bottles, boxes with rounded corners,
/// fruit, fabric. An edge detector answers "where does brightness change",
/// which on a product is everywhere: the label, the highlight, the shadow
/// under it. Lines are a much narrower claim. Asking for straight segments
/// throws away every curved edge by construction, so what remains is the
/// structure a seller actually composed against: the table edge, the door
/// frame, the sheet of paper, the shelf.
///
/// ## The two features are one measurement
///
/// [autoStraighten] rotates by the median angle of the detected lines.
/// [perspectiveFix] takes the four extreme lines and warps the quadrilateral
/// they bound onto the rectangle you asked for. Both start from the same
/// detection, so a photo that cannot be straightened reliably also cannot be
/// squared reliably, and neither will pretend otherwise.
class GeometryEngine {
  /// The graph's fixed contract, from the model card.
  ///
  /// 512x512 is not a resize the graph tolerates - the spatial dimensions are
  /// fixed at export. The fourth channel is a constant, not data.
  static const _inputSize = 512;

  /// The detector's output is half resolution: 512 in, 256 out.
  static const _mapSize = 256;

  /// Detector rescores at this sigmoid value, per the model card.
  static const _centerThreshold = 0.10;

  /// Segments shorter than this in 512-space are dropped. The card's own
  /// reference decode uses 20 after doubling, i.e. 10 in 256-space.
  static const _minSegment = 20.0;

  /// The card's ceiling on how many centres to even consider.
  static const _maxCandidates = 200;

  final LitertService _litert;

  GeometryEngine({LitertService? litert})
      : _litert = litert ?? LitertService.shared;

  /// The line detector graph.
  ///
  /// No `inputMean`/`inputStd`: the card specifies a flat `(x/127.5) - 1`
  /// scale, which is what the bridge produces when no normalisation is given.
  /// Supplying ImageNet statistics here would run and return lines, just the
  /// wrong ones.
  static const graph = LitertGraph(
    id: 'mlsd',
    spec: ModelSpec.mlsd,
    inputShape: [1, 4, _inputSize, _inputSize],
    outputShape: [1, 9, _mapSize, _mapSize],
    inputLayout: 'nchw',
    output: LitertOutput.signed,
    // Segments are decoded on the host from the raw map; nothing here wants a
    // rendered picture, so the output is read as a tensor.
    restoreSize: false,
  );

  /// Detects line segments in [inputPath] and returns them in 512-space.
  ///
  /// Empty on failure, which the caller cannot distinguish from "this picture
  /// has no straight lines" - by design, because both mean the same thing to
  /// it: do not act.
  Future<List<DetectedLine>> detectLines(String inputPath) async {
    final run = await _litert.runTensor(graph, inputPath);
    if (!run.ok || run.tensor == null) return const [];

    final data = run.tensor!.data;
    // 9 channels: centre, 4 displacement pairs, 4 more the card does not use
    // for decoding. The stride is derived from the real float count because a
    // dynamic axis can make the declared shape wrong.
    const channels = 9;
    final plane = _mapSize * _mapSize;
    final expected = channels * plane;
    if (data.length < expected) return const [];

    // Channel 0 is the line-centre logit map.
    final centre = Float32List(plane);
    for (var i = 0; i < plane; i++) {
      centre[i] = 1.0 / (1.0 + math.exp(-data[i].toDouble()));
    }

    // 3x3 non-maximum suppression. A line centre spans a few pixels, so
    // without this every segment would be reported several times at slightly
    // different sub-pixel offsets and the median angle would still be right
    // while the quad corners would not.
    final candidates = <int>[];
    for (var y = 1; y < _mapSize - 1; y++) {
      for (var x = 1; x < _mapSize - 1; x++) {
        final i = y * _mapSize + x;
        final v = centre[i];
        if (v <= _centerThreshold) continue;
        var isMax = true;
        for (var dy = -1; dy <= 1 && isMax; dy++) {
          for (var dx = -1; dx <= 1; dx++) {
            if (dx == 0 && dy == 0) continue;
            if (centre[(y + dy) * _mapSize + (x + dx)] > v) {
              isMax = false;
              break;
            }
          }
        }
        if (isMax) candidates.add(i);
      }
    }

    // Strongest first, then capped - the card decodes the top 200 and so does
    // this. A photo of a tiled floor can produce thousands of peaks and only
    // the strongest ones carry the composition.
    candidates.sort((a, b) => centre[b].compareTo(centre[a]));

    final lines = <DetectedLine>[];
    final limit = math.min(candidates.length, _maxCandidates);
    for (var k = 0; k < limit; k++) {
      final i = candidates[k];
      final y = i ~/ _mapSize;
      final x = i % _mapSize;

      // Displacement channels give the endpoints relative to the centre, and
      // the map is half resolution, so the card doubles into 512-space.
      final dxs = data[plane + i].toDouble();
      final dys = data[2 * plane + i].toDouble();
      final dxe = data[3 * plane + i].toDouble();
      final dye = data[4 * plane + i].toDouble();

      final length = math.sqrt(
        (dxs - dxe) * (dxs - dxe) + (dys - dye) * (dys - dye),
      );
      // In 256-space; the doubling below does not change which segments are
      // short, so the card's 20 is applied here in the map's own units.
      if (length <= _minSegment) continue;

      lines.add(DetectedLine(
        (x + dxs) * 2.0,
        (y + dys) * 2.0,
        (x + dxe) * 2.0,
        (y + dye) * 2.0,
        centre[i],
      ));
    }
    return lines;
  }

  /// Estimates the frame's geometry from [lines].
  ///
  /// The tilt is a length-weighted median rather than a mean: a mean lets one
  /// long spurious line (a picture frame's diagonal, a cable) drag the whole
  /// estimate, while a median over the same lines reports what most of the
  /// picture agrees on. Weighting by length is the part that makes it
  /// trustworthy - a 400px table edge is better evidence than a 30px glint.
  ///
  /// ## Two tolerances, because there are two questions
  ///
  /// Grouping asks "do these lines point the same way" and needs to be loose:
  /// the top and bottom edges of a hand-held sheet differ by a couple of
  /// degrees, and a document's two sides more than that in perspective.
  ///
  /// Confidence asks "is this a real frame or a coincidence" and must be tight,
  /// and must count both axes. A rectangle is four edges at 0°, 90°, 180° and
  /// 270°; only two of those agree with a horizontal probe, so scoring
  /// confidence against the horizontal set alone gave a perfect rectangle 0.5 -
  /// half the evidence in the picture counted as evidence against it. Both
  /// orientations are therefore scored, and a line supports the estimate when
  /// it is close to *either* axis.
  FrameGeometry measure(List<DetectedLine> lines) {
    if (lines.isEmpty) return FrameGeometry.empty;

    const groupTolerance = 8.0;
    const agreeTolerance = 2.5;

    // The dominant direction is the one the most total length agrees with,
    // within a tolerance that admits the two opposite edges of one rectangle.
    var bestAngle = 0.0;
    var bestLength = 0.0;

    for (final probe in lines) {
      final angle = probe.angleDegrees;
      var agreed = 0.0;
      for (final line in lines) {
        if (_axisGap(line.angleDegrees, angle) <= groupTolerance) {
          agreed += line.length;
        }
      }
      if (agreed > bestLength) {
        bestLength = agreed;
        bestAngle = angle;
      }
    }

    // The agreed set is the group the median is taken over: one line can be off
    // by a pixel at each end, and the group is what says which lines are the
    // same structure.
    final agreed = <DetectedLine>[];
    for (final line in lines) {
      if (_axisGap(line.angleDegrees, bestAngle) <= groupTolerance) {
        agreed.add(line);
      }
    }
    if (agreed.isEmpty) return FrameGeometry.empty;

    agreed.sort((a, b) => a.angleDegrees.compareTo(b.angleDegrees));
    final weighted = _weightedMedian(agreed);

    // The correction must be the smallest one that levels the frame. A picture
    // whose only straight structure is a fence of vertical posts measures as a
    // 90° group; level already. Reporting -90 there would rotate the photo onto
    // its side - the most destructive thing this tool could do.
    var correction = -weighted;
    while (correction > 45) {
      correction -= 90;
    }
    while (correction <= -45) {
      correction += 90;
    }

    // Confidence is measured tightly, across both axes, against the *direction
    // the straightened frame would have* - not against the correction. Those
    // are negatives of each other, and conflating them scored a perfectly level
    // photo at zero confidence because its edges were 6° away from -6°.
    final frameAxis = -correction;
    final total = lines.fold<double>(0, (sum, l) => sum + l.length);
    var covered = 0.0;
    for (final line in lines) {
      if (_frameSupport(line.angleDegrees, frameAxis) <= agreeTolerance) {
        covered += line.length;
      }
    }
    final confidence = total <= 0 ? 0.0 : (covered / total).clamp(0.0, 1.0);

    return FrameGeometry(
      // Reported as the correction, not the orientation: a picture already
      // level must produce 0, and a picture 3° clockwise must produce -3 so
      // that applying it turns the picture back.
      tiltDegrees: correction,
      confidence: confidence,
      agreedLength: covered,
      quad: _quadFrom(lines),
      dominantVertical: weighted.abs() > 45,
    );
  }

  /// How far [angle] is from the nearest edge of a frame aligned to [axis].
  ///
  /// A frame has two axes, 90° apart. A rectangle's vertical sides are 90° from
  /// its horizontal ones, and counting them as disagreement let a textbook
  /// rectangle score 0.5 confidence - half of the strongest possible evidence
  /// in the picture treated as evidence against it.
  static double _frameSupport(double angle, double axis) =>
      math.min(_axisGap(angle, axis), _axisGap(angle, axis + 90));

  /// Smallest angular gap between [a] and [b], treating them as axes.
  ///
  /// A line has no direction, so 179° and -1° are one degree apart. Without
  /// this every comparison near the vertical boundary reports a gap of almost
  /// 180 and the vertical edges of a rectangle drop out of the estimate.
  static double _axisGap(double a, double b) {
    var diff = (a - b).abs() % 180;
    if (diff > 90) diff = 180 - diff;
    return diff;
  }

  /// Length-weighted median of the agreed angles.
  double _weightedMedian(List<DetectedLine> sorted) {
    final total = sorted.fold<double>(0, (sum, l) => sum + l.length);
    if (total <= 0) return sorted[sorted.length ~/ 2].angleDegrees;
    var running = 0.0;
    for (final line in sorted) {
      running += line.length;
      if (running >= total / 2) return line.angleDegrees;
    }
    return sorted.last.angleDegrees;
  }

  /// Finds the quadrilateral the strongest lines bound, if there is one.
  ///
  /// Two nearly-parallel line sets are needed: one pair roughly horizontal,
  /// one roughly vertical. The extremes of each set are taken and intersected.
  /// This is not a full vanishing-point solve - it does not have to be, because
  /// the caller only ever wants the four corners of the object that fills the
  /// frame - and it fails honestly when the lines do not form a rectangle.
  List<PointD>? _quadFrom(List<DetectedLine> lines) {
    if (lines.length < 4) return null;

    final horizontal = <DetectedLine>[];
    final vertical = <DetectedLine>[];

    for (final line in lines) {
      var angle = line.angleDegrees;
      if (angle < 0) angle = -angle;
      // Within 25° of level counts as a horizontal edge; within 25° of upright
      // counts as a vertical one. Anything in the 40°-50° diagonal band is
      // deliberately rejected: a diagonal is never the border of a document.
      if (angle <= 25) {
        horizontal.add(line);
      } else if (angle >= 65) {
        vertical.add(line);
      }
    }

    if (horizontal.length < 2 || vertical.length < 2) return null;

    // Sort by where the line sits, using the midpoint's perpendicular offset
    // from the centre - the extremes are the outer edges of the object.
    horizontal.sort((a, b) => ((a.y0 + a.y1) / 2).compareTo((b.y0 + b.y1) / 2));
    vertical.sort((a, b) => ((a.x0 + a.x1) / 2).compareTo((b.x0 + b.x1) / 2));

    final top = horizontal.first;
    final bottom = horizontal.last;
    final left = vertical.first;
    final right = vertical.last;

    // A quad whose edges are within a few percent of each other is not a quad;
    // it is one line reported twice, which happens on a single strong edge.
    if ((top.y0 + top.y1) / 2 + 20 > (bottom.y0 + bottom.y1) / 2) return null;
    if ((left.x0 + left.x1) / 2 + 20 > (right.x0 + right.x1) / 2) return null;

    final tl = _intersect(top, left);
    final tr = _intersect(top, right);
    final br = _intersect(bottom, right);
    final bl = _intersect(bottom, left);
    if (tl == null || tr == null || br == null || bl == null) return null;

    // Reject degenerate corner sets: a quad with a near-zero edge or a corner
    // far outside the frame means the lines were almost parallel and the
    // intersection is numerical noise.
    const margin = 128.0;
    for (final p in [tl, tr, br, bl]) {
      if (p.x < -margin ||
          p.y < -margin ||
          p.x > _inputSize + margin ||
          p.y > _inputSize + margin) {
        return null;
      }
    }
    if (_distance(tl, tr) < 60 || _distance(tr, br) < 60) return null;
    if (_distance(br, bl) < 60 || _distance(bl, tl) < 60) return null;

    return [tl, tr, br, bl];
  }

  double _distance(PointD a, PointD b) =>
      math.sqrt((a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y));

  /// Intersection of two segments' infinite lines, or null when parallel.
  PointD? _intersect(DetectedLine a, DetectedLine b) {
    final d1x = a.x1 - a.x0, d1y = a.y1 - a.y0;
    final d2x = b.x1 - b.x0, d2y = b.y1 - b.y0;
    final denom = d1x * d2y - d1y * d2x;
    // 1e-3 in 512-space is an angle under a tenth of a degree: the lines are
    // parallel as far as any correction is concerned.
    if (denom.abs() < 0.30) return null;
    final t = ((b.x0 - a.x0) * d2y - (b.y0 - a.y0) * d2x) / denom;
    return PointD(a.x0 + d1x * t, a.y0 + d1y * t);
  }

  /// Levels [inputPath] by the measured tilt.
  ///
  /// Returns the original untouched when the evidence is weak, with a failure
  /// that says so. Silently returning an unrotated copy would be worse: the
  /// user would believe the tool had done its job.
  Future<EditResult> autoStraighten(String inputPath) async {
    final sw = Stopwatch()..start();

    final geometry = await measureFromPath(inputPath);
    if (geometry == null) {
      return EditResult(
        ok: false,
        error: 'MODEL_NOT_READY',
        duration: sw.elapsed,
      );
    }
    if (!geometry.isActionable) {
      return EditResult(
        ok: false,
        error: 'NO_STRAIGHT_LINES',
        duration: sw.elapsed,
      );
    }
    // Sub-degree tilts are not worth the resampling: rotating by 0.2° costs a
    // full bilinear pass and the user cannot see the difference.
    if (geometry.tiltDegrees.abs() < 0.25) {
      return EditResult(
        ok: false,
        error: 'ALREADY_LEVEL',
        duration: sw.elapsed,
      );
    }

    try {
      final bytes = await File(inputPath).readAsBytes();
      final source = img.decodeImage(bytes);
      if (source == null) {
        return EditResult(
            ok: false, error: 'Decode failed', duration: sw.elapsed);
      }

      // The angle is measured in 512-space, where the detector stretched the
      // photo to a square. On a non-square photo that stretch changes every
      // slope, so the estimate must be un-stretched before it is applied.
      // The transform direction depends on which axis dominated: for a
      // horizontal deviation, tan(angle) scales by 1/aspect going back to
      // photo space; for a vertical deviation (angle measured from the
      // vertical, which is what tiltDegrees is after the ±90 normalisation
      // in measure()) it scales by aspect instead. Applying the horizontal
      // formula to a vertical-dominant photo over-rotates by ~1/aspect² -
      // measured: an 8.8° fixture rotating to +9.0° instead of level.
      final aspect = source.width / source.height;
      final tiltRad = geometry.tiltDegrees * math.pi / 180;
      final corrected = geometry.dominantVertical
          ? math.atan(math.tan(tiltRad) * aspect) * 180 / math.pi
          : math.atan(math.tan(tiltRad) / aspect) * 180 / math.pi;

      // Sign measured (round 3): image pkg copyRotate's positive angle
      // rotates the image clockwise as viewed (forward map in
      // copy_rotate.dart lines 82-83: a rightward point moves down for
      // positive angle). tiltDegrees is the clockwise correction needed,
      // so it must be applied as-is. The previous negation rotated an
      // 8.8° fixture to -23.7° (Hough-measured on bottle edges) - the
      // opposite of levelling. Do not reintroduce the minus sign.
      final rotated = img.copyRotate(
        source,
        angle: corrected,
        interpolation: img.Interpolation.cubic,
      );

      final out = nextOutputPath(inputPath, '_straight');
      await File(out).writeAsBytes(img.encodePng(rotated), flush: true);
      return EditResult.success(outputPath: out, duration: sw.elapsed);
    } catch (e) {
      return EditResult(ok: false, error: '$e', duration: sw.elapsed);
    }
  }

  /// Warps the detected quadrilateral onto a rectangle.
  ///
  /// [aspectRatio] is the width/height of the object being straightened. A
  /// product label is usually not the photo's shape: a flat lay of a box is
  /// wider than tall while the frame is square, and honouring the frame instead
  /// of the object would stretch the product.
  Future<EditResult> perspectiveFix(
    String inputPath, {
    double? aspectRatio,
  }) async {
    final sw = Stopwatch()..start();

    final geometry = await measureFromPath(inputPath);
    if (geometry == null) {
      return EditResult(
          ok: false, error: 'MODEL_NOT_READY', duration: sw.elapsed);
    }
    final quad = geometry.quad;
    if (quad == null || !geometry.isActionable) {
      return EditResult(
          ok: false, error: 'NO_QUADRILATERAL', duration: sw.elapsed);
    }

    try {
      final bytes = await File(inputPath).readAsBytes();
      final source = img.decodeImage(bytes);
      if (source == null) {
        return EditResult(
            ok: false, error: 'Decode failed', duration: sw.elapsed);
      }

      // Detection runs on the photo stretched to 512x512, so the corners are in
      // that space and must be mapped back to the photo's own pixels. Doing the
      // mapping by scale factor per axis is exact here because the stretch was
      // a plain resize with no crop.
      final sx = source.width / _inputSize;
      final sy = source.height / _inputSize;
      final corners =
          quad.map((p) => PointD(p.x * sx, p.y * sy)).toList(growable: false);

      // Output size follows the measured corners, so the warp does not invent
      // resolution. The aspect ratio, when given, overrides the height.
      final width = math.max(
        1,
        math.min(
            source.width,
            ((_distance(corners[0], corners[1]) +
                        _distance(corners[3], corners[2])) /
                    2)
                .round()),
      );
      final height = aspectRatio != null && aspectRatio > 0
          ? math.max(1, (width / aspectRatio).round())
          : math.max(
              1,
              math.min(
                  source.height,
                  ((_distance(corners[0], corners[3]) +
                              _distance(corners[1], corners[2])) /
                          2)
                      .round()),
            );

      final warped = _warpPerspective(source, corners, width, height);
      if (warped == null) {
        return EditResult(
            ok: false, error: 'Warp failed', duration: sw.elapsed);
      }

      final out = nextOutputPath(inputPath, '_squared');
      await File(out).writeAsBytes(img.encodePng(warped), flush: true);
      return EditResult.success(outputPath: out, duration: sw.elapsed);
    } catch (e) {
      return EditResult(ok: false, error: '$e', duration: sw.elapsed);
    }
  }

  /// Measures the frame's geometry, or null when detection could not run.
  ///
  /// Null and [FrameGeometry.empty] mean different things and the difference
  /// matters to the user: null is "the pack is not downloaded", empty is "this
  /// picture has no straight lines". Collapsing them would tell a user with the
  /// pack installed to download it.
  Future<FrameGeometry?> measureFromPath(String inputPath) async {
    final lines = await detectLines(inputPath);
    if (lines.isEmpty) {
      // An empty detection on a photo that does contain a table edge is far
      // more likely a model that did not load than a photo with no straight
      // lines, but the graph cannot tell us which. The presence of the artifact
      // can: if the pack is installed, the answer is genuinely "no lines".
      final ready = await ModelManager().readyPath(ModelSpec.mlsd);
      if (ready == null) return null;
    }
    return measure(lines);
  }

  /// Backwards-projected sample of a quad onto a rectangle.
  ///
  /// For each output pixel this computes where it came from in the source by
  /// the projective transform that maps the quad's corners onto the output's.
  /// Sampling in that direction is the only way to guarantee every output pixel
  /// is filled: going forward would leave holes wherever the quad is smaller
  /// than the output.
  img.Image? _warpPerspective(
    img.Image source,
    List<PointD> quad,
    int outW,
    int outH,
  ) {
    // Map destination corners (0,0),(w,0),(w,h),(0,h) back to the source quad.
    final m = _homography(
      [
        const PointD(0, 0),
        PointD(outW.toDouble(), 0),
        PointD(outW.toDouble(), outH.toDouble()),
        PointD(0, outH.toDouble())
      ],
      quad,
    );
    if (m == null) return null;

    final out = img.Image(width: outW, height: outH);
    final inW = source.width;
    final inH = source.height;

    for (var y = 0; y < outH; y++) {
      for (var x = 0; x < outW; x++) {
        final denom = m[6] * x + m[7] * y + m[8];
        if (denom.abs() < 1e-9) continue;
        final u = (m[0] * x + m[1] * y + m[2]) / denom;
        final v = (m[3] * x + m[4] * y + m[5]) / denom;
        if (u < 0 || v < 0 || u >= inW - 1 || v >= inH - 1) continue;

        final x0 = u.floor();
        final y0 = v.floor();
        final fx = u - x0;
        final fy = v - y0;

        final p00 = source.getPixel(x0, y0);
        final p10 = source.getPixel(x0 + 1, y0);
        final p01 = source.getPixel(x0, y0 + 1);
        final p11 = source.getPixel(x0 + 1, y0 + 1);

        // Bilinear in both directions; a nearest-neighbour warp on a product
        // photo reads as aliasing along every label edge.
        double mix(num a, num b, num c, num d, double w0, double w1) =>
            (a * (1 - w0) * (1 - w1) +
                    b * w0 * (1 - w1) +
                    c * (1 - w0) * w1 +
                    d * w0 * w1)
                .toDouble();

        out.setPixelRgb(
          x,
          y,
          mix(p00.r, p10.r, p01.r, p11.r, fx, fy).round().clamp(0, 255),
          mix(p00.g, p10.g, p01.g, p11.g, fx, fy).round().clamp(0, 255),
          mix(p00.b, p10.b, p01.b, p11.b, fx, fy).round().clamp(0, 255),
        );
      }
    }
    return out;
  }

  /// The 3x3 homography mapping [from] to [to], or null when degenerate.
  ///
  /// Solves the standard 8-unknown system by Gaussian elimination with partial
  /// pivoting. Explicit rather than pulled from a matrix package because this
  /// is eight equations once and the dependency would be larger than the code.
  List<double>? _homography(List<PointD> from, List<PointD> to) {
    final a = List.generate(8, (_) => List<double>.filled(9, 0));
    for (var i = 0; i < 4; i++) {
      final x = from[i].x, y = from[i].y;
      final u = to[i].x, v = to[i].y;
      a[2 * i]
        ..[0] = x
        ..[1] = y
        ..[2] = 1
        ..[6] = -u * x
        ..[7] = -u * y
        ..[8] = u;
      a[2 * i + 1]
        ..[3] = x
        ..[4] = y
        ..[5] = 1
        ..[6] = -v * x
        ..[7] = -v * y
        ..[8] = v;
    }

    for (var col = 0; col < 8; col++) {
      var pivot = col;
      for (var row = col + 1; row < 8; row++) {
        if (a[row][col].abs() > a[pivot][col].abs()) pivot = row;
      }
      if (a[pivot][col].abs() < 1e-12) return null;
      if (pivot != col) {
        final tmp = a[col];
        a[col] = a[pivot];
        a[pivot] = tmp;
      }
      final d = a[col][col];
      for (var j = col; j < 9; j++) {
        a[col][j] /= d;
      }
      for (var row = 0; row < 8; row++) {
        if (row == col) continue;
        final f = a[row][col];
        if (f == 0) continue;
        for (var j = col; j < 9; j++) {
          a[row][j] -= f * a[col][j];
        }
      }
    }
    return [for (var i = 0; i < 8; i++) a[i][8], 1.0];
  }
}
