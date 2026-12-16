import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:productchat_studio/services/ai/geometry_engine.dart';

/// Tests for the geometry math, not the model.
///
/// The detector is a downloaded graph and cannot run here. Everything that
/// converts its output into a decision can, and that part is where the bugs
/// live: an angle sign flipped, a median weighted by count instead of length, a
/// homography solved in the wrong direction. A wrong model makes a bad feature;
/// wrong arithmetic makes a wrong feature that looks confident.

DetectedLine line(double x0, double y0, double x1, double y1,
        {double score = 0.9}) =>
    DetectedLine(x0, y0, x1, y1, score);

/// A level horizontal line, [length] long, centred at [y].
DetectedLine horizontal(double y, double length, {double x0 = 20}) =>
    line(x0, y, x0 + length, y);

/// A horizontal line tilted by [deg] degrees over [length].
DetectedLine tilted(double y, double length, double deg) {
  final rad = deg * math.pi / 180;
  return line(20, y, 20 + length * math.cos(rad), y + length * math.sin(rad));
}

void main() {
  final engine = GeometryEngine();

  group('DetectedLine.angleDegrees', () {
    test('a level line has no angle', () {
      expect(horizontal(100, 200).angleDegrees, closeTo(0, 1e-9));
    });

    test('a line drawn backwards reports the same angle as forwards', () {
      // The detector has no preferred direction: the same edge can come back
      // either way. If the two disagreed, every average would be dragged toward
      // zero by cancellation.
      final forward = line(20, 100, 220, 120);
      final backward = line(220, 120, 20, 100);
      expect(backward.angleDegrees, closeTo(forward.angleDegrees, 1e-9));
    });

    test('a vertical line reports 90, not -90', () {
      final down = line(100, 20, 100, 220);
      expect(down.angleDegrees.abs(), closeTo(90, 1e-9));
    });

    test('a line at 30 degrees reports 30, and its reverse also 30', () {
      final f = tilted(100, 200, 30);
      final r = line(f.x1, f.y1, f.x0, f.y0, score: f.score);
      expect(f.angleDegrees, closeTo(30, 1e-6));
      expect(r.angleDegrees, closeTo(30, 1e-6));
    });

    test('length is euclidean', () {
      expect(line(0, 0, 3, 4).length, closeTo(5, 1e-9));
    });
  });

  group('measure', () {
    test('no lines is empty geometry, and not actionable', () {
      final g = engine.measure(const []);
      expect(g.tiltDegrees, 0);
      expect(g.confidence, 0);
      expect(g.isActionable, isFalse);
      expect(g.hasQuad, isFalse);
    });

    test('a set of level lines produces no tilt', () {
      final g = engine.measure([
        horizontal(100, 300),
        horizontal(200, 280),
        horizontal(300, 260),
      ]);
      expect(g.tiltDegrees, closeTo(0, 1e-6));
      expect(g.confidence, closeTo(1.0, 1e-6));
    });

    test('lines tilted clockwise by 4 degrees ask for a 4 degree correction',
        () {
      // A photo whose horizon runs downhill left-to-right is rotated clockwise
      // relative to the frame. Correcting it means turning it back, so the
      // reported tilt must be negative - the sign is the whole feature.
      final g = engine.measure([tilted(100, 300, 4)]);
      expect(g.tiltDegrees, closeTo(-4, 1e-6));
    });

    test('lines tilted the other way ask for the opposite correction', () {
      final g = engine.measure([tilted(100, 300, -4)]);
      expect(g.tiltDegrees, closeTo(4, 1e-6));
    });

    test('the median ignores one long outlier? no - length decides', () {
      // This is the documented behaviour, asserted so nobody "fixes" it into a
      // count-based median: a long strong edge is better evidence than a short
      // one, so four short level glints lose to one long tilted table edge.
      final g = engine.measure([
        tilted(100, 400, 6),
        horizontal(300, 40),
        horizontal(320, 40),
        horizontal(340, 40),
      ]);
      // Total length 520; the 6° set is 400, well past half, so it wins.
      expect(g.tiltDegrees, closeTo(-6, 1e-6));
      // Confidence is the agreed share of total length, so the glints count
      // against it - the tool should be less sure here than on four agreeing
      // edges, and it is.
      expect(g.confidence, lessThan(0.8));
    });

    test('disagreeing lines give low confidence and are not actionable', () {
      final g = engine.measure([
        tilted(100, 200, 40),
        tilted(200, 200, -40),
        tilted(300, 200, 80),
      ]);
      expect(g.confidence, lessThan(0.35));
      expect(g.isActionable, isFalse);
    });

    test('a short total length is not actionable even when unanimous', () {
      // Two tiny glints that happen to agree are not a horizon.
      final g = engine.measure([
        horizontal(100, 15),
        horizontal(110, 15),
      ]);
      expect(g.confidence, closeTo(1.0, 1e-6));
      expect(g.agreedLength, lessThan(120));
      expect(g.isActionable, isFalse);
    });

    test('four edges of a rectangle yield a quad and a confident tilt', () {
      final g = engine.measure([
        line(80, 80, 430, 80), // top
        line(430, 80, 430, 430), // right
        line(430, 430, 80, 430), // bottom
        line(80, 430, 80, 80), // left
      ]);
      expect(g.hasQuad, isTrue, reason: 'four clean borders are a quad');
      expect(g.confidence, greaterThan(0.9));
      expect(g.isActionable, isTrue);
      expect(g.tiltDegrees.abs(), lessThan(1.0));

      final q = g.quad!;
      // Corner order is top-left, top-right, bottom-right, bottom-left, and the
      // warp depends on it: a rotated order would transpose the output.
      expect(q[0].x, closeTo(80, 20));
      expect(q[0].y, closeTo(80, 20));
      expect(q[1].x, closeTo(430, 20));
      expect(q[2].y, closeTo(430, 20));
      expect(q[3].x, closeTo(80, 20));
    });

    test('one edge reported twice is not a quadrilateral', () {
      // A single strong edge can produce several parallel segments. Two of them
      // plus one perpendicular is a "quad" with zero height.
      final g = engine.measure([
        line(80, 200, 430, 200),
        line(80, 210, 430, 210),
        line(430, 100, 430, 400),
      ]);
      expect(g.hasQuad, isFalse);
    });

    test('a fence of vertical posts is already level, not a quarter turn', () {
      // The only straight structure is vertical. Measured naively that is a 90°
      // group, and reporting -90 would lay the photo on its side - the most
      // destructive outcome available to this tool.
      final g = engine.measure([
        line(100, 60, 100, 460),
        line(200, 60, 200, 460),
        line(300, 60, 300, 460),
      ]);
      expect(g.tiltDegrees.abs(), lessThan(1.0));
      expect(g.isActionable, isTrue);
    });

    test('a rectangle leaning 5 degrees corrects by 5, not by 85', () {
      final g = engine.measure([
        tilted(100, 350, 5),
        tilted(432, 350, 5),
        line(88, 118, 408, 118), // vertical-ish, unneeded precision
      ]);
      expect(g.tiltDegrees.abs(), closeTo(5, 1.0));
    });

    test('perspective-quad corners land where the lines cross', () {
      // A trapezoid: the top is narrower than the bottom, so the verticals lean
      // inward. The corners must be the intersections, not the endpoints.
      final g = engine.measure([
        line(150, 100, 360, 100), // top
        line(360, 100, 430, 420), // right, leaning out
        line(430, 420, 80, 420), // bottom
        line(80, 420, 150, 100), // left, leaning out
      ]);
      final q = g.quad;
      expect(q, isNotNull);
      // Top corners sit near the top line's ends; the bottom ones near 80/430.
      expect(q![0].y, closeTo(100, 14));
      expect(q[1].y, closeTo(100, 14));
      expect(q[2].y, closeTo(420, 14));
    });
  });

  group('graph contract', () {
    test('declares the four-channel square input the card specifies', () {
      expect(GeometryEngine.graph.inputShape, [1, 4, 512, 512]);
      expect(GeometryEngine.graph.inputLayout, 'nchw');
      // No normalisation: the card's scale is a flat (x/127.5)-1, which is what
      // the bridge does when mean/std are absent.
      expect(GeometryEngine.graph.inputMean, isNull);
      expect(GeometryEngine.graph.inputStd, isNull);
    });

    test('declares the nine-channel half-resolution map', () {
      expect(GeometryEngine.graph.outputShape, [1, 9, 256, 256]);
    });
  });
}
