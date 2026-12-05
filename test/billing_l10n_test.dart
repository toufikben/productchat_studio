import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:productchat_studio/features/billing/promo_l10n.dart';
import 'package:productchat_studio/l10n/app_localizations.dart';
import 'package:productchat_studio/l10n/app_localizations_ar.dart';
import 'package:productchat_studio/l10n/app_localizations_en.dart';

/// Guards for the billing surfaces localised in this batch.
///
/// The subscription screen matters more than its size suggests: it is where a
/// paying user checks what they bought. It also built two sentences by
/// concatenation - `'Renews in ${n} days'` and `'${n} days remaining'` - which
/// cannot be translated correctly, because the number's position inside the
/// sentence and the plural form both vary by language. Those are placeholders
/// now, and the tests below pin that.
///
/// The promo service returned finished English sentences as its `message`, so
/// even a translated screen would have shown English in the snackbar. It
/// returns tokens now and `PromoResultL10n` words them.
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
    test('every locale has the billing keys', () {
      const keys = [
        'subTitle',
        'subLifetimePro',
        'subProActive',
        'subFreeTrial',
        'subFreeTier',
        'subForeverYours',
        'subRenewsIn',
        'subDaysRemaining',
        'subFreeImagesLeft',
        'subFreeQuota',
        'subUsed',
        'subRemaining',
        'subNextReset',
        'subCreditsBalance',
        'subCreditsCount',
        'subBuyMore',
        'subUpgradeToPro',
        'subPaymentHistory',
        'subNoPayments',
        'subManage',
        'subRestorePurchases',
        'subPurchasesRestored',
        'subRefundPolicy',
        'subCancelSubscription',
        'subCancelTitle',
        'subCancelBody',
        'promoTitle',
        'promoHeading',
        'promoSubheading',
        'promoRedeem',
        'promoDebugExamples',
        'promoCreditsAdded',
        'promoProActivated',
        'promoDiscountApplied',
        'promoApplied',
        'promoEnterCode',
        'promoAlreadyUsed',
        'promoInvalid',
        'promoExpired',
      ];

      for (final locale in locales) {
        final json = arb(locale);
        for (final key in keys) {
          expect(json.containsKey(key), isTrue,
              reason: 'app_$locale.arb is missing "$key"');
        }
      }
    });

    test('placeholder-bearing keys keep their placeholders', () {
      const expected = <String, List<String>>{
        'subRenewsIn': ['{count}'],
        'subDaysRemaining': ['{count}'],
        'subFreeImagesLeft': ['{remaining}', '{total}'],
        'subCreditsCount': ['{count}'],
        'promoCreditsAdded': ['{count}'],
        'promoProActivated': ['{count}'],
        'promoDiscountApplied': ['{count}'],
      };

      for (final locale in locales) {
        final json = arb(locale);
        for (final entry in expected.entries) {
          final value = json[entry.key].toString();
          for (final placeholder in entry.value) {
            expect(value.contains(placeholder), isTrue,
                reason:
                    'app_$locale.arb "${entry.key}" dropped $placeholder');
          }
        }
      }
    });

    test('no billing label is left in English outside en', () {
      final en = arb('en');

      for (final locale in locales.where((l) => l != 'en')) {
        final json = arb(locale);
        for (final key in en.keys.where(
            (k) => k.startsWith('sub') || k.startsWith('promo'))) {
          // Placeholder strings are checked above; a copied one here would
          // also be caught, since the placeholders survive a copy.
          expect(json[key], isNot(equals(en[key])),
              reason: 'app_$locale.arb copied the English "$key"');
        }
      }
    });
  });

  group('promo tokens', () {
    test('failure tokens resolve to sentences', () {
      final t = AppLocalizationsEn();
      expect(t.promoMessage('PROMO_EMPTY'), t.promoEnterCode);
      expect(t.promoMessage('PROMO_USED'), t.promoAlreadyUsed);
      expect(t.promoMessage('PROMO_INVALID'), t.promoInvalid);
      expect(t.promoMessage('PROMO_EXPIRED'), t.promoExpired);
    });

    test('success tokens carry the reward size into the sentence', () {
      final t = AppLocalizationsEn();
      expect(t.promoMessage('PROMO_OK:credits:10'), contains('10'));
      expect(t.promoMessage('PROMO_OK:free_pro:7'), contains('7'));
      expect(t.promoMessage('PROMO_OK:discount:20'), contains('20'));
    });

    test('an unknown token returns null so the caller can fall back', () {
      final t = AppLocalizationsEn();
      expect(t.promoMessage('SOMETHING_ELSE'), isNull);
      expect(t.promoMessage('PROMO_OK:credits'), isNull);
      expect(t.promoMessage('PROMO_OK:credits:notanumber'), isNull);
    });

    test('Arabic wording differs from English for every token', () {
      final en = AppLocalizationsEn();
      final ar = AppLocalizationsAr();
      for (final token in [
        'PROMO_EMPTY',
        'PROMO_USED',
        'PROMO_INVALID',
        'PROMO_EXPIRED',
        'PROMO_OK:credits:10',
        'PROMO_OK:free_pro:7',
        'PROMO_OK:discount:20',
      ]) {
        expect(ar.promoMessage(token), isNot(equals(en.promoMessage(token))),
            reason: '"$token" was not translated');
      }
    });

    test('the service itself holds no sentences', () {
      // The whole point of the token indirection: if a sentence reappears in
      // the service, it can never be translated.
      final source =
          File('lib/services/promo_code_service.dart').readAsStringSync();
      final results =
          RegExp(r"message:\s*'([^']*)'").allMatches(source).toList();
      expect(results, isNotEmpty);
      for (final match in results) {
        final value = match.group(1)!;
        expect(value.startsWith('PROMO_'), isTrue,
            reason: 'service returned a non-token message: "$value"');
      }
    });
  });

  group('subscription screen renders translated', () {
    testWidgets('English fallbacks are not shown in Arabic', (tester) async {
      // The screen depends on Riverpod providers backed by Hive, so this test
      // asserts the ARB side rather than pumping the widget: the widget-level
      // smoke test already covers that it builds.
      final ar = AppLocalizationsAr();
      expect(ar.subTitle, isNot(equals('Subscription')));
      expect(ar.subManage, isNot(equals('Manage')));
      expect(ar.subUpgradeToPro, isNot(equals('Upgrade to Pro')));
      expect(ar.subCancelTitle, isNot(equals('Cancel Subscription?')));
    });
  });
}
