import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:productchat_studio/core/constants.dart';
import 'package:productchat_studio/features/billing/refund_policy_screen.dart';
import 'package:productchat_studio/l10n/app_localizations.dart';
import 'package:productchat_studio/l10n/app_localizations_ar.dart';
import 'package:productchat_studio/l10n/app_localizations_en.dart';

/// Guards for the refund policy screen.
///
/// Two properties matter here beyond "it is translated":
///
/// 1. The precedence notice must be present in every locale. The translation
///    has not been reviewed by a lawyer, so a reader has to be told which
///    version binds them. A locale that drops it would be the one place in the
///    app where a convenience translation reads as authoritative.
/// 2. No section body may be empty. The screen falls back to `''` when a key
///    is missing, which would render a heading over blank space - silently, and
///    only in the language of whoever hit it.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const locales = [
    'en', 'ar', 'de', 'es', 'fa', 'fr', 'hi', 'id',
    'it', 'ja', 'ko', 'pt', 'ru', 'tr', 'ur', 'zh',
  ];

  Map<String, dynamic> arb(String locale) =>
      jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync())
          as Map<String, dynamic>;

  const sectionKeys = [
    'refundS1Body',
    'refundS2Body',
    'refundS3Body',
    'refundS4Body',
    'refundS5Body',
    'refundS6Body',
    'refundS7Body',
  ];

  group('refund policy content', () {
    test('every locale has every section and the precedence notice', () {
      const keys = [
        'refundTitle',
        'refundUpdated',
        'refundPrecedence',
        'refundS1Title',
        'refundS1Body',
        'refundS2Title',
        'refundS2Body',
        'refundS3Title',
        'refundS3Body',
        'refundS4Title',
        'refundS4Body',
        'refundS5Title',
        'refundS5Body',
        'refundS6Title',
        'refundS6Body',
        'refundS7Title',
        'refundS7Body',
      ];

      for (final locale in locales) {
        final json = arb(locale);
        for (final key in keys) {
          expect(json.containsKey(key), isTrue,
              reason: 'app_$locale.arb is missing "$key"');
          expect(json[key].toString().trim(), isNotEmpty,
              reason: 'app_$locale.arb has an empty "$key"');
        }
      }
    });

    test('no section body is left in English outside en', () {
      final en = arb('en');
      for (final locale in locales.where((l) => l != 'en')) {
        final json = arb(locale);
        for (final key in sectionKeys) {
          expect(json[key], isNot(equals(en[key])),
              reason: 'app_$locale.arb copied the English "$key"');
        }
      }
    });

    test('the precedence notice is translated too', () {
      // A notice nobody can read is not a notice.
      final en = arb('en');
      for (final locale in locales.where((l) => l != 'en')) {
        expect(arb(locale)['refundPrecedence'],
            isNot(equals(en['refundPrecedence'])),
            reason: 'app_$locale.arb did not translate refundPrecedence');
      }
    });

    test('the support address survives translation', () {
      // The address is the only actionable detail in the policy; a translator
      // localising it would make it useless. Both strings used to advertise
      // `support@` / `refunds@productchat.app`, a domain with no DNS records at
      // all, so every refund question bounced.
      for (final locale in locales) {
        expect(arb(locale)['refundS7Body'].toString(),
            contains(AppConstants.supportEmail),
            reason: 'app_$locale.arb mangled the refunds address');
        expect(arb(locale)['refundS5Body'].toString(),
            contains(AppConstants.supportEmail),
            reason: 'app_$locale.arb mangled the support address');
      }
    });
  });

  group('screen', () {
    testWidgets('renders in Arabic with the precedence notice', (tester) async {
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const RefundPolicyScreen(),
      ));
      await tester.pumpAndSettle();

      final t = AppLocalizationsAr();
      expect(find.text(t.refundTitle), findsWidgets);
      expect(find.text(t.refundPrecedence), findsOneWidget);
      expect(find.text(t.refundS1Body), findsOneWidget);
      expect(find.text(t.refundS7Body), findsOneWidget);
      expect(find.text('Refund Policy'), findsNothing);
    });

    test('Arabic and English differ for the title', () {
      expect(AppLocalizationsAr().refundTitle,
          isNot(equals(AppLocalizationsEn().refundTitle)));
    });
  });
}
