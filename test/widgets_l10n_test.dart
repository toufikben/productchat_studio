import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:productchat_studio/features/chat/chat_history_screen.dart';
import 'package:productchat_studio/l10n/app_localizations.dart';
import 'package:productchat_studio/l10n/app_localizations_ar.dart';
import 'package:productchat_studio/l10n/app_localizations_en.dart';
import 'package:productchat_studio/widgets/beta_l10n.dart';

/// Guards for the widget strings localised in this batch.
///
/// These widgets sit on paths almost every user walks: chat history, the smart
/// analysis card, the beta badge sheet, the rating prompt, and the error
/// boundary. Two of them had specific defects worth pinning:
///
/// - Chat history labelled a retired `colorize` operation, so an old entry said
///   "Colorized" for a feature the app no longer has, and every operation added
///   after that map was written fell through to a raw enum name like
///   `upscaleFaithful` - an identifier, shown to a user.
/// - The error boundary was mounted *outside* the MaterialApp, so even if its
///   copy had been translated there was no Localizations ancestor to read it
///   from. That is why its fallback could never have been localised in place.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const locales = [
    'en', 'ar', 'de', 'es', 'fa', 'fr', 'hi', 'id',
    'it', 'ja', 'ko', 'pt', 'ru', 'tr', 'ur', 'zh',
  ];

  group('ARB parity', () {
    test('every locale has the widget keys', () {
      const keys = [
        'chatHistoryTitle',
        'chatHistoryClearTitle',
        'chatHistoryClearBody',
        'chatHistoryEmptyTitle',
        'chatHistoryEmptySub',
        'historyOpRemoveBg',
        'historyOpEnhance',
        'historyOpShadow',
        'historyOpRelight',
        'historyOpWhiteBalance',
        'historyOpInpaint',
        'historyOpDeblur',
        'historyOpLowLight',
        'historyOpUpscale',
        'historyOpPortraitBlur',
        'historyOpFaceBrighten',
        'historyOpStraighten',
        'historyOpPerspectiveFix',
        'historyOpAiEdit',
        'timeJustNow',
        'timeMinutesAgo',
        'timeHoursAgo',
        'timeDaysAgo',
        'smartAnalysisTitle',
        'ratingTitle',
        'ratingBody',
        'ratingRateNow',
        'later',
        'errorBoundaryTitle',
        'errorBoundaryBody',
        'errorDetails',
        'debugDetails',
        'errorUnknown',
        'errorNoStack',
        'betaBadge',
        'soonBadge',
        'betaFeatureTitle',
        'betaFeatureBody',
        'betaMiGan',
        'betaRealEsrgan',
        'betaBatch',
        'betaBrand',
        'betaRecipes',
        'betaRelight',
      ];

      for (final locale in locales) {
        final file = File('lib/l10n/app_$locale.arb');
        final json =
            jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
        for (final key in keys) {
          expect(json.containsKey(key), isTrue,
              reason: 'app_$locale.arb is missing "$key"');
        }
      }
    });

    test('no history-op label is left in English outside en', () {
      // These are past-tense confirmations, so a copied English value is a
      // missed translation rather than a legitimate loanword.
      final en = jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync())
          as Map<String, dynamic>;

      for (final locale in locales.where((l) => l != 'en')) {
        final json = jsonDecode(
                File('lib/l10n/app_$locale.arb').readAsStringSync())
            as Map<String, dynamic>;
        for (final key in en.keys.where((k) => k.startsWith('historyOp'))) {
          expect(json[key], isNot(equals(en[key])),
              reason: 'app_$locale.arb copied the English "$key"');
        }
      }
    });

    test('every time-ago string keeps its count placeholder', () {
      for (final locale in locales) {
        final json = jsonDecode(
                File('lib/l10n/app_$locale.arb').readAsStringSync())
            as Map<String, dynamic>;
        for (final key in ['timeMinutesAgo', 'timeHoursAgo', 'timeDaysAgo']) {
          expect(json[key].toString().contains('{count}'), isTrue,
              reason: 'app_$locale.arb "$key" dropped {count}');
        }
      }
    });
  });

  group('beta notes', () {
    test('a known flag resolves to its own note, not the generic one', () {
      final t = AppLocalizationsEn();
      expect(t.betaNoteFor('miGan'), t.betaMiGan);
      expect(t.betaNoteFor('realEsrgan'), t.betaRealEsrgan);
      expect(t.betaNoteFor('batchProcessing'), t.betaBatch);
      expect(t.betaNoteFor('relightAdvanced'), t.betaRelight);
    });

    test('an unknown flag falls back to the generic note', () {
      final t = AppLocalizationsEn();
      expect(t.betaNoteFor('someFlagAddedLater'), t.betaFeatureBody);
    });

    test('an unknown flag keeps a caller-supplied note', () {
      final t = AppLocalizationsEn();
      expect(
        t.betaNoteFor('someFlagAddedLater', fallback: 'custom note'),
        'custom note',
      );
    });

    test('Arabic notes differ from English', () {
      final en = AppLocalizationsEn();
      final ar = AppLocalizationsAr();
      for (final key in [
        'miGan',
        'realEsrgan',
        'batchProcessing',
        'brandIdentity',
        'recipesAutomation',
        'relightAdvanced',
      ]) {
        expect(ar.betaNoteFor(key), isNot(equals(en.betaNoteFor(key))),
            reason: '"$key" note was not translated');
      }
    });
  });

  group('chat history', () {
    testWidgets('renders translated title and empty state', (tester) async {
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ChatHistoryScreen(),
      ));
      await tester.pumpAndSettle();

      final t = AppLocalizationsAr();
      expect(find.text(t.chatHistoryTitle), findsOneWidget);
      expect(find.text(t.chatHistoryEmptyTitle), findsOneWidget);
      expect(find.text(t.chatHistoryEmptySub), findsOneWidget);
      // The English originals must be gone.
      expect(find.text('Chat History'), findsNothing);
      expect(find.text('No history yet'), findsNothing);
    });
  });
}
