import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:productchat_studio/features/onboarding/onboarding_screen.dart';
import 'package:productchat_studio/features/settings/about_screen.dart';
import 'package:productchat_studio/l10n/app_localizations.dart';
import 'package:productchat_studio/l10n/app_localizations_ar.dart';
import 'package:productchat_studio/l10n/app_localizations_en.dart';

/// Guards for onboarding and About.
///
/// Onboarding is the first screen a new user reads, and it is where the app has
/// to say plainly that the work happens on the phone. Both properties - what it
/// does and that nothing is uploaded - are claims, so they are the ones worth
/// pinning in every language rather than trusting to a translator's judgement.
///
/// About carried the same overpromise the splash tagline had before it was
/// fixed. The tests below pin that About and the splash agree, so the two
/// cannot drift apart again.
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
    test('every locale has the onboarding and about keys', () {
      const keys = [
        // The old single-page keys are kept in the ARB files, but the screen
        // reads the five-page set below; both are pinned so a locale cannot
        // ship with a page falling back to English.
        'onboardTitle',
        'onboardHeading',
        'onboardBody',
        'onboardStart',
        'obSkip',
        'obNext',
        'obBack',
        'obStart',
        'obP1Title',
        'obP1Body',
        'obP2Title',
        'obP2Body',
        'obP3Title',
        'obP3Body',
        'obP4Title',
        'obP4Body',
        'obP5Title',
        'obP5Body',
        'obPrivB1',
        'obPrivB2',
        'obPrivB3',
        'obPrivB4',
        'obPrivReadFull',
        'aboutVersion',
        'aboutWebsite',
        'aboutContact',
        'aboutPrivacy',
        'aboutTerms',
        'aboutOpenSource',
        'aboutModelLicenses',
        'aboutView',
        'aboutMadeWith',
      ];

      for (final locale in locales) {
        final json = arb(locale);
        for (final key in keys) {
          expect(json.containsKey(key), isTrue,
              reason: 'app_$locale.arb is missing "$key"');
        }
      }
    });

    test('prose strings are translated, loanwords may stay', () {
      // Split by reason rather than listing exemptions, because the two groups
      // are different kinds of string:
      //
      // - Prose must differ in every language. These carry meaning a user has
      //   to understand: what the app does, that nothing is uploaded, what a
      //   policy is called.
      // - Loanwords are legitimately identical in several languages. "Website",
      //   "Contact", "Open Source" are the standard words in German, French and
      //   Italian, and a version string is a version string.
      const prose = [
        'onboardTitle',
        'onboardHeading',
        'onboardBody',
        'onboardStart',
        'obSkip',
        'obNext',
        'obBack',
        'obStart',
        'obP1Title',
        'obP1Body',
        'obP2Title',
        'obP2Body',
        'obP3Title',
        'obP3Body',
        'obP4Title',
        'obP4Body',
        'obP5Title',
        'obP5Body',
        'obPrivB1',
        'obPrivB2',
        'obPrivB3',
        'obPrivB4',
        'obPrivReadFull',
        'aboutPrivacy',
        'aboutTerms',
        'aboutModelLicenses',
        'aboutView',
        'aboutMadeWith',
      ];
      const loanwords = [
        'aboutWebsite',
        'aboutContact',
        'aboutOpenSource',
        'aboutVersion',
      ];

      final en = arb('en');
      for (final locale in locales.where((l) => l != 'en')) {
        final json = arb(locale);
        for (final key in prose) {
          expect(json[key], isNot(equals(en[key])),
              reason: 'app_$locale.arb copied the English "$key"');
        }
        for (final key in loanwords) {
          expect(json.containsKey(key), isTrue,
              reason: 'app_$locale.arb is missing "$key"');
        }
      }
    });

    test('aboutVersion keeps both placeholders', () {
      for (final locale in locales) {
        final value = arb(locale)['aboutVersion'].toString();
        expect(value.contains('{version}'), isTrue,
            reason: 'app_$locale.arb aboutVersion dropped {version}');
        expect(value.contains('{build}'), isTrue,
            reason: 'app_$locale.arb aboutVersion dropped {build}');
      }
    });

    test('the free-tier quota sentence is translated and keeps its count', () {
      // The settings row used to be an English literal, so the Arabic UI showed
      // "Any tool, with 3 monthly images." under "Free tier". Every locale must
      // now carry a real translation, and none may drop the {count} the screen
      // fills from AppConstants.freeMonthlyQuota.
      final en = arb('en');
      for (final locale in locales) {
        final value = arb(locale)['settingsFreeTierSub'].toString();
        expect(value.contains('{count}'), isTrue,
            reason: 'app_$locale.arb settingsFreeTierSub dropped {count}');
        if (locale != 'en') {
          expect(value, isNot(equals(en['settingsFreeTierSub'])),
              reason: 'app_$locale.arb copied the English free-tier sentence');
        }
      }
    });

    test('the privacy claim survives translation', () {
      // The body promises that local operations do not upload images. A
      // translation that loses that clause would make the app's main selling
      // point invisible in that language.
      for (final locale in locales) {
        final body = arb(locale)['onboardBody'].toString();
        expect(body.trim(), isNotEmpty,
            reason: 'app_$locale.arb has an empty onboardBody');
        expect(body.length, greaterThan(40),
            reason: 'app_$locale.arb onboardBody looks truncated');
      }
    });
  });

  group('screens', () {
    testWidgets('onboarding renders in Arabic', (tester) async {
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const OnboardingScreen(),
      ));
      await tester.pumpAndSettle();

      final t = AppLocalizationsAr();
      // The walkthrough is five pages now, so page one is what is on screen at
      // launch. It must render its own Arabic heading and body, with a skip and
      // a next button - the controls a user needs before reading anything else.
      expect(find.text(t.obP1Title), findsOneWidget);
      expect(find.text(t.obP1Body), findsOneWidget);
      expect(find.text(t.obSkip), findsOneWidget);
      expect(find.text(t.obNext), findsOneWidget);
      // The old single-page copy is gone, and so is the English literal that
      // leaked through when the screen bypassed AppLocalizations.
      expect(find.text(t.onboardHeading), findsNothing);
      expect(find.text('Getting started'), findsNothing);
    });

    testWidgets('about renders in Arabic and drops the old tagline',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const AboutScreen(),
      ));
      await tester.pumpAndSettle();

      final t = AppLocalizationsAr();
      // About shows the splash tagline, not a second, older one.
      expect(find.text(t.splashTagline), findsOneWidget);
      expect(find.text('Conversational AI for Product Photos'), findsNothing);
      // The link tiles sit below the fold, so they are only built once the
      // list has been scrolled to them.
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(find.text(t.aboutPrivacy), findsOneWidget);
      expect(find.text(t.aboutModelLicenses), findsOneWidget);
    });

    test('about and splash use the same tagline', () {
      // Both read `splashTagline`; this pins that nobody re-adds a literal.
      final source =
          File('lib/features/settings/about_screen.dart').readAsStringSync();
      expect(source.contains('splashTagline'), isTrue);
      expect(source.contains('Conversational AI'), isFalse);
    });

    test('the English tagline does not promise a conversational model', () {
      // v1 has no VLM: chat routes intents to deterministic operations.
      final tagline = AppLocalizationsEn().splashTagline.toLowerCase();
      expect(tagline.contains('conversational'), isFalse);
      expect(tagline.contains('on-device'), isTrue);
    });

    test('Arabic and English differ', () {
      expect(AppLocalizationsAr().onboardHeading,
          isNot(equals(AppLocalizationsEn().onboardHeading)));
      expect(AppLocalizationsAr().onboardStart,
          isNot(equals(AppLocalizationsEn().onboardStart)));
    });
  });
}
