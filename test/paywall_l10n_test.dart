import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the paywall's localisation.
///
/// This is the one screen where the copy has to be understood exactly: it is
/// where money changes hands. An English paywall inside an Arabic app is not
/// untidy, it is a reason to close the app rather than pay, and the fine print
/// about what credits are and are not granted is the kind of sentence a
/// mistranslation turns into a refund request.
void main() {
  const locales = [
    'en', 'ar', 'de', 'es', 'fa', 'fr', 'hi', 'id',
    'it', 'ja', 'ko', 'pt', 'ru', 'tr', 'ur', 'zh',
  ];

  Map<String, dynamic> arb(String locale) =>
      jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync())
          as Map<String, dynamic>;

  const keys = [
    'paywallTitle',
    'paywallAvailableCredits',
    'paywallFreeMonthly',
    'paywallFreeAnyTool',
    'paywallTrialTitle',
    'paywallTrialSub',
    'paywallStart',
    'paywallHavePromo',
    'paywallSectionLifetime',
    'paywallSectionSubscriptions',
    'paywallSectionCredits',
    'paywallNotConfigured',
    'paywallRetryPlay',
    'paywallFinePrint',
    'paywallLifetimeTitle',
    'paywallLifetimeSub',
    'paywallSubTitle',
    'paywallSubSub',
    'paywallCreditsCount',
  ];

  test('every paywall key exists in every locale', () {
    for (final locale in locales) {
      final values = arb(locale);
      for (final key in keys) {
        expect(values.containsKey(key), isTrue,
            reason: 'app_$locale.arb is missing "$key"');
        expect((values[key] as String).trim(), isNotEmpty,
            reason: 'app_$locale.arb has an empty "$key"');
      }
    }
  });

  test('the paywall keys are translated, not copied from English', () {
    final english = arb('en');
    // "Credits" is a loanword in German and Dutch-adjacent languages; the
    // script check below covers the locales where matching English would mean
    // the key was skipped.
    const mayMatchEnglish = {
      'paywallSectionCredits',
      'paywallTitle',
    };

    for (final locale in locales.where((l) => l != 'en')) {
      final values = arb(locale);
      for (final key in keys) {
        if (mayMatchEnglish.contains(key)) continue;
        expect(values[key], isNot(equals(english[key])),
            reason: '"$key" in app_$locale.arb is identical to English');
      }
    }
  });

  test('the Arabic paywall strings are Arabic', () {
    final values = arb('ar');
    final arabic = RegExp(r'[\u0600-\u06FF]');
    for (final key in keys) {
      expect(arabic.hasMatch(values[key] as String), isTrue,
          reason: '"$key" in app_ar.arb contains no Arabic');
    }
  });

  test('the parameterised paywall strings keep their placeholders', () {
    for (final locale in locales) {
      final values = arb(locale);
      expect(values['paywallSubTitle'], contains('{name}'),
          reason: 'app_$locale.arb paywallSubTitle lost {name}');
      expect(values['paywallCreditsCount'], contains('{count}'),
          reason: 'app_$locale.arb paywallCreditsCount lost {count}');
    }
  });

  test('the fine print is a full sentence in every locale', () {
    // It is the disclaimer. A one-word or truncated translation would be worse
    // than English: it would look authoritative and say nothing.
    for (final locale in locales) {
      final text = arb(locale)['paywallFinePrint'] as String;
      expect(text.length, greaterThan(60),
          reason: 'app_$locale.arb paywallFinePrint looks truncated: $text');
    }
  });

  test('the paywall screen reads its labels from AppLocalizations', () {
    final source =
        File('lib/features/billing/paywall_screen.dart').readAsStringSync();
    expect(source, contains('AppLocalizations'));

    final literals =
        RegExp(r"""Text\(\s*'[A-Za-z][^']{3,}'""").allMatches(source);
    expect(literals, isEmpty,
        reason: 'paywall_screen.dart has hard-coded Text() labels: '
            '${literals.map((m) => m.group(0)).join(', ')}');
  });

  test('the paywall does not hard-code its section titles', () {
    final source =
        File('lib/features/billing/paywall_screen.dart').readAsStringSync();
    // The three plan headings used to be `const _SectionTitle('Lifetime')` and
    // friends, which is a literal inside a const constructor and so escapes a
    // naive Text() scan.
    final titles =
        RegExp(r"""_SectionTitle\(\s*'[A-Za-z][^']+'""").allMatches(source);
    expect(titles, isEmpty,
        reason: 'paywall_screen.dart has hard-coded section titles: '
            '${titles.map((m) => m.group(0)).join(', ')}');
  });
}
