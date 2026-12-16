import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:productchat_studio/features/checkup/checkup_l10n.dart';
import 'package:productchat_studio/l10n/app_localizations_ar.dart';
import 'package:productchat_studio/l10n/app_localizations_en.dart';
import 'package:productchat_studio/models/platform_spec.dart';
import 'package:productchat_studio/services/compliance_service.dart';
import 'package:productchat_studio/services/product_fidelity_service.dart';

/// Guards the wording for the two checks the pipeline runs.
///
/// Both services used to return finished English sentences, so a rejected
/// fidelity check or a failed marketplace rule read as English in all sixteen
/// languages. They return codes and numbers now; these tests pin that the codes
/// survive the trip into a sentence, and that an unknown code produces nothing
/// rather than English or an empty row.
void main() {
  final en = AppLocalizationsEn();
  final ar = AppLocalizationsAr();

  group('fidelity wording', () {
    FidelityDeviation dev(String type, double value) =>
        FidelityDeviation(type: type, value: value, severity: 'high');

    test('every measured deviation has a sentence in both languages', () {
      for (final type in [
        'color',
        'silhouette',
        'aspect',
        'edges',
        'lighting',
      ]) {
        final e = en.fidelityDeviationLabel(dev(type, 0.42));
        final a = ar.fidelityDeviationLabel(dev(type, 0.42));
        expect(e, isNotNull, reason: '$type has no English sentence');
        expect(a, isNotNull, reason: '$type has no Arabic sentence');
        expect(a, isNot(e), reason: '$type reads the same in Arabic');
      }
    });

    test('the measurement appears as a percentage in both languages', () {
      // 0.42 is 42%, and the number has to reach the reader - a deviation
      // sentence without its number cannot tell "slightly off" from "wrong".
      expect(en.fidelityDeviationLabel(dev('color', 0.42)), contains('42'));
      expect(ar.fidelityDeviationLabel(dev('color', 0.42)), contains('42'));
    });

    test('an unknown metric produces no sentence', () {
      // A build that adds a metric without wording must show nothing: an
      // English fallback would be worse than silence in a translated app.
      expect(en.fidelityDeviationLabel(dev('brandNewMetric', 0.9)), isNull);
    });

    test('a pass and a warning are different headlines', () {
      final pass = FidelityResult(
        passed: true,
        status: FidelityStatus.pass,
        score: 0.95,
        deviations: const [],
      );
      final warn = FidelityResult(
        passed: false,
        status: FidelityStatus.warning,
        score: 0.6,
        deviations: [dev('color', 0.2)],
      );
      expect(en.fidelityHeadline(pass), isNot(en.fidelityHeadline(warn)));
      expect(ar.fidelityHeadline(pass), isNot(ar.fidelityHeadline(warn)));
    });

    test('the detail list drops the unreadable deviates', () {
      // decode/error are whole-check failures, not measurements; listing them
      // among percentages would read as another measurement.
      final r = FidelityResult(
        passed: false,
        status: FidelityStatus.reject,
        score: 0.1,
        deviations: [
          dev('color', 0.5),
          dev('decode', 1),
          dev('error', 1),
          dev('unknown', 0.3),
        ],
      );
      expect(en.fidelityDetails(r), hasLength(1));
    });
  });

  group('compliance wording', () {
    test('a size finding carries both of its numbers', () {
      const issue = ComplianceIssue(
        code: 'DIMENSIONS',
        severity: 'error',
        fix: 'resize',
        data: {
          'width': 640,
          'height': 480,
          'minSize': 1000,
          'recommended': 2000
        },
      );
      final sentence = en.complianceIssueLabel(issue);
      expect(sentence, isNotNull);
      for (final n in ['640', '480', '1000']) {
        expect(sentence, contains(n), reason: 'lost $n from the sentence');
      }
      // The fix names the same recommendation the finding did.
      expect(en.complianceFixLabel(issue), contains('2000'));
    });

    test('the coverage finding names the marketplace threshold, not 85', () {
      // The threshold belongs to the spec. Hard-coding 85 here is what let an
      // eBay check quote Amazon's rule.
      const issue = ComplianceIssue(
        code: 'LOW_COVERAGE',
        severity: 'warning',
        fix: 'crop_closer',
        data: {'percent': 62, 'required': 75},
      );
      final sentence = en.complianceIssueLabel(issue);
      expect(sentence, contains('62'));
      expect(sentence, contains('75'));
    });

    test('a file-size limit comes from the finding, not a literal', () {
      const issue = ComplianceIssue(
        code: 'FILE_SIZE',
        severity: 'warning',
        fix: 'compress',
        data: {'mb': '14.2', 'limit': 20},
      );
      final sentence = en.complianceIssueLabel(issue);
      expect(sentence, contains('14.2'));
      expect(sentence, contains('20'));
    });

    test('every code the service can emit has a sentence', () {
      // The service's codes, by name. A code with no wording would render as an
      // empty row under a heading that promised to say what is wrong.
      for (final code in [
        'DECODE',
        'DIMENSIONS',
        'DIMENSIONS_SUBOPTIMAL',
        'NOT_SQUARE',
        'BG_NOT_WHITE',
        'LOW_COVERAGE',
        'FILE_SIZE',
        'FORMAT',
        'TRANSPARENT_BG',
      ]) {
        final issue = ComplianceIssue(
          code: code,
          severity: 'warning',
          data: const {
            'width': 800,
            'height': 600,
            'minSize': 1000,
            'recommended': 2000,
            'percent': 60,
            'required': 85,
            'mb': '12.0',
            'limit': 10,
            'expected': 'JPG',
            'got': 'PNG',
          },
        );
        expect(en.complianceIssueLabel(issue), isNotNull, reason: code);
        expect(ar.complianceIssueLabel(issue), isNotNull, reason: code);
      }
    });

    test('every fix id has wording', () {
      for (final fix in [
        'resize',
        'upscale',
        'crop_square',
        'replace_background',
        'crop_closer',
        'compress',
        'reformat',
        'flatten_white',
      ]) {
        final issue = ComplianceIssue(
          code: 'DIMENSIONS',
          severity: 'error',
          fix: fix,
          data: const {'recommended': 2000, 'expected': 'JPG'},
        );
        expect(en.complianceFixLabel(issue), isNotNull, reason: fix);
      }
    });

    test('an unknown code produces nothing', () {
      const issue = ComplianceIssue(
        code: 'SOMETHING_NEW',
        severity: 'info',
      );
      expect(en.complianceIssueLabel(issue), isNull);
    });

    test('Arabic sentences differ from English', () {
      const issue = ComplianceIssue(
        code: 'TRANSPARENT_BG',
        severity: 'warning',
        fix: 'flatten_white',
      );
      expect(ar.complianceIssueLabel(issue),
          isNot(en.complianceIssueLabel(issue)));
      expect(ar.complianceFixLabel(issue), isNot(en.complianceFixLabel(issue)));
    });
  });

  group('proving the source carries no sentences', () {
    test('the fidelity service holds no message field', () async {
      final src = await _read('lib/services/product_fidelity_service.dart');
      expect(src, isNot(contains('message')));
    });

    test('every marketplace spec is a real one', () {
      // The placeholder "Catalog" spec passed a 512px floor for everything,
      // which is below every real marketplace minimum.
      expect(PlatformSpec.all, hasLength(5));
      for (final spec in PlatformSpec.all) {
        expect(spec.name, isNot('Catalog'));
        expect(spec.minSize, greaterThanOrEqualTo(500));
        expect(spec.recommendedSize, greaterThanOrEqualTo(spec.minSize));
        expect(spec.minCoverage, greaterThan(0));
      }
      expect(PlatformSpec.byName('eBay'), PlatformSpec.ebay);
      // An unknown name falls back to the strictest spec, so a wrong name
      // over-asks rather than ships something a marketplace rejects.
      expect(PlatformSpec.byName('nonsense'), PlatformSpec.amazon);
    });
  });
}

Future<String> _read(String path) => File(path).readAsString();
