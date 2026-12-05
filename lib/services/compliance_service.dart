import 'dart:io';
import 'dart:typed_data';
import 'dart:math' as math;
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image/image.dart' as img;
import '../models/platform_spec.dart';
import 'output_paths.dart';

// ═══════════════════════════════════════════════════════════════
// Compliance Result
// ═══════════════════════════════════════════════════════════════
class ComplianceResult {
  final bool passed;
  final List<ComplianceIssue> issues;
  final Map<String, dynamic> metadata;
  const ComplianceResult({
    required this.passed,
    required this.issues,
    this.metadata = const {},
  });
}

/// One finding from a marketplace check.
///
/// The fields are data, not prose: [code] says what was found and the numeric
/// fields carry the measurement. `ComplianceL10n` builds the sentence in the
/// user's language, because a sentence assembled here could only be English.
/// [fix] is likewise a fix id, resolved the same way.
class ComplianceIssue {
  final String code;
  final String severity; // 'error' | 'warning' | 'info'
  final String? fix;

  /// Measured numbers for this finding, keyed by what they are.
  ///
  /// `DIMENSIONS` carries `width`/`height`/`minSize`; `FILE_SIZE` carries `mb`;
  /// `LOW_COVERAGE` carries `percent`; `FORMAT` carries `expected`/`got`. A code
  /// with no numbers simply passes an empty map.
  final Map<String, Object?> data;

  const ComplianceIssue({
    required this.code,
    required this.severity,
    this.fix,
    this.data = const {},
  });
}

// ═══════════════════════════════════════════════════════════════
// Compliance Service (Real implementation)
// ═══════════════════════════════════════════════════════════════
class ComplianceService {
  Future<ComplianceResult> check(String imagePath, PlatformSpec spec) async {
    final issues = <ComplianceIssue>[];
    final bytes = await File(imagePath).readAsBytes();
    final im = img.decodeImage(bytes);
    if (im == null) {
      return const ComplianceResult(
        passed: false,
        issues: [
          ComplianceIssue(code: 'DECODE', severity: 'error'),
        ],
      );
    }

    final fileSize = await File(imagePath).length();

    // ─── 1. Dimensions ───
    if (im.width < spec.minSize || im.height < spec.minSize) {
      issues.add(ComplianceIssue(
        code: 'DIMENSIONS',
        severity: 'error',
        fix: 'resize',
        data: {
          'width': im.width,
          'height': im.height,
          'minSize': spec.minSize,
          'recommended': spec.recommendedSize,
        },
      ));
    } else if (im.width < spec.recommendedSize ||
        im.height < spec.recommendedSize) {
      issues.add(ComplianceIssue(
        code: 'DIMENSIONS_SUBOPTIMAL',
        severity: 'warning',
        fix: 'upscale',
        data: {'recommended': spec.recommendedSize},
      ));
    }

    // ─── 2. Aspect ratio ───
    if (spec.squareOnly && im.width != im.height) {
      issues.add(const ComplianceIssue(
        code: 'NOT_SQUARE',
        severity: 'warning',
        fix: 'crop_square',
      ));
    }

    // ─── 3. Background color ───
    if (spec.bgHex == '#FFFFFF') {
      final left = math.min(5, im.width - 1);
      final right = math.max(0, im.width - 6);
      final top = math.min(5, im.height - 1);
      final bottom = math.max(0, im.height - 6);
      final corners = [
        im.getPixel(left, top),
        im.getPixel(right, top),
        im.getPixel(left, bottom),
        im.getPixel(right, bottom),
      ];
      final isWhite = corners.every((p) => p.r > 250 && p.g > 250 && p.b > 250);
      if (!isWhite) {
        issues.add(const ComplianceIssue(
          code: 'BG_NOT_WHITE',
          severity: 'error',
          fix: 'replace_background',
        ));
      }
    }

    // ─── 4. Product coverage (Amazon only) ───
    // Every spec carries a coverage floor, so the check follows the spec
    // instead of the marketplace's name.
    if (spec.minCoverage > 0) {
      final cov = _coverage(im);
      if (cov < spec.minCoverage) {
        issues.add(ComplianceIssue(
          code: 'LOW_COVERAGE',
          severity: 'warning',
          fix: 'crop_closer',
          data: {
            'percent': (cov * 100).round(),
            'required': (spec.minCoverage * 100).round(),
          },
        ));
      }
    }

    // ─── 5. File size ───
    final sizeMB = fileSize / (1024 * 1024);
    if (sizeMB > spec.maxFileMb) {
      issues.add(ComplianceIssue(
        code: 'FILE_SIZE',
        severity: 'warning',
        fix: 'compress',
        data: {'mb': sizeMB.toStringAsFixed(1), 'limit': spec.maxFileMb},
      ));
    }

    // ─── 6. Format ───
    final ext = imagePath.split('.').last.toLowerCase();
    if (spec.format == 'jpg' && ext != 'jpg' && ext != 'jpeg') {
      issues.add(ComplianceIssue(
        code: 'FORMAT',
        severity: 'warning',
        fix: 'reformat',
        data: {
          'expected': spec.format.toUpperCase(),
          'got': ext.toUpperCase(),
        },
      ));
    }

    // ─── 7. Transparent background check (PNG) ───
    if (ext == 'png' && spec.bgHex == '#FFFFFF') {
      final hasAlpha = im.numChannels == 4;
      if (hasAlpha) {
        var alphaCount = 0;
        var total = 0;
        for (var y = 0; y < im.height; y += 10) {
          for (var x = 0; x < im.width; x += 10) {
            if (im.getPixel(x, y).a < 255) alphaCount++;
            total++;
          }
        }
        if (total > 0 && alphaCount / total > 0.1) {
          issues.add(const ComplianceIssue(
            code: 'TRANSPARENT_BG',
            severity: 'warning',
            fix: 'flatten_white',
          ));
        }
      }
    }

    return ComplianceResult(
      passed: issues.where((i) => i.severity == 'error').isEmpty,
      issues: issues,
      metadata: {
        'width': im.width,
        'height': im.height,
        'fileSize': fileSize,
        'format': ext,
        'platform': spec.name,
      },
    );
  }

  double _coverage(img.Image im) {
    final bg = _avgCorners(im);
    final visited = Uint8List(im.width * im.height);
    final queue = <int>[];
    for (var x = 0; x < im.width; x++) {
      queue.add(x);
      queue.add((im.height - 1) * im.width + x);
    }
    for (var y = 0; y < im.height; y++) {
      queue.add(y * im.width);
      queue.add(y * im.width + im.width - 1);
    }
    var head = 0, bgCount = 0;
    final maxIter = im.width * im.height ~/ 2;
    while (head < queue.length && bgCount < maxIter) {
      final idx = queue[head++];
      if (visited[idx] == 1) continue;
      visited[idx] = 1;
      final x = idx % im.width;
      final y = idx ~/ im.width;
      final p = im.getPixel(x, y);
      if (_dist(p.r, p.g, p.b, bg[0], bg[1], bg[2]) > 60) continue;
      bgCount++;
      if (x > 0) queue.add(idx - 1);
      if (x < im.width - 1) queue.add(idx + 1);
      if (y > 0) queue.add(idx - im.width);
      if (y < im.height - 1) queue.add(idx + im.width);
    }
    return 1.0 - (bgCount / (im.width * im.height));
  }

  List<int> _avgCorners(img.Image im) {
    final left = math.min(5, im.width - 1);
    final right = math.max(0, im.width - 6);
    final top = math.min(5, im.height - 1);
    final bottom = math.max(0, im.height - 6);
    final pts = [
      im.getPixel(left, top),
      im.getPixel(right, top),
      im.getPixel(left, bottom),
      im.getPixel(right, bottom),
    ];
    var r = 0, g = 0, b = 0;
    for (final p in pts) {
      r += p.r.toInt();
      g += p.g.toInt();
      b += p.b.toInt();
    }
    return [r ~/ 4, g ~/ 4, b ~/ 4];
  }

  double _dist(num r1, num g1, num b1, int r2, int g2, int b2) {
    final dr = r1 - r2, dg = g1 - g2, db = b1 - b2;
    return (dr * dr + dg * dg + db * db) / 1000.0;
  }
}

// ═══════════════════════════════════════════════════════════════
// Export Service (Complete)
// ═══════════════════════════════════════════════════════════════
class ComplianceExportService {
  Future<File> export(
    String inputPath, {
    required String format,
    int? size,
    int quality = 92,
  }) async {
    final bytes = await File(inputPath).readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      throw const FormatException('Cannot decode image for export');
    }
    var im = decoded;
    if (size != null) {
      im = img.copyResize(im, width: size, height: size, maintainAspect: false);
    }

    final outPath = nextOutputPath(inputPath, '_out', ext: format);

    if (format == 'png') {
      await File(outPath).writeAsBytes(img.encodePng(im));
      return File(outPath);
    }

    final tempExt = format == 'webp' ? 'png' : 'jpg';
    final tempBytes = format == 'webp'
        ? img.encodePng(im)
        : img.encodeJpg(flattenOntoWhite(im), quality: 95);
    final tempPath = nextOutputPath(inputPath, '_tmp', ext: tempExt);
    try {
      await File(tempPath).writeAsBytes(tempBytes);
      final compressed = await FlutterImageCompress.compressAndGetFile(
        tempPath,
        outPath,
        format: switch (format) {
          'webp' => CompressFormat.webp,
          'heic' => CompressFormat.heic,
          _ => CompressFormat.jpeg,
        },
        quality: quality,
        minWidth: im.width,
        minHeight: im.height,
      );
      if (compressed != null) return File(outPath);
    } finally {
      try {
        await File(tempPath).delete();
      } catch (_) {}
    }

    final fallback = nextOutputPath(inputPath, '_out', ext: 'png');
    await File(fallback).writeAsBytes(img.encodePng(im));
    return File(fallback);
  }

  Future<List<File>> batchExport(
    List<String> inputs, {
    required String format,
    int? size,
  }) async {
    final results = <File>[];
    for (final p in inputs) {
      results.add(await export(p, format: format, size: size));
    }
    return results;
  }
}
