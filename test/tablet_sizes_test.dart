// Tablet audit, Dec 2026: the window sizes groups A/B do not pump. Those are the 12.9" tablet
// (1024x1366 / 1366x1024), the 7" tablet (600x960 / 960x600) and a 390x844 phone, next to the 10"
// 800x1280 / 1280x800. The tests use the main real screens (shot harness: real app, fake network) and check:
// - no layout error at any size;
// - the home's list-tile grids take more columns as the window widens (the whole page is scrolled through);
// - product rows hold more cards on tablets;
// - the intro is side by side only on a landscape expanded tablet;
// - saved address cards line up with the Add Address button on portrait tablets;
// - the cancel / return items dialog and the store reviews dialog stay dialogs on tablets.
import 'dart:math' as math;

import 'package:aasyou/screens/address_list_page/widgets/address_card.dart';
import 'package:aasyou/screens/home_page/widgets/sections/home_featured_products_section.dart';
import 'package:aasyou/screens/home_page/widgets/sections/home_mango_mania_section.dart';
import 'package:aasyou/screens/home_page/widgets/sections/home_section_frame.dart';
import 'package:aasyou/screens/my_orders/widgets/return_dialog.dart';
import 'package:aasyou/utils/widgets/custom_product_card.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'shots/shot_app.dart';
import 'shots/shots_b4.dart';
import 'support/shot_harness.dart';

const _port800 = Size(800, 1280);
const _land1280 = Size(1280, 800);
const _port1024 = Size(1024, 1366);
const _land1366 = Size(1366, 1024);
const _port600 = Size(600, 960);
const _land960 = Size(960, 600);
const _phone = Size(390, 844);

const _tablets = [_port800, _land1280, _port1024, _land1366, _port600, _land960];

/// Runs [body] and returns every render error and exception it raised (first line of each).
Future<List<String>> _capture(WidgetTester tester, Future<void> Function() body) async {
  final errors = <String>[];
  final original = FlutterError.onError;
  FlutterError.onError = (details) => errors.add(details.exceptionAsString().split('\n').first);
  try {
    await body();
  } finally {
    FlutterError.onError = original;
  }
  for (var e = tester.takeException(); e != null; e = tester.takeException()) {
    errors.add('$e'.split('\n').first);
  }
  return errors;
}

/// Opens [screen] at [size] (logical) and returns its render errors.
Future<List<String>> _open(WidgetTester tester, ShotScreen screen, Size size) async {
  await loadShotFonts();
  setShotView(tester, size: size);
  await ShotWorld.beforePump(tester, Brightness.light);
  return _capture(tester, () => pumpShot(tester, ShotApp(screen: screen)));
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  // The image cache schedules a 10 s clean-up for pictures first seen inside a test.
  await tester.pump(const Duration(seconds: 11));
}

/// Column counts of the fixed-count grids under [section] (in build order).
List<int> _gridColumns(WidgetTester tester, Finder section) => [
      for (final grid in tester.widgetList<GridView>(find.descendant(of: section, matching: find.byType(GridView))))
        (grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount).crossAxisCount,
    ];

void main() {
  group('HomeListTileGrid', () {
    const spacing = DsSpace.sm + 2; // the featured grid's spacing

    test('as many ~320dp list tiles as the grid width fits, at most 3', () {
      expect(HomeListTileGrid.columns(568, spacing: spacing), 1); // 600x960
      expect(HomeListTileGrid.columns(768, spacing: spacing), 2); // 800x1280
      expect(HomeListTileGrid.columns(847, spacing: spacing), 2); // 960x600 beside the rail
      expect(HomeListTileGrid.columns(911, spacing: spacing), 2); // 1024x1366 beside the rail (3 overflowed)
      expect(HomeListTileGrid.columns(1167, spacing: spacing), 3); // 1280x800 beside the rail
      expect(HomeListTileGrid.columns(2000, spacing: spacing), 3);
      expect(HomeListTileGrid.columns(2000, spacing: spacing, max: 4), 4);
    });

    test('the tile height follows the tile width at the aspect ratio, up to the cap', () {
      // 2 tiles of 379dp at 2.05.
      expect(
        HomeListTileGrid.extent(768, columns: 2, spacing: spacing, aspect: 2.05, maxExtent: 188),
        closeTo(379 / 2.05, 0.001),
      );
      // One 568dp tile would be 277dp tall: capped.
      expect(HomeListTileGrid.extent(568, columns: 1, spacing: spacing, aspect: 2.05, maxExtent: 188), 188);
    });
  });

  test('return items dialog on tablets: at most 560 wide, 85% of the screen (at most 720) high', () {
    final land = returnDialogTabletConstraints(_land1280);
    expect(land.minWidth, 280);
    expect(land.maxWidth, DsSheetDialog.centerMaxWidth);
    expect(land.maxHeight, 680);
    expect(returnDialogTabletConstraints(_port800).maxHeight, 720);
  });

  group('the real screens', () {
    setUpAll(() async {
      await ShotWorld.setUp();
      installB4ShotPlatform();
    });
    tearDownAll(ShotWorld.tearDown);

    for (final screen in [
      ShotScreen.store,
      ShotScreen.productDetails,
      ShotScreen.search,
      ShotScreen.cart,
      ShotScreen.orders,
      ShotScreen.orderDetails,
      ShotScreen.account,
      ShotScreen.wallet,
      ShotScreen.login,
    ]) {
      testWidgets('${screen.shotName}: no layout error at the tablet sizes and on the phone', (tester) async {
        for (final size in [..._tablets, _phone]) {
          final errors = await _open(tester, screen, size);
          expect(errors, isEmpty, reason: '$size: ${errors.join(', ')}');
          await _close(tester);
        }
      }, timeout: const Timeout(Duration(minutes: 4)));
    }

    testWidgets('home: the list-tile grids get more columns as the window widens, no overflow', (tester) async {
      const featured = [
        (_port600, 1),
        (_port800, 2),
        (_land960, 2),
        (_port1024, 2),
        (_land1280, 3),
        (_land1366, 3),
      ];
      for (final (size, columns) in featured) {
        final errors = await _open(tester, ShotScreen.home, size);
        // Walk the whole page so every section (the product grids sit far down) is built and laid out.
        final featuredColumns = <int>{};
        final mangoColumns = <int>{};
        errors.addAll(await _capture(tester, () async {
          // The page body (the outer scrollable only collapses the app bar).
          final position = tester
              .stateList<ScrollableState>(
                  find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down))
              .map((s) => s.position)
              .reduce((a, b) => a.maxScrollExtent >= b.maxScrollExtent ? a : b);
          for (var step = 0; step < 60; step++) {
            featuredColumns.addAll(_gridColumns(tester, find.byType(FeaturedProductsGridBody)));
            mangoColumns.addAll(_gridColumns(tester, find.byType(HomeMangoManiaSection)));
            if (position.pixels >= position.maxScrollExtent) break;
            position.jumpTo(math.min(position.pixels + size.height * 0.7, position.maxScrollExtent));
            await settleShot(tester, rounds: 1);
          }
        }));
        expect(errors, isEmpty, reason: '$size: ${errors.join(', ')}');
        expect(featuredColumns, {columns}, reason: '$size');
        expect(mangoColumns, isNotEmpty, reason: '$size');
        // The collection grid sits inside a padded panel: never more columns than the featured one.
        expect(mangoColumns.every((c) => c >= 1 && c <= columns), isTrue, reason: '$size: $mangoColumns');
        await _close(tester);
      }
      // The phone keeps its own grids (unchanged code path); its first screen lays out cleanly.
      final errors = await _open(tester, ShotScreen.home, _phone);
      expect(errors, isEmpty, reason: '$_phone: ${errors.join(', ')}');
      await _close(tester);
    }, timeout: const Timeout(Duration(minutes: 6)));

    testWidgets('category products: more cards per row on tablets, no layout error', (tester) async {
      int firstRow() {
        final cards = find.byType(CustomProductCard);
        final top = tester.getTopLeft(cards.first).dy;
        return [for (var i = 0; i < cards.evaluate().length; i++) tester.getTopLeft(cards.at(i)).dy]
            .where((dy) => dy == top)
            .length;
      }

      final errors = await _open(tester, ShotScreen.categoryProducts, _phone);
      expect(errors, isEmpty, reason: '$_phone: ${errors.join(', ')}');
      expect(firstRow(), 2);
      await _close(tester);
      for (final size in _tablets) {
        final errors = await _open(tester, ShotScreen.categoryProducts, size);
        expect(errors, isEmpty, reason: '$size: ${errors.join(', ')}');
        expect(firstRow(), greaterThanOrEqualTo(size.width > size.height ? 4 : 3), reason: '$size');
        await _close(tester);
      }
    }, timeout: const Timeout(Duration(minutes: 4)));

    testWidgets('intro: side by side only on a landscape expanded tablet, stacked elsewhere', (tester) async {
      for (final (size, expected) in [
        (_land1280, findsOneWidget),
        (_land1366, findsOneWidget),
        (_land960, findsOneWidget),
        (_port1024, findsNothing),
        (_port800, findsNothing),
        (_port600, findsNothing),
        (_phone, findsNothing),
      ]) {
        final errors = await _open(tester, ShotScreen.intro, size);
        expect(errors, isEmpty, reason: '$size: ${errors.join(', ')}');
        expect(find.byKey(const ValueKey('intro-side-by-side')), expected, reason: '$size');
        await _close(tester);
      }
    }, timeout: const Timeout(Duration(minutes: 4)));

    testWidgets('saved addresses: on portrait tablets the cards are as wide as the Add Address button',
        (tester) async {
      for (final size in [_port800, _port600]) {
        final errors = await _open(tester, ShotScreen.checkoutAddress, size);
        expect(errors, isEmpty, reason: '$size: ${errors.join(', ')}');
        final bar = tester.getRect(find.descendant(of: find.byType(DsBottomBar), matching: find.byType(DsButton)));
        final card = tester.getRect(find.byType(AddressCard).first);
        expect(card.width, closeTo(bar.width, 1), reason: '$size');
        expect(card.center.dx, closeTo(size.width / 2, 1), reason: '$size');
        await _close(tester);
      }
      // Landscape (expanded) tablets keep the two-column grid; the phone its 600 column.
      for (final size in [_port1024, _land1366, _land960, _phone]) {
        final errors = await _open(tester, ShotScreen.checkoutAddress, size);
        expect(errors, isEmpty, reason: '$size: ${errors.join(', ')}');
        await _close(tester);
      }
    }, timeout: const Timeout(Duration(minutes: 4)));

    testWidgets('cancel / return items dialog: a centred dialog at most 560 wide on tablets', (tester) async {
      for (final size in [_land1280, _port800, _port1024, _port600]) {
        final opened = await _open(tester, ShotScreen.orderDetailsDelivered, size);
        expect(opened, isEmpty, reason: '$size: ${opened.join(', ')}');
        final errors = await _capture(tester, () async {
          final button = find.text('Return');
          await tester.ensureVisible(button.first);
          await tester.tap(button.first, warnIfMissed: false);
          await settleShot(tester, rounds: 2);
        });
        expect(errors, isEmpty, reason: '$size: ${errors.join(', ')}');
        final dialog = find.descendant(of: find.byType(ReturnItemsDialog), matching: find.byType(Dialog));
        expect(dialog, findsOneWidget, reason: '$size');
        // The dialog's surface (the Dialog widget itself fills the route).
        final rect = tester.getRect(find.descendant(of: dialog, matching: find.byType(Material)).first);
        expect(rect.width, lessThanOrEqualTo(DsSheetDialog.centerMaxWidth), reason: '$size');
        expect(rect.center.dx, closeTo(size.width / 2, 1), reason: '$size');
        await _close(tester);
      }
    }, timeout: const Timeout(Duration(minutes: 4)));

    testWidgets('store reviews on tablets: a dialog with one close button', (tester) async {
      for (final size in [_land1280, _port800, _port1024, _port600]) {
        final opened = await _open(tester, ShotScreen.store, size);
        expect(opened, isEmpty, reason: '$size: ${opened.join(', ')}');
        final errors = await _capture(tester, () async {
          final chip = find.byWidgetPredicate((w) => w.runtimeType.toString() == '_RatingChip');
          await tester.tap(chip.first, warnIfMissed: false);
          await settleShot(tester, rounds: 2);
        });
        expect(errors, isEmpty, reason: '$size: ${errors.join(', ')}');
        final closeIcons = find.descendant(
          of: find.byType(DsSheetDialog),
          matching: find.byWidgetPredicate((w) => w is Icon && (w.icon == Icons.close || w.icon == Icons.close_rounded)),
        );
        expect(closeIcons, findsOneWidget, reason: '$size');
        await _close(tester);
      }
    }, timeout: const Timeout(Duration(minutes: 4)));
  });
}
