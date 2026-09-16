import 'dart:io';
import 'dart:math' as math;
import 'package:image/image.dart' as img;

/// Local, heuristic product-identity protection. It is a review signal, not
/// a scientific proof of identity.
class ProductFidelityService {
  Future<FidelityResult> check({
    required String originalPath,
    required String editedPath,
    double threshold = 0.15,
  }) async {
    try {
      final original = img.decodeImage(await File(originalPath).readAsBytes());
      final edited = img.decodeImage(await File(editedPath).readAsBytes());
      if (original == null || edited == null) {
        return const FidelityResult(
          passed: false,
          status: FidelityStatus.reject,
          score: 0,
          deviations: [FidelityDeviation(type: 'decode', message: 'Image could not be decoded', severity: 'high')],
        );
      }

      final a = _metrics(original);
      final b = _metrics(edited);
      final color = _distance(a.color, b.color) / 441.67;
      final silhouette = (a.coverage - b.coverage).abs();
      final aspect = (a.aspect - b.aspect).abs() / math.max(a.aspect, b.aspect);
      final edge = (a.edgeDensity - b.edgeDensity).abs();
      final luminance = (a.luminance - b.luminance).abs() / 255;
      final score = (1 - (color * .25 + silhouette * .30 + aspect * .15 + edge * .15 + luminance * .15)).clamp(0.0, 1.0);
      final deviations = <FidelityDeviation>[];
      _add(deviations, 'color', color, threshold, 'Color shift detected');
      _add(deviations, 'silhouette', silhouette, threshold, 'Product silhouette changed');
      _add(deviations, 'aspect', aspect, threshold, 'Product proportions changed');
      _add(deviations, 'edges', edge, threshold, 'Product edge structure changed');
      _add(deviations, 'lighting', luminance, threshold, 'Lighting shift detected');
      final status = score >= .78
          ? FidelityStatus.pass
          : score >= .55
              ? FidelityStatus.warning
              : FidelityStatus.reject;
      return FidelityResult(passed: status == FidelityStatus.pass, status: status, score: score, deviations: deviations);
    } catch (_) {
      return const FidelityResult(
        passed: false,
        status: FidelityStatus.reject,
        score: 0,
        deviations: [FidelityDeviation(type: 'error', message: 'Fidelity check failed', severity: 'high')],
      );
    }
  }

  void _add(List<FidelityDeviation> out, String type, double value, double threshold, String message) {
    if (value > threshold) {
      out.add(FidelityDeviation(type: type, message: '$message: ${(value * 100).toStringAsFixed(0)}%', severity: value > .30 ? 'high' : 'medium'));
    }
  }

  _Metrics _metrics(img.Image image) {
    final step = math.max(1, math.sqrt(image.width * image.height / 1200).floor());
    final bg = image.getPixel(0, 0);
    var r = 0.0, g = 0.0, b = 0.0, lum = 0.0, foreground = 0, samples = 0, edges = 0;
    for (var y = 0; y < image.height; y += step) {
      for (var x = 0; x < image.width; x += step) {
        final p = image.getPixel(x, y);
        r += p.r.toDouble(); g += p.g.toDouble(); b += p.b.toDouble();
        lum += .299 * p.r + .587 * p.g + .114 * p.b;
        if (_colorDistance([p.r.toDouble(), p.g.toDouble(), p.b.toDouble()], [bg.r.toDouble(), bg.g.toDouble(), bg.b.toDouble()]) > 60) foreground++;
        if (x > 0 && _pixelDelta(image.getPixel(x - step < 0 ? 0 : x - step, y), p) > 35) edges++;
        samples++;
      }
    }
    final coverage = samples == 0 ? 0.0 : foreground / samples;
    return _Metrics([r / math.max(1, samples), g / math.max(1, samples), b / math.max(1, samples)], lum / math.max(1, samples), coverage, image.width / math.max(1, image.height), edges / math.max(1, samples));
  }

  double _pixelDelta(img.Pixel a, img.Pixel b) => _colorDistance([a.r.toDouble(), a.g.toDouble(), a.b.toDouble()], [b.r.toDouble(), b.g.toDouble(), b.b.toDouble()]);
  double _colorDistance(List<double> a, List<double> b) => _distance(a, b);
  double _distance(List<double> a, List<double> b) => math.sqrt(math.pow(a[0] - b[0], 2) + math.pow(a[1] - b[1], 2) + math.pow(a[2] - b[2], 2));
}

class _Metrics {
  final List<double> color; final double luminance, coverage, aspect, edgeDensity;
  const _Metrics(this.color, this.luminance, this.coverage, this.aspect, this.edgeDensity);
}

enum FidelityStatus { pass, warning, reject }

class FidelityResult {
  final bool passed;
  final FidelityStatus status;
  final double score;
  final List<FidelityDeviation> deviations;
  const FidelityResult({required this.passed, this.status = FidelityStatus.reject, required this.score, required this.deviations});
}

class FidelityDeviation {
  final String type, message, severity;
  const FidelityDeviation({required this.type, required this.message, required this.severity});
}
