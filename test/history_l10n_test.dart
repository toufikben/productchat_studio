import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:productchat_studio/features/history/history_l10n.dart';
import 'package:productchat_studio/l10n/app_localizations_ar.dart';
import 'package:productchat_studio/l10n/app_localizations_en.dart';

/// Guards for the history, timeline, recipes and presets screens.
///
/// The most important check here is not translation but *staleness*. The
/// timeline's filter menu was a hard-coded list that still offered Shadow,
/// Relight and Colorize - operations the app replaced with the lighting engine
/// and white balance respectively. A user could filter by Shadow, see an empty
/// list, and reasonably conclude their edits had been lost. The filter list now
/// comes from `HistoryOpL10n.filterableOps`, and the tests pin both directions:
/// no dead operation is offered, and no live one is missing.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const locales = [
    'en', 'ar', 'de', 'es', 'fa', 'fr', 'hi', 'id',
    'it', 'ja', 'ko', 'pt', 'ru', 'tr', 'ur', 'zh',
  ];

  Map<String, dynamic> arb(String locale) =>
      jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync())
          as Map<String, dynamic>;

  group('ARB parity', () {
    test('every locale has the history, timeline, recipe and preset keys', () {
      const keys = [
        'historyClearTooltip',
        'historyEmptyEdits',
        'historyDeleteTooltip',
        'historyFreeLimit',
        'timelineTitle',
        'timelineAll',
        'timelineEmptyTitle',
        'timelineEmptySub',
        'timelineToday',
        'timelineYesterday',
        'timelineUnknownDate',
        'recipesTitle',
        'recipeCleanTitle',
        'recipeCleanBody',
        'recipeShadowTitle',
        'recipeShadowBody',
        'recipeExportTitle',
        'recipeExportBody',
        'presetsTitle',
        'presetsEmptyTitle',
        'presetsEmptySub',
        'presetsNew',
        'presetsNameHint',
        'presetsCount',
      ];

      for (final locale in locales) {
        final json = arb(locale);
        for (final key in keys) {
          expect(json.containsKey(key), isTrue,
              reason: 'app_$locale.arb is missing "$key"');
        }
      }
    });

    test('no string from this batch was left in English', () {
      final en = arb('en');
      // presetsCount's Arabic is "{count} عملية" and de's "Website"-style
      // loanwords do not occur here, so a straight inequality check is honest.
      final keys = en.keys.where((k) =>
          k.startsWith('timeline') ||
          k.startsWith('recipe') ||
          k.startsWith('presets') ||
          k.startsWith('historyFree') ||
          k.startsWith('historyEmpty') ||
          k.startsWith('historyClear') ||
          k.startsWith('historyDelete'));

      for (final locale in locales.where((l) => l != 'en')) {
        final json = arb(locale);
        for (final key in keys) {
          expect(json[key], isNot(equals(en[key])),
              reason: 'app_$locale.arb copied the English "$key"');
        }
      }
    });

    test('historyFreeLimit keeps its count placeholder', () {
      for (final locale in locales) {
        expect(arb(locale)['historyFreeLimit'].toString(),
            contains('{count}'),
            reason: 'app_$locale.arb dropped {count} from historyFreeLimit');
      }
    });
  });

  group('operation labels', () {
    test('every filterable operation has a label', () {
      final en = AppLocalizationsEn();
      for (final op in HistoryOpL10n.filterableOps) {
        final label = en.historyOpLabel(op);
        // A missing label falls back to the raw id, which is how a gap would
        // reach a user's screen.
        expect(label, isNot(equals(op)),
            reason: 'no label for filterable operation "$op"');
      }
    });

    test('retired operations are not offered as filters', () {
      // Shadow and relight became the lighting engine; colorize became white
      // balance. Filtering for them can only ever produce an empty list.
      for (final dead in ['shadow', 'relight', 'colorize']) {
        expect(HistoryOpL10n.filterableOps.contains(dead), isFalse,
            reason: '"$dead" is no longer produced and must not be a filter');
      }
    });

    test('old entries still render, they just cannot be filtered for', () {
      // History written by an older build keeps its id, so the label map has
      // to keep knowing those ids even though they are not filterable.
      final en = AppLocalizationsEn();
      expect(en.historyOpLabel('shadow'), isNot(equals('shadow')));
      expect(en.historyOpLabel('relight'), isNot(equals('relight')));
      // `colorize` is genuinely gone - there is no label and no operation - so
      // it falls back to the id, which is the honest result.
      expect(en.historyOpLabel('colorize'), 'colorize');
    });

    test('both upscalers share one label', () {
      // A user does not care which algorithm ran; both produce a bigger image.
      final en = AppLocalizationsEn();
      expect(en.historyOpLabel('upscaleCrisp'),
          en.historyOpLabel('upscaleFaithful'));
    });

    test('an unknown id falls back to itself, not to a blank', () {
      final en = AppLocalizationsEn();
      expect(en.historyOpLabel('somethingNew'), 'somethingNew');
    });

    test('every filterable operation is translated in Arabic', () {
      final en = AppLocalizationsEn();
      final ar = AppLocalizationsAr();
      for (final op in HistoryOpL10n.filterableOps) {
        expect(ar.historyOpLabel(op), isNot(equals(en.historyOpLabel(op))),
            reason: 'operation "$op" was not translated');
      }
    });
  });

  group('source', () {
    test('the timeline filter no longer hard-codes its operations', () {
      // The regression that started this: a literal PopupMenuItem list.
      final source =
          File('lib/features/history/timeline_screen.dart').readAsStringSync();
      expect(source.contains('filterableOps'), isTrue);
      for (final dead in ["Text('Remove BG')", "Text('Colorize')"]) {
        expect(source.contains(dead), isFalse,
            reason: 'timeline still hard-codes $dead');
      }
    });

    test('the history screens do not print the raw operation id', () {
      // `entry.operation` is an id like `removeBg`; printing it directly is
      // the bug this batch fixed.
      for (final path in [
        'lib/features/history/history_screen.dart',
        'lib/features/history/timeline_screen.dart',
      ]) {
        final source = File(path).readAsStringSync();
        expect(source.contains('Text(entry.operation)'), isFalse,
            reason: '$path shows the raw operation id');
      }
    });
  });
}
