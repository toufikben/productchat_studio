import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the localisation of the splash tagline and the batch screen.
///
/// Batch is the one Pro feature that processes many photos at once, so its
/// labels are read by exactly the users who paid for the app. A miss there is
/// both the most visible and the most expensive kind.
///
/// Splash is the first screen ever drawn, which makes its tagline the first
/// sentence a user reads. It had been English in every locale since the app was
/// written.
void main() {
  const locales = [
    'en', 'ar', 'de', 'es', 'fa', 'fr', 'hi', 'id',
    'it', 'ja', 'ko', 'pt', 'ru', 'tr', 'ur', 'zh',
  ];

  Map<String, dynamic> arb(String locale) =>
      jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync())
          as Map<String, dynamic>;

  const keys = [
    'splashTagline',
    'batchTitle',
    'batchUnderDevelopment',
    'batchEnabled',
    'batchRequiresPro',
    'batchUpTo100',
    'batchChooseOperation',
    'batchSameOperation',
    'batchSelectImages',
    'batchProgress',
    'batchRetryFailed',
    'batchRetryItem',
    'batchAddShadow',
    'batchPause',
    'batchResume',
  ];

  test('every splash and batch key exists in every locale', () {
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

  test('the batch and splash keys are translated, not copied from English', () {
    final english = arb('en');
    // The app name is a proper noun and batchTitle is a two-word label whose
    // loanword form coincides in a few languages; the script test below is what
    // actually proves those were translated.
    const mayMatchEnglish = <String>{};

    for (final locale in locales.where((l) => l != 'en')) {
      final values = arb(locale);
      for (final key in keys) {
        if (mayMatchEnglish.contains(key)) continue;
        expect(values[key], isNot(equals(english[key])),
            reason: '"$key" in app_$locale.arb is identical to English');
      }
    }
  });

  test('the Arabic splash tagline is Arabic', () {
    final values = arb('ar');
    expect(RegExp(r'[\u0600-\u06FF]').hasMatch(values['splashTagline'] as String),
        isTrue);
  });

  test('the counted batch strings take their numbers as placeholders', () {
    // "3 of 12 completed" must not be built by concatenating a translated
    // fragment and a number: languages reorder the two.
    final values = arb('en');
    expect(values['batchProgress'], contains('{done}'));
    expect(values['batchProgress'], contains('{total}'));
    expect(values['batchRetryFailed'], contains('{count}'));

    for (final key in ['batchProgress', 'batchRetryFailed']) {
      expect(values.containsKey('@$key'), isTrue,
          reason: '"$key" needs placeholder metadata');
    }
  });

  test('every locale keeps both batchProgress placeholders', () {
    // A translation that drops one of them would still generate, and the number
    // would simply vanish from the sentence.
    for (final locale in locales) {
      final text = arb(locale)['batchProgress'] as String;
      expect(text, contains('{done}'),
          reason: 'app_$locale.arb batchProgress lost {done}');
      expect(text, contains('{total}'),
          reason: 'app_$locale.arb batchProgress lost {total}');
    }
  });

  test('the splash and batch screens read their labels from AppLocalizations',
      () {
    for (final path in [
      'lib/features/splash/splash_screen.dart',
      'lib/features/batch/batch_screen.dart',
    ]) {
      final source = File(path).readAsStringSync();
      expect(source, contains('AppLocalizations'),
          reason: '$path does not localise its labels');

      final literals =
          RegExp(r"""Text\(\s*'[A-Za-z][^']{3,}'""").allMatches(source);
      expect(literals, isEmpty,
          reason: '$path has hard-coded Text() labels: '
              '${literals.map((m) => m.group(0)).join(', ')}');
    }
  });

  test('the batch screen does not hard-code its tooltips', () {
    final source = File('lib/features/batch/batch_screen.dart').readAsStringSync();
    final tooltips = RegExp(r"""tooltip:\s*'[A-Za-z][^']{3,}'""")
        .allMatches(source);
    expect(tooltips, isEmpty,
        reason: 'batch_screen.dart has hard-coded tooltips: '
            '${tooltips.map((m) => m.group(0)).join(', ')}');
  });
}
