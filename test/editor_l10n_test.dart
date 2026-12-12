import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the editor screen's localisation.
///
/// The editor toolbar was nineteen hard-coded English strings in an app whose
/// primary audience is Arabic, so the one screen a seller spends all their time
/// in was the one screen that never followed the language setting. Fixing that
/// is easy to undo by accident - someone adds a twentieth tool, types
/// `_tool('Sharpen', ...)`, and nobody notices until an Arabic user does.
///
/// These tests read the ARB files directly rather than the generated Dart,
/// because the generated file is rebuilt by `flutter gen-l10n` and a missing
/// key would simply not appear there - the failure would be a compile error
/// instead of a test that explains itself.
void main() {
  const localeFiles = [
    'en',
    'ar',
    'de',
    'es',
    'fa',
    'fr',
    'hi',
    'id',
    'it',
    'ja',
    'ko',
    'pt',
    'ru',
    'tr',
    'ur',
    'zh',
  ];

  /// Every key the editor screen reads through AppLocalizations.
  const editorKeys = [
    'actionRemoveBg',
    'actionShadow',
    'actionEnhance',
    'actionText',
    'actionLayers',
    'actionRelight',
    'actionDeblur',
    'actionLowLight',
    'actionPortraitBlur',
    'actionUpscaleFaithful',
    'actionUpscaleCrisp',
    'actionStraighten',
    'actionFixAngle',
    'actionQuality',
    'actionAutoFrame',
    'actionWhiteBalance',
    'actionFaceBrighten',
    'actionReadLabel',
    // The five that were implemented but absent from the toolbar: the editor
    // offered twenty-four tools and silently lacked the newest five.
    'actionPortraitCutout',
    'actionBeautyLight',
    'actionRemoveText',
    'actionSearchableExport',
    'actionTapToSelect',
    'actionReplaceBg',
    'actionPublish',
    'actionExtend',
    'editorTitle',
    'editorReset',
    'editorDone',
    'editorNoImage',
    'editorNoText',
    'editorExportFailed',
    'editorExported',
  ];

  Map<String, dynamic> load(String locale) {
    final file = File('lib/l10n/app_$locale.arb');
    expect(file.existsSync(), isTrue, reason: '${file.path} is missing');
    return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  }

  test('every editor string exists in every locale', () {
    for (final locale in localeFiles) {
      final arb = load(locale);
      for (final key in editorKeys) {
        expect(arb.containsKey(key), isTrue,
            reason: 'app_$locale.arb has no "$key", so that button would show '
                'the English template or fail to compile');
        final value = arb[key];
        expect(value, isA<String>());
        expect((value as String).trim(), isNotEmpty,
            reason: 'app_$locale.arb "$key" is blank');
      }
    }
  });

  test('the Arabic editor strings are actually Arabic', () {
    // A placeholder that was left as the English word would pass the test
    // above, so check the script itself. Arabic block is U+0600..U+06FF.
    final ar = load('ar');
    final arabic = RegExp(r'[\u0600-\u06FF]');

    // editorTitle, editorReset, editorDone and the tool labels are all Arabic
    // words, so every one of them must contain an Arabic codepoint.
    for (final key in [
      'actionStraighten',
      'actionQuality',
      'actionAutoFrame',
      'actionReadLabel',
      'editorTitle',
      'editorReset',
      'editorDone',
      'editorNoImage',
      'editorNoText',
    ]) {
      expect(arabic.hasMatch(ar[key] as String), isTrue,
          reason: 'app_ar.arb "$key" = "${ar[key]}" contains no Arabic '
              'characters, so it is almost certainly an untranslated '
              'placeholder');
    }
  });

  test('no locale has a key the others do not', () {
    // Diverging key sets mean one language silently shows a fallback. The
    // generated Dart would not complain, because gen-l10n only requires the
    // template's keys.
    final counts = <String, int>{};
    final keySets = <String, Set<String>>{};
    for (final locale in localeFiles) {
      final arb = load(locale);
      final keys = arb.keys.where((k) => !k.startsWith('@')).toSet();
      keySets[locale] = keys;
      counts[locale] = keys.length;
    }

    final reference = keySets['en']!;
    for (final locale in localeFiles) {
      final extra = keySets[locale]!.difference(reference);
      final missing = reference.difference(keySets[locale]!);
      expect(extra, isEmpty, reason: 'app_$locale.arb has keys English lacks');
      expect(missing, isEmpty,
          reason: 'app_$locale.arb is missing keys English has: $missing');
    }
    expect(counts.values.toSet().length, 1,
        reason: 'locale key counts differ: $counts');
  });

  test('the editor screen does not hard-code its tool labels', () {
    // The regression this whole file exists for. A literal label passed to
    // _tool() bypasses localisation entirely.
    final source =
        File('lib/features/editor/editor_screen.dart').readAsStringSync();
    final literalTool = RegExp(r"_tool\(\s*'").allMatches(source);
    expect(literalTool, isEmpty,
        reason: 'editor_screen.dart passes a string literal to _tool(), which '
            'means that button ignores the language setting');
  });
}
