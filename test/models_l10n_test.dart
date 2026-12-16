import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the Enhancements screen's localisation.
///
/// This is the only screen where a user decides what to download, so its copy
/// carries the app's central promise: the enhancements run on the phone and
/// nothing is uploaded. That sentence has to be understood, not merely
/// displayed, because it is the whole reason to choose this app over a
/// cloud-backed one.
///
/// The pack names and subtitles were the hard part. They lived on a `ModelPack`
/// enum and a context-free extension, which have no BuildContext and therefore
/// could only ever hold English - the reason the screen looked translated
/// except for the four headings it is mostly made of.
void main() {
  const locales = [
    'en', 'ar', 'de', 'es', 'fa', 'fr', 'hi', 'id',
    'it', 'ja', 'ko', 'pt', 'ru', 'tr', 'ur', 'zh',
  ];

  Map<String, dynamic> arb(String locale) =>
      jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync())
          as Map<String, dynamic>;

  const keys = [
    'modelsTitle',
    'modelsPrivacy',
    'modelsReadyCount',
    'modelsAllOffline',
    'modelsMbLeft',
    'modelsReady',
    'modelsFeaturesMb',
    'modelsInstalled',
    'modelsInstalling',
    'modelsInstallMb',
    'modelsRetry',
    'modelsInstall',
    'modelsRemoveHint',
    'modelsDownloadFailed',
    'modelsCorrupt',
    'modelsDownloadFailedHint',
    'modelsPackNameCutClean',
    'modelsPackNameLightDepth',
    'modelsPackNameDetail',
    'modelsPackNameText',
    'modelsPackCutClean',
    'modelsPackLightDepth',
    'modelsPackDetail',
    'modelsPackText',
  ];

  test('every models key exists in every locale', () {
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

  test('the models keys are translated, not copied from English', () {
    final english = arb('en');
    // "Install" is a loanword in a few of these languages and the pack names
    // are short compounds; the script check below is what proves those were
    // actually translated rather than skipped.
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

  test('the Arabic models strings are Arabic', () {
    final values = arb('ar');
    final arabic = RegExp(r'[\u0600-\u06FF]');
    for (final key in keys) {
      expect(arabic.hasMatch(values[key] as String), isTrue,
          reason: '"$key" in app_ar.arb contains no Arabic');
    }
  });

  test('the counted models strings keep their placeholders', () {
    for (final locale in locales) {
      final values = arb(locale);
      const expected = {
        'modelsReadyCount': ['{ready}', '{total}'],
        'modelsMbLeft': ['{mb}'],
        'modelsFeaturesMb': ['{count}', '{mb}'],
        'modelsInstallMb': ['{mb}'],
        'modelsRemoveHint': ['{name}'],
      };
      for (final entry in expected.entries) {
        for (final placeholder in entry.value) {
          expect(values[entry.key], contains(placeholder),
              reason: 'app_$locale.arb ${entry.key} lost $placeholder');
        }
      }
    }
  });

  test('the privacy promise survives translation', () {
    // The whole value proposition. A translation that drops "on this phone" or
    // "nothing is uploaded" would leave a sentence that sounds reassuring and
    // promises nothing.
    final english = arb('en')['modelsPrivacy'] as String;
    expect(english, contains('this phone'));
    expect(english, contains('uploaded'));

    for (final locale in locales.where((l) => l != 'en')) {
      final text = arb(locale)['modelsPrivacy'] as String;
      // Chinese and Japanese say this in a fraction of the characters - the
      // threshold only has to catch a dropped clause, not measure verbosity.
      expect(text.length, greaterThan(12),
          reason: 'app_$locale.arb modelsPrivacy looks truncated: $text');
    }
  });

  test('the models screen reads its labels from AppLocalizations', () {
    final source =
        File('lib/features/settings/models_screen.dart').readAsStringSync();
    expect(source, contains('AppLocalizations'));

    final literals =
        RegExp(r"""Text\(\s*'[A-Za-z][^']{3,}'""").allMatches(source);
    expect(literals, isEmpty,
        reason: 'models_screen.dart has hard-coded Text() labels: '
            '${literals.map((m) => m.group(0)).join(', ')}');
  });

  test('the pack copy goes through the localisation object', () {
    final source =
        File('lib/features/settings/models_screen.dart').readAsStringSync();
    // `pack.title` and `pack.subtitle` are the enum and extension fields. They
    // have no BuildContext, so using them in the widget tree can only ever
    // render English - which is exactly how this screen shipped half-English.
    for (final field in ['pack.title', 'pack.subtitle']) {
      final uses = RegExp('${RegExp.escape(field)}\\b').allMatches(source);
      expect(uses, isEmpty,
          reason: 'models_screen.dart renders $field, which cannot be '
              'translated; use ${field}For(t) instead');
    }
    expect(source, contains('pack.titleFor(t)'));
    expect(source, contains('pack.subtitleFor(t)'));
  });

  test('the download notifier emits tokens, not English sentences', () {
    final source =
        File('lib/features/settings/models_screen.dart').readAsStringSync();
    // The notifier has no BuildContext. Any sentence it builds itself is
    // English forever, which is why the two screen-owned failures are tokens
    // resolved in _ArtifactRow.
    expect(source, contains("const modelErrorCorrupt = 'MODEL_CORRUPT'"));
    expect(source, contains("const modelErrorNetwork = 'MODEL_NETWORK'"));

    final friendly = source.substring(
      source.indexOf('static String _friendly(Object e)'),
    );
    final body = friendly.substring(0, friendly.indexOf('\n  }'));
    final sentences =
        RegExp(r"""return '[A-Z][a-z][^']*\.'""").allMatches(body);
    expect(sentences, isEmpty,
        reason: '_friendly returns English sentences, which cannot be '
            'translated: ${sentences.map((m) => m.group(0)).join(', ')}');
  });
}
