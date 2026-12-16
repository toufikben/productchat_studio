import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:productchat_studio/l10n/app_localizations.dart';
import 'package:productchat_studio/l10n/app_localizations_ar.dart';
import 'package:productchat_studio/l10n/app_localizations_en.dart';

/// Guards for the router's failure screens.
///
/// These are the screens reached when a deep link or an internal navigation is
/// malformed - an editor route with no image, a compare route with one image.
/// They were the one place a *const* widget carried a finished English
/// sentence, passed from the route table where there is no BuildContext, which
/// is precisely why they could never have been translated in place.
///
/// The check that matters most here is structural: no route may hand a
/// sentence to `_InvalidRouteScreen`, only a token.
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
    test('every locale has the router keys', () {
      const keys = [
        'routePageNotFound',
        'routeGoHome',
        'routeUnableToOpen',
        'routeImageRequired',
        'routeComparisonRequired',
      ];

      for (final locale in locales) {
        final json = arb(locale);
        for (final key in keys) {
          expect(json.containsKey(key), isTrue,
              reason: 'app_$locale.arb is missing "$key"');
        }
      }
    });

    test('router strings are translated', () {
      final en = arb('en');
      for (final locale in locales.where((l) => l != 'en')) {
        final json = arb(locale);
        for (final key in en.keys.where((k) => k.startsWith('route'))) {
          expect(json[key], isNot(equals(en[key])),
              reason: 'app_$locale.arb copied the English "$key"');
        }
      }
    });
  });

  group('route table', () {
    test('no route passes a sentence to _InvalidRouteScreen', () {
      // A sentence here cannot be translated: the route builder has no
      // BuildContext. Only tokens belong in these calls.
      final source = File('lib/core/router.dart').readAsStringSync();
      final calls = RegExp(r"_InvalidRouteScreen\(message:\s*'([^']*)'\)")
          .allMatches(source)
          .toList();

      expect(calls, isNotEmpty,
          reason: 'expected the invalid-route screens to still be routed');
      for (final match in calls) {
        final value = match.group(1)!;
        expect(value.startsWith('ROUTE_'), isTrue,
            reason: 'route passed a sentence instead of a token: "$value"');
      }
    });

    test('the resolver covers every token the table uses', () {
      final source = File('lib/core/router.dart').readAsStringSync();
      final used = RegExp(r"_InvalidRouteScreen\(message:\s*'(ROUTE_[A-Z_]+)'\)")
          .allMatches(source)
          .map((m) => m.group(1)!)
          .toSet();
      final resolved =
          RegExp(r"case '(ROUTE_[A-Z_]+)':").allMatches(source).map(
                (m) => m.group(1)!,
              ).toSet();

      expect(used, isNotEmpty);
      expect(resolved.containsAll(used), isTrue,
          reason: 'tokens used but not resolved: ${used.difference(resolved)}');
    });
  });

  group('wording', () {
    test('the comparison message mentions two images, not just images', () {
      // The original English said "Comparison images are required", which does
      // not tell the user the *number* is the problem.
      final t = AppLocalizationsEn();
      expect(t.routeComparisonRequired.toLowerCase(), contains('two'));
      expect(t.routeComparisonRequired,
          isNot(equals(t.routeImageRequired)));
    });

    test('Arabic differs from English for every route string', () {
      final en = AppLocalizationsEn();
      final ar = AppLocalizationsAr();
      expect(ar.routePageNotFound, isNot(equals(en.routePageNotFound)));
      expect(ar.routeGoHome, isNot(equals(en.routeGoHome)));
      expect(ar.routeUnableToOpen, isNot(equals(en.routeUnableToOpen)));
      expect(ar.routeImageRequired, isNot(equals(en.routeImageRequired)));
      expect(ar.routeComparisonRequired,
          isNot(equals(en.routeComparisonRequired)));
    });
  });

  group('rendering', () {
    testWidgets('the not-found screen renders in Arabic', (tester) async {
      // Rebuilds what the errorBuilder produces, since the router's own
      // builder is not reachable without a full GoRouter.
      final t = AppLocalizationsAr();
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (c) => Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(AppLocalizations.of(c)!.routePageNotFound),
                  FilledButton(
                    onPressed: () {},
                    child: Text(AppLocalizations.of(c)!.routeGoHome),
                  ),
                ],
              ),
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text(t.routePageNotFound), findsOneWidget);
      expect(find.text(t.routeGoHome), findsOneWidget);
      expect(find.text('Page not found'), findsNothing);
    });
  });
}
