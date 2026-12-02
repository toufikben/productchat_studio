import 'dart:async';
import 'dart:io';

import 'package:image/image.dart' as img;
import '../models/edit_request.dart';
import '../models/platform_spec.dart';
import 'ai_service.dart';
import 'compliance_service.dart';
import 'history_service.dart';
import 'product_fidelity_service.dart';
import 'smart_analysis_service.dart';
import 'seika_service.dart';
import 'output_paths.dart';

class OperationPlanStep {
  final String operation;
  final bool enabled;
  final String reason;
  final double confidence;
  final List<String> dependencies;
  final int estimatedCost;

  const OperationPlanStep({
    required this.operation,
    required this.enabled,
    required this.reason,
    required this.confidence,
    this.dependencies = const [],
    this.estimatedCost = 0,
  });
}

/// A deterministic, local decision produced from image statistics.
class SmartProcessingPlan {
  final bool removeBackground;
  final bool replaceBackground;
  final bool enhance;
  final bool relight;
  final bool generateShadow;
  final bool crop;
  final bool inpaint;
  final bool fidelityCheck;
  final bool complianceCheck;
  final List<String> reasons;
  final List<OperationPlanStep> steps;

  const SmartProcessingPlan({
    required this.removeBackground,
    required this.replaceBackground,
    required this.enhance,
    required this.relight,
    required this.generateShadow,
    required this.crop,
    required this.inpaint,
    required this.fidelityCheck,
    required this.complianceCheck,
    required this.reasons,
    this.steps = const [],
  });
}

class SmartImageAnalysis {
  final int width;
  final int height;
  final double aspectRatio;
  final bool hasAlpha;
  final double backgroundCoverage;
  final double brightness;
  final double edgeDensity;
  final double productCoverage;
  final double confidence;

  const SmartImageAnalysis({
    required this.width,
    required this.height,
    required this.aspectRatio,
    required this.hasAlpha,
    required this.backgroundCoverage,
    required this.brightness,
    required this.edgeDensity,
    required this.productCoverage,
    required this.confidence,
  });
}

class SmartProductPhotoResult {
  final bool ok;
  final String? outputPath;
  final SmartImageAnalysis? analysis;
  final SmartProcessingPlan? plan;
  final FidelityResult? fidelity;
  final ComplianceResult? compliance;
  final List<String> completedSteps;
  final String? error;

  const SmartProductPhotoResult({
    required this.ok,
    this.outputPath,
    this.analysis,
    this.plan,
    this.fidelity,
    this.compliance,
    this.completedSteps = const [],
    this.error,
  });
}

class SmartPlanResult {
  final bool ok;
  final SmartImageAnalysis? analysis;
  final SmartProcessingPlan? plan;
  final String? error;

  const SmartPlanResult(
      {this.ok = false, this.analysis, this.plan, this.error});
}

/// Offline-first orchestration for the flagship product-photo workflow.
/// The planner intentionally uses statistics only; local/native operations are
/// invoked lazily and only when their plan flag is enabled.
class SmartProductPhotoEngine {
  SmartProductPhotoEngine({
    SmartAnalysisService? analysis,
    ProductFidelityService? fidelity,
    ComplianceExportService? exporter,
    HistoryService? history,
    BorderCutService? backgroundRemover,
    BasicEnhanceService? enhancer,
    ShadowService? shadow,
    RelightService? relight,
    SeikaService? inpainting,
  })  : _analysis = analysis ?? SmartAnalysisService(),
        _fidelity = fidelity ?? ProductFidelityService(),
        _exporter = exporter ?? ComplianceExportService(),
        _history = history ?? historyService,
        _backgroundRemover = backgroundRemover ?? BorderCutService(),
        _enhancer = enhancer ?? BasicEnhanceService(),
        _shadow = shadow ?? ShadowService(),
        _relight = relight ?? RelightService(),
        _inpainting = inpainting ?? SeikaService();

  final SmartAnalysisService _analysis;
  final ProductFidelityService _fidelity;
  final ComplianceExportService _exporter;
  final HistoryService _history;
  final BorderCutService _backgroundRemover;
  final BasicEnhanceService _enhancer;
  final ShadowService _shadow;
  final RelightService _relight;
  final SeikaService _inpainting;

  Future<SmartPlanResult> plan(String inputPath) async {
    if (inputPath.trim().isEmpty || !await File(inputPath).exists()) {
      return const SmartPlanResult(error: 'Image file was not found');
    }
    final analyzed = await _analysis.analyze(inputPath);
    if (!analyzed.ok) {
      return SmartPlanResult(error: analyzed.error ?? 'Image analysis failed');
    }
    final image = _toAnalysis(analyzed);
    return SmartPlanResult(
      ok: true,
      analysis: image,
      plan: _plan(
        image,
        forceBackgroundRemoval: false,
        forceEnhancement: false,
        forceRelight: false,
        forceShadow: false,
      ),
    );
  }

  Future<SmartProductPhotoResult> run(
    String inputPath, {
    int exportSize = 2000,
    String exportFormat = 'jpg',
    bool forceBackgroundRemoval = false,
    bool forceEnhancement = false,
    bool forceRelight = false,
    bool forceShadow = false,
    String? backgroundColor,
    String? backgroundGradientEnd,
    String? inpaintMaskPath,
    bool Function()? isCancelled,
    void Function(String step)? onStep,
  }) async {
    final decision = await plan(inputPath);
    if (!decision.ok || decision.analysis == null) {
      return SmartProductPhotoResult(
          ok: false, error: decision.error ?? 'Image analysis failed');
    }
    final image = decision.analysis!;
    final processingPlan = _plan(image,
        forceBackgroundRemoval: forceBackgroundRemoval,
        forceEnhancement: forceEnhancement,
        forceRelight: forceRelight,
        forceShadow: forceShadow,
        replaceBackground: backgroundColor != null,
        inpaint:
            inpaintMaskPath != null && await File(inpaintMaskPath).exists());
    final completed = <String>[];
    var current = inputPath;
    FidelityResult? fidelity;
    ComplianceResult? compliance;

    Future<bool> cancelled() async => isCancelled?.call() ?? false;
    Future<SmartProductPhotoResult?> step(
        String name, Future<EditResult> Function() action) async {
      if (await cancelled())
        return SmartProductPhotoResult(
            ok: false,
            analysis: image,
            plan: processingPlan,
            completedSteps: completed,
            error: 'Operation cancelled');
      onStep?.call(name);
      final result = await action();
      if (!result.ok || result.outputPath == null) {
        return SmartProductPhotoResult(
            ok: false,
            analysis: image,
            plan: processingPlan,
            completedSteps: completed,
            error: result.error ?? '$name failed');
      }
      current = result.outputPath!;
      completed.add(name);
      return null;
    }

    if (processingPlan.removeBackground) {
      final failure = await step(
          'Removing background', () => _backgroundRemover.removeBg(current));
      if (failure != null) return failure;
    }
    if (processingPlan.replaceBackground) {
      final replacement = await _replaceBackground(
        current,
        backgroundColor: backgroundColor!,
        gradientEnd: backgroundGradientEnd,
      );
      if (!replacement.ok || replacement.outputPath == null) {
        return SmartProductPhotoResult(
          ok: false,
          analysis: image,
          plan: processingPlan,
          completedSteps: completed,
          error: replacement.error ?? 'Background replacement failed',
        );
      }
      current = replacement.outputPath!;
      completed.add('Replacing background');
    }
    if (processingPlan.inpaint && inpaintMaskPath != null) {
      final failure = await step(
        'Inpainting masked area',
        () => _inpainting.inpaint(current, inpaintMaskPath),
      );
      if (failure != null) return failure;
    }
    if (processingPlan.relight) {
      final failure =
          await step('Correcting lighting', () => _relight.relight(current));
      if (failure != null) return failure;
    }
    if (processingPlan.generateShadow) {
      final failure = await step(
          'Creating product shadow', () => _shadow.addShadow(current));
      if (failure != null) return failure;
    }
    if (processingPlan.crop) {
      final failure =
          await step('Cropping composition', () => _cropToSquare(current));
      if (failure != null) return failure;
    }
    if (processingPlan.enhance) {
      final failure =
          await step('Enhancing details', () => _enhancer.enhance(current));
      if (failure != null) return failure;
    }

    if (await cancelled()) {
      return SmartProductPhotoResult(
          ok: false,
          analysis: image,
          plan: processingPlan,
          completedSteps: completed,
          error: 'Operation cancelled');
    }
    onStep?.call('Checking product fidelity');
    fidelity =
        await _fidelity.check(originalPath: inputPath, editedPath: current);
    completed.add('Checking product fidelity');
    if (fidelity.status == FidelityStatus.reject) {
      return SmartProductPhotoResult(
          ok: false,
          analysis: image,
          plan: processingPlan,
          fidelity: fidelity,
          completedSteps: completed,
          error: 'Product fidelity check rejected the result');
    }
    if (processingPlan.complianceCheck) {
      onStep?.call('Checking export compliance');
      compliance = await ComplianceService().check(
        current,
        const PlatformSpec('Catalog', 512, recommendedSize: 2000),
      );
      completed.add('Checking export compliance');
    }
    onStep?.call('Exporting result');
    final output =
        await _exporter.export(current, format: exportFormat, size: exportSize);
    if (!await output.exists()) {
      return SmartProductPhotoResult(
          ok: false,
          analysis: image,
          plan: processingPlan,
          fidelity: fidelity,
          compliance: compliance,
          completedSteps: completed,
          error: 'Export did not create a file');
    }
    completed.add('Exporting result');
    await _history.record(
      path: output.path,
      originalPath: inputPath,
      operation: 'smart_product_photo',
      operations: completed,
      parameters: {
        'exportSize': exportSize,
        'exportFormat': exportFormat,
        'removeBackground': processingPlan.removeBackground,
        'enhance': processingPlan.enhance,
        'relight': processingPlan.relight,
        'generateShadow': processingPlan.generateShadow,
        'crop': processingPlan.crop,
      },
      fidelityStatus: fidelity!.status.name,
      exportFormat: exportFormat,
      width: image.width,
      height: image.height,
    );
    return SmartProductPhotoResult(
        ok: true,
        outputPath: output.path,
        analysis: image,
        plan: processingPlan,
        fidelity: fidelity,
        compliance: compliance,
        completedSteps: completed);
  }

  SmartImageAnalysis _toAnalysis(AnalysisResult result) {
    final m = result.metadata;
    final width = (m['width'] as num?)?.toInt() ?? 0;
    final height = (m['height'] as num?)?.toInt() ?? 0;
    final background =
        (((m['bg_complexity'] as num?)?.toDouble() ?? 0).clamp(0.0, 1.0))
            .toDouble();
    final coverage =
        (((m['coverage'] as num?)?.toDouble() ?? 0).clamp(0.0, 1.0)).toDouble();
    final brightness = (m['brightness'] as num?)?.toDouble() ?? 128;
    return SmartImageAnalysis(
      width: width,
      height: height,
      aspectRatio: height == 0 ? 0 : width / height,
      hasAlpha: false,
      backgroundCoverage: background,
      brightness: brightness,
      edgeDensity: background,
      productCoverage: coverage,
      confidence: result.ok ? .75 : 0,
    );
  }

  SmartProcessingPlan _plan(
    SmartImageAnalysis image, {
    required bool forceBackgroundRemoval,
    required bool forceEnhancement,
    required bool forceRelight,
    required bool forceShadow,
    bool replaceBackground = false,
    bool inpaint = false,
  }) {
    final reasons = <String>[];
    final remove = forceBackgroundRemoval ||
        replaceBackground ||
        image.backgroundCoverage > .25 ||
        image.productCoverage < .35;
    final enhance =
        forceEnhancement || image.width < 1000 || image.height < 1000;
    final relight =
        forceRelight || image.brightness < 90 || image.brightness > 220;
    final shadow = forceShadow ||
        image.productCoverage > .25 && image.backgroundCoverage < .30;
    if (remove)
      reasons
          .add('Background complexity or product coverage requires isolation');
    if (enhance) reasons.add('Image resolution suggests local enhancement');
    if (relight) reasons.add('Brightness is outside the studio range');
    if (shadow) reasons.add('Product appears suitable for a contact shadow');
    if (replaceBackground)
      reasons.add('A deterministic local background was explicitly requested');
    if (inpaint) reasons.add('A real mask was supplied and passed to LaMa');
    if (!remove && !enhance && !relight && !shadow)
      reasons.add('Image is already suitable; expensive stages are skipped');
    return SmartProcessingPlan(
      removeBackground: remove,
      replaceBackground: replaceBackground,
      enhance: enhance,
      relight: relight,
      generateShadow: shadow,
      crop: image.productCoverage < .35,
      inpaint: inpaint,
      fidelityCheck: true,
      complianceCheck: true,
      reasons: reasons,
      steps: [
        OperationPlanStep(
            operation: 'remove_background',
            enabled: remove,
            reason: remove
                ? 'Complex background or low coverage'
                : 'Background is acceptable',
            confidence: image.confidence,
            dependencies: const ['image_analysis'],
            estimatedCost: remove ? 1 : 0),
        OperationPlanStep(
            operation: 'replace_background',
            enabled: replaceBackground,
            reason: replaceBackground
                ? 'Explicit deterministic background request'
                : 'No replacement requested',
            confidence: replaceBackground ? .99 : .95,
            dependencies:
                replaceBackground ? const ['remove_background'] : const []),
        OperationPlanStep(
            operation: 'inpaint',
            enabled: inpaint,
            reason:
                inpaint ? 'Real mask available' : 'No trusted mask available',
            confidence: inpaint ? .9 : .99,
            dependencies: const ['mask'],
            estimatedCost: inpaint ? 3 : 0),
        OperationPlanStep(
            operation: 'relight',
            enabled: relight,
            reason: relight
                ? 'Brightness is outside range'
                : 'Lighting is acceptable',
            confidence: image.confidence,
            estimatedCost: relight ? 1 : 0),
        OperationPlanStep(
            operation: 'shadow',
            enabled: shadow,
            reason: shadow ? 'Product appears suitable' : 'Shadow not needed',
            confidence: image.confidence,
            estimatedCost: shadow ? 1 : 0),
        OperationPlanStep(
            operation: 'enhance',
            enabled: enhance,
            reason: enhance
                ? 'Resolution suggests enhancement'
                : 'Resolution is acceptable',
            confidence: image.confidence,
            estimatedCost: enhance ? 2 : 0),
      ],
    );
  }

  Future<EditResult> _cropToSquare(String inputPath) async {
    try {
      final source = img.decodeImage(await File(inputPath).readAsBytes());
      if (source == null) return const EditResult.failure('Crop decode failed');
      final side = source.width < source.height ? source.width : source.height;
      final left = (source.width - side) ~/ 2;
      final top = (source.height - side) ~/ 2;
      final cropped =
          img.copyCrop(source, x: left, y: top, width: side, height: side);
      final path = nextOutputPath(inputPath, '_cropped');
      await File(path).writeAsBytes(img.encodePng(cropped));
      return EditResult.success(outputPath: path, creditsUsed: 0);
    } catch (error) {
      return EditResult.failure('Crop failed: $error');
    }
  }

  Future<EditResult> _replaceBackground(
    String inputPath, {
    required String backgroundColor,
    String? gradientEnd,
  }) async {
    try {
      final source = img.decodeImage(await File(inputPath).readAsBytes());
      if (source == null)
        return const EditResult.failure('Background replacement decode failed');
      final start = _parseColor(backgroundColor);
      final end = _parseColor(gradientEnd ?? backgroundColor);
      final canvas =
          img.Image(width: source.width, height: source.height, numChannels: 4);
      for (var y = 0; y < canvas.height; y++) {
        final t = canvas.height <= 1 ? 0.0 : y / (canvas.height - 1);
        final color = img.ColorRgb8(
          (start[0] + (end[0] - start[0]) * t).round(),
          (start[1] + (end[1] - start[1]) * t).round(),
          (start[2] + (end[2] - start[2]) * t).round(),
        );
        for (var x = 0; x < canvas.width; x++) {
          canvas.setPixel(x, y, color);
        }
      }
      img.compositeImage(canvas, source);
      final path = nextOutputPath(inputPath, '_background');
      await File(path).writeAsBytes(img.encodePng(canvas));
      return EditResult.success(outputPath: path);
    } catch (error) {
      return EditResult.failure('Background replacement failed: $error');
    }
  }

  List<int> _parseColor(String value) {
    final normalized = value.replaceFirst('#', '');
    final hex = normalized.length == 6 ? normalized : 'FFFFFF';
    final parsed = int.tryParse(hex, radix: 16) ?? 0xFFFFFF;
    return [(parsed >> 16) & 0xFF, (parsed >> 8) & 0xFF, parsed & 0xFF];
  }
}
