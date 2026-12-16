import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the localisation of the two screens a user meets first.

final _arabic = RegExp(r'[\u0600-\u06FF]');
final _devanagari = RegExp(r'[\u0900-\u097F]');
final _kana = RegExp(r'[\u3040-\u30FF]');
final _hangul = RegExp(r'[\uAC00-\uD7AF]');
final _cyrillic = RegExp(r'[\u0400-\u04FF]');
final _han = RegExp(r'[\u4E00-\u9FFF]');

/// Home and Chat are the entry points: the dashboard is the first thing drawn
/// after the splash, and Chat is where the primary actions live. An English
/// label here is not a small miss in a corner of the app - it is the whole
/// first impression for every non-English user, and it was the last place the
/// hard-coded scanner still found readable sentences.
///
/// These tests are cheap and deliberately structural rather than pixel-based:
/// they read the ARBs and the sources, so they keep working when the layout
/// changes and fail only when the translation contract does.
void main() {
  final l10nDir = Directory('lib/l10n');

  Map<String, dynamic> arb(String locale) =>
      jsonDecode(File('${l10nDir.path}/app_$locale.arb').readAsStringSync())
          as Map<String, dynamic>;

  const locales = [
    'en', 'ar', 'de', 'es', 'fa', 'fr', 'hi', 'id',
    'it', 'ja', 'ko', 'pt', 'ru', 'tr', 'ur', 'zh',
  ];

  /// The keys these two screens read. Kept as an explicit list rather than
  /// "everything the screen mentions" so that adding a key to the screen
  /// without translating it fails here.
  const screenKeys = [
    'chatSelectImage',
    'chatChangeImage',
    'chatSelectToBegin',
    'chatSmartSuggestions',
    'chatProEnabled',
    'chatProEnabledSub',
    'chatFreeSub',
    'chatRemoveBg',
    'chatRemoveBgHint',
    'chatSmartProductPhoto',
    'chatSmartPhotoHint',
    'chatOpenEditor',
    'chatBgFailed',
    'chatSmartFailed',
    'chatPickFailed',
    'homeNoProjects',
    'homeCreateFirst',
    'homeWelcomeBack',
    'navHome',
    'navChat',
    'navEditor',
    'navBatch',
    'navSettings',
  ];

  test('every chat and home key exists in every locale', () {
    for (final locale in locales) {
      final values = arb(locale);
      for (final key in screenKeys) {
        expect(values.containsKey(key), isTrue,
            reason: 'app_$locale.arb is missing "$key"');
        expect((values[key] as String).trim(), isNotEmpty,
            reason: 'app_$locale.arb has an empty "$key"');
      }
    }
  });

  test('the chat and home keys are translated, not copied from English', () {
    final english = arb('en');

    // Two legitimate exceptions, both deliberate:
    //
    // 1. Proper nouns and the app name stay the same everywhere.
    // 2. The navigation labels are loanwords in several languages. German and
    //    Italian really do say "Chat" and "Editor"; Italian uses "Home" for the
    //    home tab; Indonesian borrows "Editor" and "Batch". Forcing a different
    //    word there would produce a translation no native speaker writes, so
    //    these are excluded here and covered by the script check below, which
    //    is the property that actually matters.
    const mayMatchEnglish = {
      'chatSmartProductPhoto',
      'navHome',
      'navChat',
      'navEditor',
      'navBatch',
      'navSettings',
    };

    for (final locale in locales.where((l) => l != 'en')) {
      final values = arb(locale);
      for (final key in screenKeys) {
        if (mayMatchEnglish.contains(key)) continue;
        expect(values[key], isNot(equals(english[key])),
            reason: '"$key" in app_$locale.arb is identical to English');
      }
    }
  });

  test('languages with their own script do not use the English nav labels', () {
    // The point of the exemption above is loanwords, not laziness. These
    // locales all have an everyday native word for each tab, so an English
    // label there means the key was never translated.
    final nativeScript = <String, RegExp>{
      'ar': _arabic,
      'fa': _arabic,
      'ur': _arabic,
      'hi': _devanagari,
      'ja': _kana,
      'ko': _hangul,
      'ru': _cyrillic,
      'zh': _han,
    };
    const navKeys = ['navHome', 'navChat', 'navEditor', 'navBatch'];

    for (final entry in nativeScript.entries) {
      final values = arb(entry.key);
      for (final key in navKeys) {
        expect(entry.value.hasMatch(values[key] as String), isTrue,
            reason: '"$key" in app_${entry.key}.arb is not in that '
                'language\'s script: ${values[key]}');
      }
    }
  });

  test('the Arabic chat strings are actually Arabic', () {
    final values = arb('ar');
    // U+0600..U+06FF is the Arabic block. A Latin-only string means the
    // translation was skipped even though the key exists.
    final arabic = RegExp(r'[\u0600-\u06FF]');
    for (final key in screenKeys) {
      expect(arabic.hasMatch(values[key] as String), isTrue,
          reason: '"$key" in app_ar.arb contains no Arabic characters');
    }
  });

  test('the free-tier subtitle takes the quota as a placeholder', () {
    // The count must come from AppConstants.freeMonthlyQuota at call time, not
    // be baked into the translation: a literal would keep advertising the old
    // allowance after the constant changes.
    final values = arb('en');
    expect(values['chatFreeSub'], contains('{count}'));
    expect(values.containsKey('@chatFreeSub'), isTrue,
        reason: 'the placeholder needs metadata or gen-l10n rejects the key');
  });

  test('the chat and home screens read their labels from AppLocalizations', () {
    for (final path in [
      'lib/features/chat/chat_screen.dart',
      'lib/features/home/home_screen.dart',
    ]) {
      final source = File(path).readAsStringSync();
      expect(source, contains('AppLocalizations'),
          reason: '$path does not localise its labels');
    }
  });

  test('the chat screen does not hard-code its button labels', () {
    final source =
        File('lib/features/chat/chat_screen.dart').readAsStringSync();

    // A `Text('...')` with a literal sentence is exactly the regression these
    // tests exist to catch: it compiles, renders, and is wrong for fifteen of
    // sixteen locales.
    final literalText =
        RegExp(r"""Text\(\s*'[A-Za-z][^']{3,}'""").allMatches(source);
    expect(literalText, isEmpty,
        reason: 'chat_screen.dart has hard-coded Text() labels: '
            '${literalText.map((m) => m.group(0)).join(', ')}');

    // Semantics labels are read aloud; an English one is worse than a missing
    // one because the user cannot see the mismatch.
    final literalSemantics =
        RegExp(r"""label:\s*'[A-Za-z][^']{3,}'""").allMatches(source);
    expect(literalSemantics, isEmpty,
        reason: 'chat_screen.dart has hard-coded Semantics labels: '
            '${literalSemantics.map((m) => m.group(0)).join(', ')}');
  });

  test('the home screen does not hard-code its navigation labels', () {
    final source =
        File('lib/features/home/home_screen.dart').readAsStringSync();
    for (final label in ['Home', 'Chat', 'Editor', 'Batch', 'Settings']) {
      expect(source, isNot(contains("label: '$label'")),
          reason: 'home_screen.dart hard-codes the "$label" nav label');
    }
  });
}
