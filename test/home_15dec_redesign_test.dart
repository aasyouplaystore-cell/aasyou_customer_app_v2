// Home redesign of 15 Dec 2026 (owner's design image, docs/design-home-15dec.png): header, search, banners,
// Market Categories strip, Followed Shops (nearby shops for someone who follows none) and the bottom bar
// with the raised "Scan & Go" circle. Pure picks plus the widgets that carry the design's rules.
import 'package:aasyou/screens/dashboard/view/dashboard.dart';
import 'package:aasyou/screens/home_page/model/market_category_model.dart';
import 'package:aasyou/screens/home_page/widgets/sections/home_header_section.dart';
import 'package:aasyou/screens/home_page/widgets/sections/home_market_strip_section.dart';
import 'package:aasyou/screens/home_page/widgets/sections/home_picks.dart';
import 'package:aasyou/screens/home_page/widgets/sections/home_shops_section.dart';
import 'package:aasyou/screens/near_by_stores/model/near_by_store_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:flutter_test/flutter_test.dart';

import 'shots/fixtures.dart';
import 'shots/fixtures_catalog.dart';
import 'widgets/ds/ds_test_support.dart';

StoreData _store(ShotStore s, {bool followed = false, bool recommended = false, bool? open, String? slug}) =>
    StoreData.fromJson({
      ...storeJson(s),
      'logo': '',
      'banner': '',
      'is_followed': followed,
      'is_recommended': recommended,
      if (slug != null) 'slug': slug,
      if (open != null) 'status': {'is_open': open, 'status': open ? 'online' : 'offline'},
    });

MarketCategoryData _market(ShotMarket m) =>
    MarketCategoryData.fromJson({...marketJson(m), 'image': '', 'banner': '', 'wide_banner': ''});

bool _followedFlag(StoreData s) => s.isFollowed ?? false;

void main() {
  group('homeShopsPick', () {
    test('followed shops, in server order, at most max', () {
      final stores = [
        _store(kSharmaKirana),
        _store(kGuptaGeneral, followed: true),
        _store(kJaipurFresh, followed: true),
        _store(kAgarwalMart, followed: true),
      ];
      final pick = homeShopsPick(stores, isFollowed: _followedFlag, max: 2);
      expect(pick.followed, isTrue);
      expect(pick.stores.map((s) => s.slug), [kGuptaGeneral.slug, kJaipurFresh.slug]);
    });

    test('no followed shop: nearby shops, recommended and open first', () {
      final stores = [
        _store(kSharmaKirana, open: false),
        _store(kGuptaGeneral, open: true),
        _store(kJaipurFresh, recommended: true, open: false),
      ];
      final pick = homeShopsPick(stores, isFollowed: _followedFlag);
      expect(pick.followed, isFalse);
      expect(pick.stores.map((s) => s.slug), [kJaipurFresh.slug, kGuptaGeneral.slug, kSharmaKirana.slug]);
    });

    test('a shop without a slug cannot be opened and is left out, even when followed', () {
      final pick = homeShopsPick([_store(kSharmaKirana, followed: true, slug: '')], isFollowed: _followedFlag);
      expect(pick.followed, isFalse);
      expect(pick.stores, isEmpty);
    });

    test('the live follow state wins over the server snapshot', () {
      final stores = [_store(kSharmaKirana, followed: true), _store(kGuptaGeneral)];
      final pick = homeShopsPick(stores, isFollowed: (s) => s.slug == kGuptaGeneral.slug);
      expect(pick.stores.single.slug, kGuptaGeneral.slug);
    });
  });

  group('homeAvailability', () {
    const s = HomeListStatus.some, e = HomeListStatus.empty, l = HomeListStatus.loading;
    const f = HomeListStatus.failed, u = HomeListStatus.unused;
    test('anything in either list = served', () {
      for (final other in HomeListStatus.values) {
        expect(homeAvailability(stores: s, markets: other), HomeAvailability.served);
        expect(homeAvailability(stores: other, markets: s), HomeAvailability.served);
      }
    });
    test('nothing yet and one still loading = loading', () {
      expect(homeAvailability(stores: l, markets: e), HomeAvailability.loading);
      expect(homeAvailability(stores: e, markets: l), HomeAvailability.loading);
      expect(homeAvailability(stores: u, markets: l), HomeAvailability.loading);
    });
    test('answered empty and nothing anywhere = not served ("We\'re not here yet")', () {
      expect(homeAvailability(stores: e, markets: e), HomeAvailability.notServed);
      expect(homeAvailability(stores: e, markets: f), HomeAvailability.notServed);
      expect(homeAvailability(stores: u, markets: e), HomeAvailability.notServed);
    });
    test('network failures alone never claim "not here"', () {
      expect(homeAvailability(stores: f, markets: f), HomeAvailability.served);
      expect(homeAvailability(stores: u, markets: f), HomeAvailability.served);
    });
  });

  group('market strip picks', () {
    test('four cards across a phone, clamped on tiny phones and tablets', () {
      final phone = homeMarketCardWidth(412);
      expect(phone * 4 + 3 * 10 + 32, closeTo(412, 0.01));
      expect(homeMarketCardWidth(320), 84);
      expect(homeMarketCardWidth(1200), 150);
    });

    test('icons follow the market name', () {
      expect(homeMarketIcon('Sabzi Mandi'), TablerIcons.leaf);
      expect(homeMarketIcon('Kapda Market'), TablerIcons.shirt);
      expect(homeMarketIcon('Hardware Market'), TablerIcons.tools);
      expect(homeMarketIcon('Chomu Main Market'), TablerIcons.building_store);
      expect(homeMarketIcon(null), TablerIcons.building_store);
    });
  });

  for (final b in [Brightness.light, Brightness.dark]) {
    final mode = b == Brightness.dark ? 'dark' : 'light';

    group('home sections ($mode)', () {
      testWidgets('followed shops: heading, subtitle, View all pill, name in capitals, distance, Open', (tester) async {
        var viewAll = 0;
        await pumpKit(tester, b,
            child: Column(children: [
              HomePillSectionHeader(
                  title: 'Followed Shops', subtitle: 'Your saved & followed shops', onViewAll: () => viewAll++),
              HomeShopsGrid(
                followed: true,
                stores: [
                  _store(kSharmaKirana, followed: true, open: true),
                  _store(kGuptaGeneral, followed: true, open: false)
                ],
              ),
            ]));
        expect(find.text('Your saved & followed shops'), findsNWidgets(2));
        expect(find.text('SHARMA KIRANA STORE'), findsOneWidget);
        expect(find.text('0.6 km'), findsOneWidget);
        expect(find.text('Open'), findsOneWidget);
        expect(find.text('Closed'), findsOneWidget);
        expect(find.byIcon(Icons.favorite), findsNWidgets(2), reason: 'followed shops show a filled heart');
        await tester.tap(find.text('View all').first);
        expect(viewAll, 1);
        expect(tester.takeException(), isNull);
      });

      testWidgets('no followed shop: "Nearby Shops" in the same cards', (tester) async {
        await pumpKit(tester, b, child: HomeShopsGrid(followed: false, stores: [_store(kJaipurFresh, open: true)]));
        expect(find.text('Nearby Shops'), findsOneWidget);
        expect(find.text('Followed Shops'), findsNothing);
        expect(find.byIcon(Icons.favorite_border), findsOneWidget);
      });

      testWidgets('market strip cards: two-line name on a pastel band, opens the market', (tester) async {
        final opened = <String>[];
        final markets = kShotMarkets.where((m) => m.parentId == null).map(_market).toList();
        await pumpKit(tester, b,
            child: Row(children: [
              for (var i = 0; i < 3; i++)
                SizedBox(
                  width: homeMarketCardWidth(412),
                  height: 150,
                  child: HomeMarketStripCard(market: markets[i], index: i, onTap: () => opened.add(markets[i].slug!)),
                ),
            ]));
        await tester.tap(find.text(markets[1].title!));
        expect(opened, [markets[1].slug]);
        expect(tester.takeException(), isNull);
      });

      testWidgets('search bar: placeholder and mic both open the search', (tester) async {
        var opens = 0;
        await pumpKit(tester, b, child: HomeSearchBar(onTap: () => opens++));
        await tester.tap(find.text('Search markets, stores, products…'));
        await tester.tap(find.byTooltip('Voice search'));
        expect(opens, 2);
      });

      testWidgets('square buttons: count bubble (9+ above nine) and unread dot', (tester) async {
        await pumpKit(tester, b,
            child: Row(children: [
              HomeSquareButton(icon: Icons.notifications_none, tooltip: 'Notifications', dot: true, onTap: () {}),
              HomeSquareButton(icon: Icons.shopping_cart_outlined, tooltip: 'Cart', count: 12, onTap: () {}),
            ]));
        expect(find.text('9+'), findsOneWidget);
        expect(find.bySemanticsLabel('Cart, 12'), findsOneWidget);
      });
    });

    group('bottom bar ($mode)', () {
      for (final size in [const Size(360, 740), const Size(412, 915), const Size(800, 1280)]) {
        testWidgets('$size: four tabs on the 0..3 numbering, Scan & Go opens its page, no overflow', (tester) async {
          final taps = <int>[];
          var scans = 0;
          await pumpKit(tester, b,
              size: size,
              home: Scaffold(
                bottomNavigationBar: DashboardBottomNav(
                  currentIndex: 0,
                  singleVendor: false,
                  onDestinationSelected: taps.add,
                  onScanAndGo: () => scans++,
                ),
              ));
          for (final label in ['Home', 'Markets', 'Stores', 'Account']) {
            await tester.tap(find.text(label));
          }
          await tester.tap(find.byKey(const ValueKey('nav-scan-and-go')));
          expect(taps, [0, 1, 2, 3]);
          expect(scans, 1);
          expect(find.text('Scan & Go'), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }

      testWidgets('selected tab is announced as selected; large text does not break the bar', (tester) async {
        await pumpKit(tester, b,
            size: const Size(360, 740),
            home: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2)),
              child: Scaffold(
                bottomNavigationBar: DashboardBottomNav(
                  currentIndex: 2,
                  singleVendor: true,
                  onDestinationSelected: (_) {},
                  onScanAndGo: () {},
                ),
              ),
            ));
        expect(find.text('My Orders'), findsOneWidget);
        expect(tester.getSemantics(find.bySemanticsLabel('My Orders')),
            containsSemantics(isSelected: true, isButton: true));
        expect(tester.takeException(), isNull);
      });
    });
  }
}
