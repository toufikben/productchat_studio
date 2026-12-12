import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:productchat_studio/features/onboarding/onboarding_screen.dart';
import 'package:productchat_studio/l10n/app_localizations.dart';

/// The first-run walkthrough must actually run, and must carry the privacy page.
///
/// The original onboarding was unreachable - the splash jumped to `/home` - so
/// no test could have caught anything about it. These tests pin the two facts
/// that matter: the screen renders five distinct pages, and the last one makes
/// the local-first privacy claim with its four specific guarantees.
void main() {
  late Directory tempDir;

  setUpAll(() async {
    // `Hive.initFlutter` needs path_provider, which is a plugin and therefore
    // absent under `flutter test`. A plain directory initialisation is enough:
    // the screen only reads and writes one flag.
    tempDir = await Directory.systemTemp.createTemp('hive_onboarding_test');
    Hive.init(tempDir.path);
    if (!Hive.isBoxOpen('settings')) {
      await Hive.openBox<dynamic>('settings');
    }
  });

  tearDownAll(() async {
    await Hive.close();
    try {
      await tempDir.delete(recursive: true);
    } catch (_) {}
  });

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: OnboardingScreen(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('the first page explains the app and offers skip and next',
      (tester) async {
    await pump(tester);
    final t = await AppLocalizations.delegate.load(const Locale('en'));

    expect(find.text(t.obP1Title), findsOneWidget);
    expect(find.text(t.obP1Body), findsOneWidget);
    // Skip is present on every page but the last.
    expect(find.text(t.obSkip), findsOneWidget);
    expect(find.text(t.obNext), findsOneWidget);
  });

  testWidgets('five pages, each with its own heading', (tester) async {
    await pump(tester);
    final t = await AppLocalizations.delegate.load(const Locale('en'));
    final headings = [
      t.obP1Title,
      t.obP2Title,
      t.obP3Title,
      t.obP4Title,
      t.obP5Title,
    ];
    // Every heading is distinct - a copy-paste that repeated one page would make
    // the walkthrough five identical screens.
    expect(headings.toSet().length, 5);

    // The dot indicator carries one dot per page.
    final dots = tester.widgetList<AnimatedContainer>(
      find.byType(AnimatedContainer),
    );
    expect(dots.length, 5);
  });

  testWidgets('the last page carries the privacy guarantees', (tester) async {
    await pump(tester);
    final t = await AppLocalizations.delegate.load(const Locale('en'));

    // Walk to the last page.
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.text(t.obNext));
      await tester.pumpAndSettle();
    }

    expect(find.text(t.obP5Title), findsOneWidget);
    // The four falsifiable claims, not a generic "we care" sentence.
    expect(find.text(t.obPrivB1), findsOneWidget);
    expect(find.text(t.obPrivB2), findsOneWidget);
    expect(find.text(t.obPrivB3), findsOneWidget);
    expect(find.text(t.obPrivB4), findsOneWidget);
    // The primary action on the last page is "start", not "next".
    expect(find.text(t.obStart), findsOneWidget);
    // And skip is gone, because it would do nothing here.
    expect(find.text(t.obSkip), findsNothing);
  });

  testWidgets('the privacy page names local processing explicitly',
      (tester) async {
    final t = await AppLocalizations.delegate.load(const Locale('en'));
    // The body must say the photos stay on the device, not merely "private".
    expect(t.obP5Body.toLowerCase(), contains('device'));
    expect(t.obP5Title.toLowerCase(), contains('phone'));
  });
}
