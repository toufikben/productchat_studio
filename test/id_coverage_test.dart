import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:productchat_studio/features/chat/suggestion_l10n.dart';
import 'package:productchat_studio/features/settings/roadmap_l10n.dart';
import 'package:productchat_studio/l10n/app_localizations_ar.dart';
import 'package:productchat_studio/l10n/app_localizations_en.dart';
import 'package:productchat_studio/services/feature_roadmap_service.dart';
import 'package:productchat_studio/services/smart_analysis_service.dart';

/// Catches id drift between the services and the switches that word their ids.
///
/// Both `SuggestionL10n` and `RoadmapL10n` take a fallback string, which is the
/// right shape for an unknown id. The risk is quieter: a service gains a
/// suggestion or an eleventh roadmap item, nobody adds the case, and the
/// fallback - English - appears in an otherwise translated screen. These tests
/// fail when the two lists stop agreeing, rather than waiting for someone to
/// notice English on an Arabic phone.
void main() {
  final en = AppLocalizationsEn();
  final ar = AppLocalizationsAr();

  group('smart analysis suggestions', () {
    test('every suggestion id the service emits has wording', () {
      // Read the ids out of the service source: a list duplicated in the test
      // would be updated by whoever forgot the switch, and would then pass.
      final emitted = _idsIn('lib/services/smart_analysis_service.dart');
      expect(emitted, isNotEmpty, reason: 'found no suggestion ids');

      for (final id in emitted) {
        final s = AnalysisSuggestion(
          id: id,
          title: 'the service title',
          description: 'the service description',
          iconName: 'icon',
          action: 'removeBg',
          priority: 1,
        );
        expect(s.titleFor(en), isNot('the service title'),
            reason: '$id had no English wording');
        expect(s.titleFor(ar), isNot('the service title'),
            reason: '$id had no Arabic wording');
        expect(s.descriptionFor(en), isNot('the service description'),
            reason: '$id description had no English wording');
        expect(s.descriptionFor(ar), isNot('the service description'),
            reason: '$id description had no Arabic wording');
      }
    });

    test('an unknown suggestion id keeps the service sentence', () {
      // Deliberate: a build that adds a suggestion before its translation is
      // better off showing English than showing an empty card.
      final s = AnalysisSuggestion(
        id: 'not_a_real_id',
        title: 'the service title',
        description: 'the service description',
        iconName: 'icon',
        action: 'removeBg',
        priority: 1,
      );
      expect(s.titleFor(en), 'the service title');
    });
  });

  group('roadmap items', () {
    test('every roadmap id the service emits has wording', () {
      const fallback = '__fallback__';
      for (final item in FeatureRoadmapService.features) {
        expect(en.roadmapTitleFor(item.id, fallback), isNot(fallback),
            reason: '${item.id} title fell back in en');
        expect(ar.roadmapTitleFor(item.id, fallback), isNot(fallback),
            reason: '${item.id} title fell back in ar');
        expect(en.roadmapBodyFor(item.id, fallback), isNot(fallback),
            reason: '${item.id} body fell back in en');
        expect(ar.roadmapBodyFor(item.id, fallback), isNot(fallback),
            reason: '${item.id} body fell back in ar');
      }
    });

    test('an unknown roadmap id keeps the caller fallback', () {
      expect(en.roadmapTitleFor('future_thing', 'fallback'), 'fallback');
    });
  });
}

/// The `id: '...'` literals in a service source file.
Set<String> _idsIn(String path) {
  final src = File(path).readAsStringSync();
  final re = RegExp(r"id:\s*'([a-zA-Z0-9_]+)'");
  return {for (final m in re.allMatches(src)) m.group(1)!};
}
