// Tablet layouts of group A (browse and discovery), docs/CUSTOMER-TABLET-2026-12.md: column counts, the
// two-pane screens (wishlist, delivery zones), the store page's category pane, and no layout errors at
// 1280x800 (expanded), 800x1280 (medium) and the 412x915 phone (today's layout).
import 'package:aasyou/config/helper.dart';
import 'package:aasyou/config/theme.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/delivery_zone_list/view/delivery_zone_detail_page.dart';
import 'package:aasyou/screens/home_page/widgets/sections/home_market_strip_section.dart';
import 'package:aasyou/screens/home_page/widgets/sections/home_section_frame.dart';
import 'package:aasyou/screens/home_page/widgets/tablet_rows.dart';
import 'package:aasyou/screens/near_by_stores/view/nearyby_stores_page.dart';
import 'package:aasyou/screens/near_by_stores/widgets/store_category_tabs.dart';
import 'package:aasyou/screens/wishlist_page/view/wishlist_product_listing_page.dart';
import 'package:aasyou/screens/wishlist_page/widgets/wishlist_item_card.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'shots/shot_app.dart';
import 'shots/shots_b4.dart';
import 'support/shot_harness.dart';

const _land = Size(1280, 800);
const _port = Size(800, 1280);
const _phone = Size(412, 915);

/// Themes + l10n + ScreenUtilInit (lib/main.dart's design-size rule) around [home], at [size] with dpr 1.
Future<void> _pumpApp(WidgetTester tester, Size size, Widget home) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(Builder(
    builder: (context) => ScreenUtilInit(
      designSize: screenUtilDesignSize(context),
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: home),
      ),
    ),
  ));
  await tester.pump();
}

Widget _box(int i) => SizedBox(key: ValueKey('box-$i'), height: 40.0 + i);

/// The number of columns of the first [TabletRow].
int _firstRowColumns(WidgetTester tester) => tester.widget<TabletRow>(find.byType(TabletRow).first).columns;

void main() {
  group('TabletRows', () {
    test('splits items into rows', () {
      expect(TabletRows.rowCount(7, 3), 3);
      expect(TabletRows.rowCount(6, 3), 2);
      expect(TabletRows.rowCount(0, 3), 0);
      expect(TabletRows.rowOf([1, 2, 3, 4, 5, 6, 7], 2, 3), [7]);
    });

    testWidgets('a row is as tall as its tallest card; a short last row keeps the column width', (tester) async {
      await _pumpApp(tester, _land, TabletRows(columns: 3, gap: 10, children: [for (var i = 0; i < 4; i++) _box(i)]));
      expect(find.byType(TabletRow), findsNWidgets(2));
      // Row 1: three boxes stretched to the tallest (42).
      expect(tester.getSize(find.byKey(const ValueKey('box-0'))).height, 42);
      // Row 2: the lone box keeps a third of the width.
      final lone = tester.getSize(find.byKey(const ValueKey('box-3')));
      expect(lone.width, closeTo((1280 - 20) / 3, 0.5));
      expect(tester.takeException(), isNull);
    });

    test('tabletPageInsets centres a column of at most maxWidth', () {
      expect(tabletPageInsets(1199).left, DsSpace.lg);
      expect(tabletPageInsets(1600).left, 200 + DsSpace.lg);
      expect(tabletPageInsets(1600, maxWidth: DsSize.maxFormWidth).right, 440 + DsSpace.lg);
    });
  });

  group('HomeTwoColumnGrid', () {
    Future<void> pumpGrid(WidgetTester tester, Size size, int count) => _pumpApp(tester, size,
        SingleChildScrollView(child: HomeTwoColumnGrid(children: [for (var i = 0; i < count; i++) _box(i)])));

    testWidgets('phone: rows of two (today)', (tester) async {
      await pumpGrid(tester, _phone, 5);
      expect(find.byType(TabletRow), findsNothing);
      for (var i = 0; i < 5; i++) {
        expect(find.byKey(ValueKey('box-$i')), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('portrait tablet: rows of three, full rows only', (tester) async {
      await pumpGrid(tester, _port, 5);
      expect(_firstRowColumns(tester), 3);
      expect(find.byKey(const ValueKey('box-2')), findsOneWidget);
      expect(find.byKey(const ValueKey('box-3')), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('landscape tablet: rows of four', (tester) async {
      await pumpGrid(tester, _land, 8);
      expect(find.byType(TabletRow), findsNWidgets(2));
      expect(_firstRowColumns(tester), 4);
      expect(tester.takeException(), isNull);
    });

    testWidgets('fewer cards than columns: all shown in one row', (tester) async {
      await pumpGrid(tester, _land, 2);
      expect(find.byType(TabletRow), findsOneWidget);
      expect(find.byKey(const ValueKey('box-1')), findsOneWidget);
    });
  });

  group('StoreCategoryPane', () {
    testWidgets('lists the categories, marks the selected one and reports taps', (tester) async {
      final taps = <int>[];
      await _pumpApp(
        tester,
        _land,
        SizedBox(
          width: StoreCategoryPane.width,
          child: StoreCategoryPane(
              labels: const ['All products', 'Atta', 'Snacks'], selectedIndex: 1, onSelected: taps.add),
        ),
      );
      expect(find.text('Snacks'), findsOneWidget);
      final selected = tester.getSemantics(find.text('Atta'));
      expect(selected.flagsCollection.isSelected, isTrue);
      await tester.tap(find.text('Snacks'));
      expect(taps, [2]);
    });
  });

  group('the real screens', () {
    setUpAll(() async {
      await ShotWorld.setUp();
      installB4ShotPlatform();
    });
    tearDownAll(ShotWorld.tearDown);

    Future<void> open(WidgetTester tester, ShotScreen screen, Size size) async {
      await loadShotFonts();
      setShotView(tester, size: size);
      await ShotWorld.beforePump(tester, Brightness.light);
      await pumpShot(tester, ShotApp(screen: screen));
      expect(tester.takeException(), isNull, reason: '${screen.shotName} at $size');
    }

    Future<void> close(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      // The image cache schedules a 10 s clean-up for pictures first seen inside a test.
      await tester.pump(const Duration(seconds: 11));
    }

    testWidgets('wishlist: two panes on a landscape tablet, a tap selects instead of pushing', (tester) async {
      await open(tester, ShotScreen.wishlist, _land);
      expect(find.byType(WishlistProductListingPage), findsOneWidget);
      expect(find.byType(VerticalDivider), findsWidgets);
      final first = tester.widget<WishlistProductListingPage>(find.byType(WishlistProductListingPage));
      expect(first.embedded, isTrue);
      expect(tester.widgetList<WishlistItemCard>(find.byType(WishlistItemCard)).where((c) => c.selected), hasLength(1));

      await tester.tap(find.byType(WishlistItemCard).at(1));
      await settleShot(tester);
      final second = tester.widget<WishlistProductListingPage>(find.byType(WishlistProductListingPage));
      expect(second.wishlistId, isNot(first.wishlistId));
      expect(tester.takeException(), isNull);
      await close(tester);
    });

    for (final size in [_port, _phone]) {
      testWidgets('wishlist at $size: one pane', (tester) async {
        await open(tester, ShotScreen.wishlist, size);
        expect(find.byType(WishlistProductListingPage), findsNothing);
        expect(find.byType(WishlistItemCard), findsWidgets);
        await close(tester);
      });
    }

    testWidgets('delivery zones: zone list beside the selected zone on a landscape tablet', (tester) async {
      await open(tester, ShotScreen.deliveryZones, _land);
      expect(find.byType(DeliveryZoneDetailPage), findsOneWidget);
      expect(tester.widget<DeliveryZoneDetailPage>(find.byType(DeliveryZoneDetailPage)).embedded, isTrue);
      await close(tester);
    });

    for (final size in [_port, _phone]) {
      testWidgets('delivery zones at $size: list only', (tester) async {
        await open(tester, ShotScreen.deliveryZones, size);
        expect(find.byType(DeliveryZoneDetailPage), findsNothing);
        await close(tester);
      });
    }

    testWidgets('store page: vertical category pane on a landscape tablet, tabs elsewhere', (tester) async {
      await open(tester, ShotScreen.store, _land);
      expect(find.byType(StoreCategoryPane), findsOneWidget);
      expect(find.byType(StoreCategoryTabs), findsNothing);
      await close(tester);

      for (final size in [_port, _phone]) {
        await open(tester, ShotScreen.store, size);
        expect(find.byType(StoreCategoryPane), findsNothing, reason: '$size');
        expect(find.byType(StoreCategoryTabs), findsOneWidget, reason: '$size');
        await close(tester);
      }
    });

    testWidgets('stores tab: store cards in rows of 3 / 2 on tablets, one list on phones', (tester) async {
      await open(tester, ShotScreen.storesTab, _land);
      expect(_firstRowColumns(tester), 3);
      await close(tester);

      await open(tester, ShotScreen.storesTab, _port);
      expect(_firstRowColumns(tester), 2);
      await close(tester);

      await open(tester, ShotScreen.storesTab, _phone);
      expect(find.byType(TabletRow), findsNothing);
      expect(find.byType(StoreCardBanner), findsWidgets);
      await close(tester);
    });

    // Home of 15 Dec 2026: market categories are one horizontal strip (about two cards across a phone since the
    // 23 Dec mockup, wider-capped cards and more of them on tablets), every card on the same row.
    testWidgets('home: market categories in one strip, two across a phone, capped card width on tablets',
        (tester) async {
      for (final size in [_land, _port, _phone]) {
        await open(tester, ShotScreen.home, size);
        final cards = find.byType(HomeMarketStripCard);
        expect(cards, findsWidgets, reason: '$size');
        final tops = {for (var i = 0; i < cards.evaluate().length; i++) tester.getTopLeft(cards.at(i)).dy};
        expect(tops, hasLength(1), reason: '$size: one row');
        final width = tester.getSize(cards.first).width;
        expect(width, lessThanOrEqualTo(220), reason: '$size');
        if (size == _phone) expect(width, closeTo(homeMarketCardWidth(_phone.width), 0.5));
        await close(tester);
      }
    });

    for (final screen in [
      ShotScreen.markets,
      ShotScreen.marketDetail,
      ShotScreen.marketDetailStores,
      ShotScreen.categoryProducts,
      ShotScreen.search,
      ShotScreen.categories,
      ShotScreen.subCategories,
      ShotScreen.brands,
      ShotScreen.wishlistProducts,
      ShotScreen.saveForLater,
      ShotScreen.shoppingList,
      ShotScreen.deliveryZoneDetail,
    ]) {
      testWidgets('${screen.shotName}: lays out at both tablet sizes', (tester) async {
        for (final size in [_land, _port]) {
          await open(tester, screen, size);
          await close(tester);
        }
      });
    }
  });
}
