import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:productchat_studio/features/home/home_screen.dart';
import 'package:productchat_studio/l10n/app_localizations.dart';
import 'package:productchat_studio/services/billing_service.dart';
import 'package:productchat_studio/services/storage_service.dart';

/// The home dashboard used to overflow by 6.7px on a 360x780 phone.
///
/// The page was a `Column` inside a fixed `Padding` with an `Expanded` at the
/// end. `Expanded` takes whatever height is left, so the column always *exactly*
/// fills the screen - until the tiles and headings above it need more than the
/// screen has, at which point the column has no way to give the surplus
/// anywhere and paints the yellow-and-black overflow band over the "Recent"
/// section. On the 360x1604 device the app was tested on, the band covered the
/// heading completely.
///
/// The fix is a scroll view, which is also what makes the last row reachable
/// instead of fighting the floating nav bar for pixels that do not exist.
///
/// This test asserts the property that was violated: at a short height, the
/// page reports no overflow. Flutter surfaces overflow as a `FlutterError` in
/// the test binding, so an overflowing layout fails the test even though the
/// widget still renders.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // The dashboard reads the credit balance from Hive. Without these boxes the
  // provider throws before the first frame and every assertion below would fail
  // for a reason that has nothing to do with layout.
  setUpAll(() async {
    final directory =
        await Directory.systemTemp.createTemp('productchat-home-layout-');
    Hive.init(directory.path);
    await Hive.openBox<dynamic>('settings');
    await Hive.openBox<dynamic>('payments');
    await Hive.openBox<dynamic>('analytics');
    await Hive.openBox<dynamic>('credits');
    await Hive.openBox<dynamic>('history');
  });

  tearDownAll(() async {
    await Hive.close();
  });

  /// 360x780 is the smallest phone this app supports: the tile width formula
  /// clamps to its 88dp floor there, so the quick-action block is at its widest
  /// relative to the screen.
  const smallPhone = Size(360, 780);

  Future<void> pumpHome(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        // The app's provider hands every widget the same long-lived
        // BillingService. Widget tests tear down and rebuild the tree between
        // cases, so that shared instance is already disposed by the second
        // test, and the dashboard throws "used after being disposed" before it
        // ever lays out. A fresh instance per test keeps the layout assertions
        // about layout.
        overrides: [
          billingProvider.overrideWith(
            (ref) => BillingService(storage: StorageService()),
          ),
        ],
        child: MaterialApp(
          // The dashboard is fully localised, and `AppLocalizations.of` returns
          // null - then throws on the `!` - when no delegate is installed.
          // Without these the build fails before layout, and the overflow
          // assertion would be testing nothing.
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the dashboard does not overflow a 360x780 phone',
      (tester) async {
    await pumpHome(tester, smallPhone);

    // A RenderFlex overflow is reported through FlutterError, which the test
    // binding records. `pumpAndSettle` above would have thrown for a hard
    // exception; this catches the painted-band case, which does not throw.
    expect(tester.takeException(), isNull,
        reason: 'the dashboard overflowed its viewport, which paints the '
            'overflow band over the Recent section');
  });

  testWidgets('the dashboard scrolls, so the last section is reachable',
      (tester) async {
    await pumpHome(tester, smallPhone);

    final scrollable = find.byType(SingleChildScrollView);
    expect(scrollable, findsOneWidget,
        reason: 'a fixed Column cannot give back height it does not have, so '
            'content past the viewport is unreachable and paints an overflow '
            'band instead');

    // The whole page must be taller than the viewport for the scroll to be
    // worth anything, otherwise this test would pass on a layout that merely
    // happens to fit.
    final position = tester
        .state<ScrollableState>(
          find.descendant(
            of: scrollable,
            matching: find.byType(Scrollable),
          ),
        )
        .position;
    expect(position.maxScrollExtent, greaterThan(0),
        reason: 'the content does not extend past the viewport, so the '
            'overflow assertion above proves nothing on this size');
  });

  testWidgets('a tall phone still renders without overflow', (tester) async {
    // The bug only appeared on a short screen, but the fix must not break the
    // case that already worked.
    await pumpHome(tester, const Size(430, 1000));
    expect(tester.takeException(), isNull);
  });

  testWidgets('action tiles never overrun their row on a 320dp phone',
      (tester) async {
    // A 320dp phone is the narrowest width this app supports. The dashboard
    // pads 20dp a side, leaving 280dp for the tiles.
    //
    // The failure this guards against is not a crash: `Wrap` happily moves an
    // over-wide tile to the next run, so a formula that asks for more width
    // than exists silently produces a ragged one-tile-per-row list instead of
    // a grid. Nothing throws, nothing overflows, and the dashboard just looks
    // broken. Four 64dp tiles plus three 10dp gaps need 286dp, which is six
    // more than there is - so on this width the layout has to drop to three
    // columns, and the tiles have to stay inside the padding.
    await pumpHome(tester, const Size(320, 780));

    final tiles = find.byWidgetPredicate(
      (w) => w.runtimeType.toString() == '_QuickActionTile',
    );
    expect(tiles, findsWidgets,
        reason: 'the dashboard renders no action tiles at all');

    // Every tile must sit inside the 20dp page padding. A tile that crosses it
    // is the signature of the old fixed-column formula.
    final screenWidth = 320.0;
    for (var i = 0; i < tester.widgetList(tiles).length; i++) {
      final rect = tester.getRect(tiles.at(i));
      expect(rect.left, greaterThanOrEqualTo(19.5),
          reason: 'tile $i starts left of the page padding');
      expect(rect.right, lessThanOrEqualTo(screenWidth - 19.5),
          reason: 'tile $i overruns the page padding, so the row is wider '
              'than the screen and Wrap will break it onto its own line');
    }

    // And the rows must be full: the first three tiles share a row, which is
    // the property that failed when the width formula over-asked.
    final first = tester.getCenter(tiles.at(0));
    final second = tester.getCenter(tiles.at(1));
    final third = tester.getCenter(tiles.at(2));
    expect(second.dy, closeTo(first.dy, 0.5),
        reason: 'the second tile is not on the same row as the first');
    expect(third.dy, closeTo(first.dy, 0.5),
        reason: 'the third tile wrapped to its own row, so the tiles are no '
            'longer a grid');
  });

  testWidgets('the dashboard advertises the whole implemented feature set',
      (tester) async {
    // The dashboard used to surface seven actions against twenty-one
    // implemented operations. Most of what the app can do was reachable only
    // from the editor toolbar, so the first screen undersold it. The count is
    // asserted loosely on purpose - adding an action should not require
    // editing a number here - but it must not regress to the old handful.
    await pumpHome(tester, const Size(360, 780));

    final tiles = find.byWidgetPredicate(
      (w) => w.runtimeType.toString() == '_QuickActionTile',
    );
    expect(tester.widgetList(tiles).length, greaterThanOrEqualTo(18),
        reason: 'the dashboard has fewer actions than the app implements');
  });
}
