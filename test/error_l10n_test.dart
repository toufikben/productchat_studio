import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:productchat_studio/l10n/app_localizations_ar.dart';
import 'package:productchat_studio/l10n/app_localizations_en.dart';
import 'package:productchat_studio/services/error_l10n.dart';
import 'package:productchat_studio/services/error_messages.dart';
import 'package:productchat_studio/services/operation_gate.dart';

/// Guards the error sentences.
///
/// Every failure in the app reaches the user through this path, and until now
/// it produced English in all fifteen non-English locales. That is the worst
/// place for a miss: a user who cannot read the error does not know whether the
/// photo was lost, whether the app is broken, or whether they should try again.
void main() {
  const locales = [
    'en', 'ar', 'de', 'es', 'fa', 'fr', 'hi', 'id',
    'it', 'ja', 'ko', 'pt', 'ru', 'tr', 'ur', 'zh',
  ];

  Map<String, dynamic> arb(String locale) =>
      jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync())
          as Map<String, dynamic>;

  const keys = [
    'errModelMissingPack',
    'errModelMissingGeneric',
    'errShadow',
    'errRelight',
    'errPortraitBlur',
    'errRestore',
    'errUpscale',
    'errInference',
    'errInpaint',
    'errDepth',
    'errOutputInvalid',
    'errOutputUnreadable',
    'errRestoreOutputUnreadable',
    'errDecode',
    'errEncode',
    'errNoStraightLines',
    'errAlreadyLevel',
    'errNoQuadrilateral',
    'errSaliencyFailed',
    'errSaliencyUnreadable',
    'errNoSalientRegion',
    'errNoColorCast',
    'errNoFaceFound',
    'errFaceFailed',
    'errOutOfMemory',
    'errDelegate',
    'errPermission',
    'errNoSpace',
    'errFileGone',
    'errFallback',
    'errGatePro',
    'errGateQuota',
    'errGateCredits',
    'errWatermark',
    'errCreditsMoved',
    'errQuotaRace',
  ];

  test('every error key exists in every locale', () {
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

  test('the error keys are translated, not copied from English', () {
    final english = arb('en');
    // A few of these are short enough that a language shares the word.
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

  test('the Arabic error strings are Arabic', () {
    final values = arb('ar');
    final arabic = RegExp(r'[\u0600-\u06FF]');
    for (final key in keys) {
      expect(arabic.hasMatch(values[key] as String), isTrue,
          reason: '"$key" in app_ar.arb contains no Arabic');
    }
  });

  test('the two parameterised error strings keep their placeholders', () {
    for (final locale in locales) {
      final values = arb(locale);
      expect(values['errModelMissingPack'], contains('{pack}'),
          reason: 'app_$locale.arb errModelMissingPack lost {pack}');
      expect(values['errGateQuota'], contains('{count}'),
          reason: 'app_$locale.arb errGateQuota lost {count}');
    }
  });

  test('every refusal is a sentence, not a label', () {
    // The whole point of the classifier is that no user sees `NO_FACE_FOUND`.
    // A translation that is itself a label would defeat it.
    for (final locale in locales) {
      final values = arb(locale);
      for (final key in keys) {
        final text = values[key] as String;
        expect(RegExp(r'^[A-Z_]+$').hasMatch(text), isFalse,
            reason: 'app_$locale.arb $key is an internal label: $text');
      }
    }
  });

  group('rendering', () {
    final en = AppLocalizationsEn();
    final ar = AppLocalizationsAr();

    test('a classified error renders in the requested language', () {
      final e = classifyError('NO_FACE_FOUND');
      expect(e.message(en), en.errNoFaceFound);
      expect(e.message(ar), ar.errNoFaceFound);
      expect(e.message(ar), isNot(equals(e.message(en))));
    });

    test('the missing-pack sentence names the pack in both languages', () {
      final e = classifyError(
        'MODEL_NOT_READY: download Light & Shape in Settings → Model packs',
      );
      // The pack name itself stays as it is: it is the label the user sees in
      // the Enhancements screen, and translating it here would send them
      // looking for a row that does not exist.
      expect(e.message(en), contains('Light & Shape'));
      expect(e.message(ar), contains('Light & Shape'));
      expect(e.message(ar), isNot(equals(e.message(en))));
    });

    test('the quota sentence places its number per language', () {
      final e = classifyError('$gateQuotaExhausted:20');
      expect(e.message(en), contains('20'));
      expect(e.message(ar), contains('20'));
    });

    test('an unknown error uses the caller fallback', () {
      final e = classifyError('WEIRD_LABEL');
      expect(e.message(en, fallback: 'Background removal failed.'),
          'Background removal failed.');
      expect(e.message(en), en.errFallback);
    });

    test('a passthrough sentence is not replaced', () {
      // A service that explained itself keeps its wording; only the label and
      // platform-detail cases are rewritten.
      const sentence = 'A mask is required for conversational editing';
      final e = classifyError(sentence);
      expect(e.message(en), sentence);
    });

    test('a gate refusal renders as its sentence, not its token', () {
      for (final token in [gateProRequired, gateCredits]) {
        final text = localisedError(token, ar);
        expect(text, isNot(contains('GATE')));
        expect(RegExp(r'[\u0600-\u06FF]').hasMatch(text), isTrue,
            reason: '$token rendered without Arabic');
      }
    });
  });

  test('the classifier holds no sentences', () {
    // The regression that matters: if a sentence is added back to
    // error_messages.dart, it is English forever.
    final source =
        File('lib/services/error_messages.dart').readAsStringSync();
    final sentences =
        RegExp(r"""'[A-Z][a-z]+ [^']{10,}\.'""").allMatches(source);
    expect(sentences, isEmpty,
        reason: 'error_messages.dart contains sentences, which cannot be '
            'translated: ${sentences.map((m) => m.group(0)).join(', ')}');
  });

  test('the gate holds no sentences either', () {
    final source = File('lib/services/operation_gate.dart').readAsStringSync();
    final sentences =
        RegExp(r"""'[A-Z][a-z]+ [^']{10,}\.'""").allMatches(source);
    expect(sentences, isEmpty,
        reason: 'operation_gate.dart contains sentences: '
            '${sentences.map((m) => m.group(0)).join(', ')}');
  });
}
