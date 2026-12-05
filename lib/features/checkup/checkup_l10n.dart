import '../../../l10n/app_localizations.dart';
import '../../services/compliance_service.dart';
import '../../services/product_fidelity_service.dart';

/// Words for the product-fidelity check.
///
/// `ProductFidelityService` measures how far an edit moved the product and used
/// to return a finished English sentence per deviation ("Colour shift detected:
/// 62%"). It now returns a `type` and a `value`; the sentence is built here so
/// it lands in the reader's language, with the number in their digits.
///
/// The type is a stable id, and an unknown id resolves to null rather than to
/// English — a build that adds a metric without wording should show nothing,
/// not a worse message in the wrong language.
extension FidelityL10n on AppLocalizations {
  /// The sentence for one measured deviation, or null for an id this build
  /// has no wording for.
  String? fidelityDeviationLabel(FidelityDeviation d) {
    final percent = (d.value * 100).round();
    return switch (d.type) {
      'color' => fidelityColor(percent),
      'silhouette' => fidelitySilhouette(percent),
      'aspect' => fidelityAspect(percent),
      'edges' => fidelityEdges(percent),
      'lighting' => fidelityLighting(percent),
      'decode' => fidelityDecode,
      'error' => fidelityFailed,
      _ => null,
    };
  }

  /// The headline for a check result.
  ///
  /// A pass says the product looks unchanged; anything else says the edit moved
  /// it. The two are different claims, so they are different sentences rather
  /// than one sentence with a flag.
  String fidelityHeadline(FidelityResult r) =>
      r.status == FidelityStatus.pass ? fidelityOk : fidelityChangedTitle;

  /// The deviations worth showing, already worded.
  ///
  /// Unknown ids are dropped: a row with no sentence would render as an empty
  /// line, which reads like the check found nothing when it found something it
  /// cannot name.
  List<String> fidelityDetails(FidelityResult r) => [
        for (final d in r.deviations)
          if (d.type != 'decode' && d.type != 'error')
            if (fidelityDeviationLabel(d) case final label?) label,
      ];
}

/// Words for the marketplace compliance check.
///
/// Same shape as the fidelity layer: `ComplianceIssue` carries a `code`, a
/// severity and the numbers behind the finding (`width`, `percent`, `mb`...),
/// and the sentence is assembled here. The numbers travel as data because
/// "Product fills 62%. Amazon requires 85%+" has two numbers whose order
/// changes by language — a pre-formatted string cannot be reordered.
extension ComplianceL10n on AppLocalizations {
  /// The sentence describing a finding, or null for an unknown code.
  String? complianceIssueLabel(ComplianceIssue i) {
    int asInt(String key, [int fallback = 0]) {
      final v = i.data[key];
      if (v is int) return v;
      if (v is num) return v.round();
      return fallback;
    }

    String str(String key, [String fallback = '']) {
      final v = i.data[key];
      return v?.toString() ?? fallback;
    }

    return switch (i.code) {
      'DECODE' => complianceIssueDecode,
      'DIMENSIONS' => complianceIssueDimensions(
          asInt('width'),
          asInt('height'),
          asInt('minSize'),
        ),
      'DIMENSIONS_SUBOPTIMAL' =>
        complianceIssueDimensionsSuboptimal(asInt('recommended')),
      'NOT_SQUARE' => complianceIssueNotSquare,
      'BG_NOT_WHITE' => complianceIssueBgNotWhite,
      'LOW_COVERAGE' => complianceIssueLowCoverage(
          asInt('percent'),
          asInt('required', 85),
        ),
      'FILE_SIZE' => complianceIssueFileSize(str('mb'), asInt('limit', 10)),
      'FORMAT' => complianceIssueFormat(str('expected'), str('got')),
      'TRANSPARENT_BG' => complianceIssueTransparentBg,
      _ => null,
    };
  }

  /// The suggested fix for a finding, or null when there is none.
  ///
  /// `fix` is an id. The size-based fixes read `data['recommended']`, so a fix
  /// names the same number the finding did instead of a second copy of it.
  String? complianceFixLabel(ComplianceIssue i) {
    final recommended = i.data['recommended'];
    final size = recommended is num ? recommended.round() : 0;

    return switch (i.fix) {
      'resize' => complianceFixResize(size),
      'upscale' => complianceFixUpscale(size),
      'crop_square' => complianceFixCropSquare,
      'replace_background' => complianceFixReplaceBg,
      'crop_closer' => complianceFixCropCloser,
      'compress' => complianceFixCompress,
      'reformat' => complianceFixReformat('${i.data['expected'] ?? ''}'),
      'flatten_white' => complianceFixFlattenWhite,
      _ => null,
    };
  }
}
