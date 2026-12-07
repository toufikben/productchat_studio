import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:productchat_studio/features/onboarding/onboarding_screen.dart';
import 'package:productchat_studio/l10n/app_localizations.dart';

/// The walkthrough has to survive the two things that actually break layouts:
/// a long language on a narrow phone, and a user who enlarged the system font.
///
/// Arabic was written first and is the longest of the right-to-left locales,
/// while 360x802 dp is the smallest screen the app still supports. If a page
/// fits there it fits everywhere; if it does not, Arabic users get clipped
/// headings and a next button pushed off screen, which is the kind of breakage
/// nobody notices until it is in the store.
///
/// These tests do not compare pixels. They pump the real screen at a fixed
/// surface and fail on any layout overflow, which is what Flutter reports when
/// a child is bigger than the space it was given.
void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('hive_onboarding_layout');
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

  /// A 360x802 dp surface, the app's smallest supported phone.
  Future<void> pumpAt(
    WidgetTester tester, {
    required Locale locale,
    double textScale = 1.0,
  }) async {
    const size = Size(360, 802);
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const OnboardingScreen(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  /// Walks every page and returns the exceptions raised along the way.
  ///
  /// Overflow is an exception in the framework, not a silent clip, so walking
  /// the flow and draining `takeException` after each page is what actually
  /// proves the layout holds.
  Future<List<Object>> walkAllPages(
    WidgetTester tester,
    AppLocalizations t,
  ) async {
    final problems = <Object>[];
    for (var i = 0; i < 5; i++) {
      final Object? e = tester.takeException() as Object?;
      if (e != null) problems.add(e);
      // Scroll to the bottom of the page too: content below the fold is still
      // laid out and can still overflow.
      final scrollable = find.byType(SingleChildScrollView);
      if (scrollable.evaluate().isNotEmpty) {
        await tester.drag(scrollable.first, const Offset(0, -400));
        await tester.pump();
        final Object? inner = tester.takeException() as Object?;
        if (inner != null) problems.add(inner);
      }
      if (i < 4) {
        await tester.tap(find.text(t.obNext));
        await tester.pumpAndSettle();
      }
    }
    return problems;
  }

  for (final locale in const [
    Locale('ar'),
    Locale('ur'),
    Locale('fa'),
    Locale('de'),
    Locale('en'),
  ]) {
    testWidgets('${locale.languageCode} fits 360dp without overflow',
        (tester) async {
      final t = await AppLocalizations.delegate.load(locale);
      await pumpAt(tester, locale: locale);
      final problems = await walkAllPages(tester, t);
      expect(problems, isEmpty,
          reason: '${locale.languageCode} overflowed: $problems');
    });
  }

  for (final scale in const [1.3, 1.6]) {
    testWidgets('Arabic survives a ${scale}x system font', (tester) async {
      final t = await AppLocalizations.delegate.load(const Locale('ar'));
      await pumpAt(tester, locale: const Locale('ar'), textScale: scale);
      final problems = await walkAllPages(tester, t);
      expect(problems, isEmpty,
          reason: 'Arabic at ${scale}x overflowed: $problems');
    });
  }
}
