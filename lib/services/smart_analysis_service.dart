import 'dart:io';
import 'dart:math' as math;
import 'package:image/image.dart' as img;

class AnalysisSuggestion {
  final String id;
  final String title;
  final String description;
  final String iconName;
  final String action; // 'removeBg', 'enhance', 'shadow', 'crop', 'export'
  final int priority;

  /// The measurements a translated sentence needs.
  ///
  /// Two of these suggestions quote a number: the photo's pixel size and how
  /// much of the frame the product covers. Those numbers cannot be baked into
  /// the English sentence and then translated, because every language puts them
  /// somewhere else in the clause - Turkish even writes the percent sign before
  /// the number. So the service reports the numbers and the UI passes them to
  /// the localised message, which places them correctly per language.
  final int? imageWidth;
  final int? imageHeight;
  final int? percent;

  const AnalysisSuggestion({
    required this.id,
    required this.title,
    required this.description,
    required this.iconName,
    required this.action,
    required this.priority,
    this.imageWidth,
    this.imageHeight,
    this.percent,
  });
}

class AnalysisResult {
  final bool ok;
  final String? error;
  final List<AnalysisSuggestion> suggestions;
  final Map<String, dynamic> metadata;

  const AnalysisResult({
    required this.ok,
    this.error,
    required this.suggestions,
    this.metadata = const {},
  });
}

class SmartAnalysisService {
  Future<AnalysisResult> analyze(String imagePath) async {
    try {
      final bytes = await File(imagePath).readAsBytes();
      final im = img.decodeImage(bytes);
      if (im == null) {
        return const AnalysisResult(
            ok: false, error: 'Decode failed', suggestions: []);
      }

      final suggestions = <AnalysisSuggestion>[];

      // ─── 1. Brightness ───
      final brightness = _avgBrightness(im);
      if (brightness < 90) {
        suggestions.add(const AnalysisSuggestion(
          id: 'dark_image',
          title: 'Image is dark',
          description: 'Brightness low. Enhance lighting?',
          iconName: 'brightness_6',
          action: 'enhance',
          priority: 90,
        ));
      } else if (brightness > 220) {
        suggestions.add(const AnalysisSuggestion(
          id: 'overexposed',
          title: 'Image is overexposed',
          description: 'Too bright. Reduce highlights?',
          iconName: 'brightness_4',
          action: 'enhance',
          priority: 80,
        ));
      }

      // ─── 2. Resolution ───
      if (im.width < 1000 || im.height < 1000) {
        suggestions.add(AnalysisSuggestion(
          id: 'low_resolution',
          title: 'Low resolution',
          description: '${im.width}×${im.height}. Upscale 2×?',
          iconName: 'high_quality',
          action: 'enhance',
          priority: 95,
          imageWidth: im.width,
          imageHeight: im.height,
        ));
      }

      // ─── 3. Background complexity ───
      final bgComplexity = _bgComplexity(im);
      if (bgComplexity > 0.3) {
        suggestions.add(const AnalysisSuggestion(
          id: 'complex_bg',
          title: 'Complex background',
          description: 'Remove background for cleaner look?',
          iconName: 'content_cut',
          action: 'removeBg',
          priority: 100,
        ));
      } else if (bgComplexity < 0.05) {
        suggestions.add(const AnalysisSuggestion(
          id: 'solid_bg',
          title: 'Solid background',
          description: 'Fast background removal available',
          iconName: 'auto_fix_high',
          action: 'removeBg',
          priority: 70,
        ));
      }

      // ─── 4. Shadow ───
      if (!_hasShadow(im) && bgComplexity < 0.3) {
        suggestions.add(const AnalysisSuggestion(
          id: 'no_shadow',
          title: 'No shadow detected',
          description: 'Add realistic shadow for depth?',
          iconName: 'brightness_4',
          action: 'shadow',
          priority: 60,
        ));
      }

      // ─── 5. Coverage ───
      final coverage = _coverage(im);
      if (coverage < 0.4) {
        suggestions.add(AnalysisSuggestion(
          id: 'small_product',
          title: 'Product appears small',
          description:
              'Product fills ${(coverage * 100).toStringAsFixed(0)}%. Crop closer?',
          iconName: 'crop',
          action: 'crop',
          priority: 65,
          percent: (coverage * 100).round(),
        ));
      }

      // ─── 6. Aspect ratio ───
      final ratio = im.width / im.height;
      if (ratio < 0.9 || ratio > 1.1) {
        suggestions.add(const AnalysisSuggestion(
          id: 'aspect_ratio',
          title: 'Non-square aspect',
          description: 'Square (1:1) preferred for marketplaces',
          iconName: 'aspect_ratio',
          action: 'crop',
          priority: 55,
        ));
      }

      suggestions.sort((a, b) => b.priority.compareTo(a.priority));

      return AnalysisResult(
        ok: true,
        suggestions: suggestions.take(5).toList(),
        metadata: {
          'width': im.width,
          'height': im.height,
          'brightness': brightness.round(),
          'bg_complexity': bgComplexity,
          'coverage': coverage,
        },
      );
    } catch (e) {
      return AnalysisResult(ok: false, error: '$e', suggestions: []);
    }
  }

  double _avgBrightness(img.Image im) {
    var sum = 0.0, count = 0;
    final step = math.max(1, math.min(im.width, im.height) ~/ 100);
    for (var y = 0; y < im.height; y += step) {
      for (var x = 0; x < im.width; x += step) {
        final p = im.getPixel(x, y);
        sum += 0.299 * p.r + 0.587 * p.g + 0.114 * p.b;
        count++;
      }
    }
    return count == 0 ? 0 : sum / count;
  }

  double _bgComplexity(img.Image im) {
    final samples = <List<int>>[];
    final step = math.max(1, math.min(im.width, im.height) ~/ 50);
    final top = math.min(5, im.height - 1);
    final bottom = math.max(0, im.height - 6);
    for (var x = 0; x < im.width; x += step) {
      samples.add([
        im.getPixel(x, top).r.toInt(),
        im.getPixel(x, top).g.toInt(),
        im.getPixel(x, top).b.toInt()
      ]);
      samples.add([
        im.getPixel(x, bottom).r.toInt(),
        im.getPixel(x, bottom).g.toInt(),
        im.getPixel(x, bottom).b.toInt()
      ]);
    }
    final left = math.min(5, im.width - 1);
    final right = math.max(0, im.width - 6);
    for (var y = 0; y < im.height; y += step) {
      samples.add([
        im.getPixel(left, y).r.toInt(),
        im.getPixel(left, y).g.toInt(),
        im.getPixel(left, y).b.toInt()
      ]);
      samples.add([
        im.getPixel(right, y).r.toInt(),
        im.getPixel(right, y).g.toInt(),
        im.getPixel(right, y).b.toInt()
      ]);
    }
    if (samples.isEmpty) return 0;
    var r = 0.0, g = 0.0, b = 0.0;
    for (final s in samples) {
      r += s[0];
      g += s[1];
      b += s[2];
    }
    r /= samples.length;
    g /= samples.length;
    b /= samples.length;
    var v = 0.0;
    for (final s in samples) {
      v +=
          math.pow(s[0] - r, 2) + math.pow(s[1] - g, 2) + math.pow(s[2] - b, 2);
    }
    v /= samples.length * 3;
    return math.sqrt(v) / 128.0;
  }

  bool _hasShadow(img.Image im) {
    final startY = (im.height * 2) ~/ 3;
    var darkCount = 0, total = 0;
    final step = math.max(1, im.height ~/ 100);
    for (var y = startY; y < im.height; y += step) {
      for (var x = 0; x < im.width; x += step) {
        final p = im.getPixel(x, y);
        final b = 0.299 * p.r + 0.587 * p.g + 0.114 * p.b;
        if (b < 100) darkCount++;
        total++;
      }
    }
    return total > 0 && (darkCount / total) > 0.15;
  }

  double _coverage(img.Image im) {
    final left = math.min(5, im.width - 1);
    final right = math.max(0, im.width - 6);
    final top = math.min(5, im.height - 1);
    final bottom = math.max(0, im.height - 6);
    final borderColor = [
      im.getPixel(left, top).r.toInt(),
      im.getPixel(left, top).g.toInt(),
      im.getPixel(left, top).b.toInt(),
    ];
    var productPixels = 0, totalPixels = 0;
    final step = math.max(1, im.width ~/ 50);
    for (var y = 0; y < im.height; y += step) {
      for (var x = 0; x < im.width; x += step) {
        final p = im.getPixel(x, y);
        final dist = math.sqrt(
          math.pow(p.r - borderColor[0], 2) +
              math.pow(p.g - borderColor[1], 2) +
              math.pow(p.b - borderColor[2], 2),
        );
        if (dist > 60) productPixels++;
        totalPixels++;
      }
    }
    return totalPixels > 0 ? productPixels / totalPixels : 0.0;
  }
}
