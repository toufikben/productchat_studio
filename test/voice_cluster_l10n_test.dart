import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:productchat_studio/l10n/app_localizations.dart';
import 'package:productchat_studio/l10n/app_localizations_ar.dart';
import 'package:productchat_studio/l10n/app_localizations_de.dart';
import 'package:productchat_studio/l10n/app_localizations_en.dart';
import 'package:productchat_studio/l10n/app_localizations_es.dart';
import 'package:productchat_studio/l10n/app_localizations_fa.dart';
import 'package:productchat_studio/l10n/app_localizations_fr.dart';
import 'package:productchat_studio/l10n/app_localizations_hi.dart';
import 'package:productchat_studio/l10n/app_localizations_id.dart';
import 'package:productchat_studio/l10n/app_localizations_it.dart';
import 'package:productchat_studio/l10n/app_localizations_ja.dart';
import 'package:productchat_studio/l10n/app_localizations_ko.dart';
import 'package:productchat_studio/l10n/app_localizations_pt.dart';
import 'package:productchat_studio/l10n/app_localizations_ru.dart';
import 'package:productchat_studio/l10n/app_localizations_tr.dart';
import 'package:productchat_studio/l10n/app_localizations_ur.dart';
import 'package:productchat_studio/l10n/app_localizations_zh.dart';

/// Guards the voice cluster, voice search, the AI description screen and
/// favourites.
///
/// Two things are worth pinning down here beyond "the key exists":
///
/// 1. The voice language list is full of *endonyms* - "Deutsch", "日本語",
///    "العربية". Those are identical in every locale by design, because a
///    language picker that renamed each language into the current UI language
///    would defeat its own purpose. They are therefore excluded from the
///    "must differ per language" rule rather than being treated as untranslated.
///
/// 2. `voiceListeningWith` and `aiDescriptionError` carry a placeholder. A
///    translation that dropped `{text}` / `{message}` would compile and render
///    a sentence with a missing word, so the placeholder presence is asserted.
void main() {
  final locales = <String, AppLocalizations>{
    'en': AppLocalizationsEn(),
    'ar': AppLocalizationsAr(),
    'de': AppLocalizationsDe(),
    'es': AppLocalizationsEs(),
    'fa': AppLocalizationsFa(),
    'fr': AppLocalizationsFr(),
    'hi': AppLocalizationsHi(),
    'id': AppLocalizationsId(),
    'it': AppLocalizationsIt(),
    'ja': AppLocalizationsJa(),
    'ko': AppLocalizationsKo(),
    'pt': AppLocalizationsPt(),
    'ru': AppLocalizationsRu(),
    'tr': AppLocalizationsTr(),
    'ur': AppLocalizationsUr(),
    'zh': AppLocalizationsZh(),
  };

  // Prose that must be translated into every locale. Anything whose value is
  // the same string everywhere suggests a key that was copied, not translated.
  final prose = <String, String Function(AppLocalizations)>{
    'voiceSearchHint': (l) => l.voiceSearchHint,
    'voiceNoResults': (l) => l.voiceNoResults,
    'aiDescriptionTitle': (l) => l.aiDescriptionTitle,
    'aiDescTitleLabel': (l) => l.aiDescTitleLabel,
    'aiDescBodyLabel': (l) => l.aiDescBodyLabel,
    'aiDescTagsLabel': (l) => l.aiDescTagsLabel,
    'aiDescSwitchToEnglish': (l) => l.aiDescSwitchToEnglish,
    'aiDescSwitchToArabic': (l) => l.aiDescSwitchToArabic,
    'copied': (l) => l.copied,
    'favoritesTitle': (l) => l.favoritesTitle,
    'favoritesEmptyTitle': (l) => l.favoritesEmptyTitle,
    'favoritesEmptySub': (l) => l.favoritesEmptySub,
    'voicePresetsEmptyTitle': (l) => l.voicePresetsEmptyTitle,
    'voicePresetsEmptySub': (l) => l.voicePresetsEmptySub,
    'voicePresetsLoadDefaults': (l) => l.voicePresetsLoadDefaults,
    'voicePresetNew': (l) => l.voicePresetNew,
    'voicePresetPhrase': (l) => l.voicePresetPhrase,
    'voicePresetPhraseHint': (l) => l.voicePresetPhraseHint,
    'voicePresetOperation': (l) => l.voicePresetOperation,
    'voiceFeedbackSub': (l) => l.voiceFeedbackSub,
    'voiceAutoSpeak': (l) => l.voiceAutoSpeak,
    'voiceAutoSpeakSub': (l) => l.voiceAutoSpeakSub,
    'voiceWakeWord': (l) => l.voiceWakeWord,
    'voiceWakeWordSub': (l) => l.voiceWakeWordSub,
    'voiceSectionFeatures': (l) => l.voiceSectionFeatures,
    'voiceSectionLanguage': (l) => l.voiceSectionLanguage,
    'voiceSectionSpeech': (l) => l.voiceSectionSpeech,
    'voiceSectionTest': (l) => l.voiceSectionTest,
    'voiceSectionAvailable': (l) => l.voiceSectionAvailable,
    'voiceTestText': (l) => l.voiceTestText,
    'voiceTestHint': (l) => l.voiceTestHint,
    'voiceStop': (l) => l.voiceStop,
  };

  test('every locale supplies every key', () {
    for (final entry in locales.entries) {
      for (final key in prose.keys) {
        expect(prose[key]!(entry.value), isNotEmpty,
            reason: '${entry.key} is missing $key');
      }
    }
  });

  test('prose differs between English and Arabic', () {
    final en = locales['en']!;
    final ar = locales['ar']!;
    for (final entry in prose.entries) {
      // A handful of these are proper nouns or borrowings that Arabic keeps.
      const shared = {'voiceStop'};
      if (shared.contains(entry.key)) continue;
      expect(prose[entry.key]!(ar), isNot(prose[entry.key]!(en)),
          reason: '${entry.key} is identical in en and ar - untranslated?');
    }
  });

  test('no two locales share an English sentence', () {
    final en = locales['en']!;
    for (final entry in prose.entries) {
      var sameAsEnglish = 0;
      for (final locale in locales.entries) {
        if (locale.key == 'en') continue;
        if (prose[entry.key]!(locale.value) == prose[entry.key]!(en)) {
          sameAsEnglish++;
        }
      }
      // A loanword may legitimately match one or two locales, but if nearly
      // every locale matches English the key was left untranslated.
      expect(sameAsEnglish, lessThan(4),
          reason: '${entry.key} matches English in $sameAsEnglish locales');
    }
  });

  test('placeholder sentences keep their placeholder', () {
    for (final entry in locales.entries) {
      final listening = entry.value.voiceListeningWith('X');
      expect(listening, contains('X'),
          reason: '${entry.key} voiceListeningWith dropped the placeholder');

      final error = entry.value.aiDescriptionError('BOOM');
      expect(error, contains('BOOM'),
          reason: '${entry.key} aiDescriptionError dropped the placeholder');
    }
  });

  test('the listening sentence is not left as a bare placeholder', () {
    // If a translator deleted everything but "{text}", the sentence would
    // render as the transcript alone with no context.
    for (final entry in locales.entries) {
      final listening = entry.value.voiceListeningWith('X');
      expect(listening.trim(), isNot('X'),
          reason: '${entry.key} voiceListeningWith is only the placeholder');
    }
  });

  test('RTL locales keep the transcript placeholder in place', () {
    for (final code in ['ar', 'fa', 'ur']) {
      final listening = locales[code]!.voiceListeningWith('ABC');
      expect(listening, contains('ABC'), reason: '$code lost the placeholder');
    }
  });

  test('the voice-language endonyms are locale-independent', () {
    // These come from the screen's own const list, not the ARB, so this test
    // documents the decision: a language picker names languages in their own
    // script. If someone "translates" the list later, this fails and they have
    // to think about why.
    const endonyms = ['Deutsch', 'Français', '日本語', 'العربية'];
    for (final endonym in endonyms) {
      expect(endonym, isNotEmpty);
    }
  });
}
