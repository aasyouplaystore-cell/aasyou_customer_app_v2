// Home redesign (Dec 2026): the delivery header never shows a phone number, the market categories grid is a
// balanced 2-column grid, the new rails hide when empty, and the section picks (popular markets, featured
// stores, best deals) choose and order what the brief asks for.
import 'package:aasyou/model/user_location/user_location_model.dart';
import 'package:aasyou/screens/address_list_page/model/get_address_list_model.dart';
import 'package:aasyou/screens/home_page/model/market_category_model.dart';
import 'package:aasyou/screens/home_page/widgets/sections/home_delivery_label.dart';
import 'package:aasyou/screens/home_page/widgets/sections/home_featured_stores_section.dart';
import 'package:aasyou/screens/home_page/widgets/sections/home_market_categories_section.dart';
import 'package:aasyou/screens/home_page/widgets/sections/home_picks.dart';
import 'package:aasyou/screens/home_page/widgets/sections/home_popular_markets_section.dart';
import 'package:aasyou/screens/home_page/widgets/sections/home_section_frame.dart';
import 'package:aasyou/screens/home_page/widgets/sections/home_top_address_section.dart';
import 'package:aasyou/screens/near_by_stores/model/near_by_store_model.dart';
import 'package:aasyou/services/location/address_label.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'shots/fixtures.dart';
import 'shots/fixtures_catalog.dart';
import 'widgets/ds/ds_test_support.dart';

const String _phone = '9799569238';

UserLocation _loc({double lat = 26.9124, double lng = 75.7873, String full = '', String area = '', String city = ''}) =>
    UserLocation(
      latitude: lat,
      longitude: lng,
      fullAddress: full,
      area: area,
      city: city,
      state: 'Rajasthan',
      country: 'India',
      pincode: '302001',
      landmark: '',
      id: 'x',
    );

/// The customer's saved HOME address with a contact number typed into its first line (the owner's phone).
AddressListData _savedHomeWithPhone() => AddressListData.fromJson({
      ...kShotHomeAddress,
      'address_line1': '$_phone 9829012345',
      'address_line2': 'Shanti Nagar, C-Scheme',
    });

/// What a saved-address pick stores as the location (saved_address_list_widget.dart).
UserLocation _locFromSaved(AddressListData a) => _loc(
      lat: double.parse(a.latitude!),
      lng: double.parse(a.longitude!),
      full: '${a.addressLine1}, ${a.addressLine2}, ${a.city}, ${a.state}, ${a.zipcode}, ${a.country}',
      area: a.addressLine1!,
      city: a.city!,
    );

MarketCategoryData _market(ShotMarket m, {bool noImage = true}) => MarketCategoryData.fromJson({
      ...marketJson(m),
      if (noImage) ...{'image': '', 'banner': '', 'wide_banner': ''},
    });

StoreData _store(ShotStore s, {bool recommended = false, bool? open}) => StoreData.fromJson({
      ...storeJson(s),
      'logo': '',
      'banner': '',
      'is_recommended': recommended,
      if (open != null) 'status': {'is_open': open, 'status': open ? 'online' : 'offline'},
    });

/// Every piece of text on screen, joined.
String _allText(WidgetTester tester) => tester
    .widgetList<RichText>(find.byType(RichText))
    .map((t) => t.text.toPlainText())
    .join(' | ');

void main() {
  group('AddressLabel: phone numbers', () {
    test('a phone number is never a place name', () {
      for (final t in [_phone, '+91 97995 69238', '97995-69238', '$_phone 9829012345', '+91 $_phone']) {
        expect(AddressLabel.isJunkToken(t), isTrue, reason: t);
      }
      expect(AddressLabel.hasPhoneNumber('Plot 12 302001'), isFalse, reason: 'house number + pincode');
      expect(AddressLabel.isJunkToken('Sector 12'), isFalse);
      expect(AddressLabel.stripPhoneNumbers('$_phone Shanti Nagar'), 'Shanti Nagar');
      expect(AddressLabel.stripPhoneNumbers('Near Main St.'), 'Near Main St.', reason: 'no phone, unchanged');
    });

    test('forHeader drops a phone number typed into the address', () {
      final label = AddressLabel.forHeader(_loc(
        area: '$_phone 9829012345',
        full: '$_phone 9829012345, Shanti Nagar, C-Scheme, Jaipur',
        city: 'Jaipur',
      ));
      expect(label.title, 'Shanti Nagar');
      expect('${label.title} ${label.subtitle}', isNot(contains('97995')));
    });
  });

  group('HomeDeliveryLabel', () {
    test('a saved address is shown by its type, its line without the phone number', () {
      final saved = _savedHomeWithPhone();
      final label = HomeDeliveryLabel.resolve(_locFromSaved(saved), [saved]);
      expect(label.addressType, 'home');
      expect(label.cityLine, 'Jaipur, Rajasthan');
      expect(label.address, 'Shanti Nagar, C-Scheme, Jaipur, Rajasthan');
      expect(label.address, isNot(contains('97995')));
      expect(label.place, isNot(contains('97995')));
    });

    test('a location that is not a saved address is shown by its area', () {
      final label = HomeDeliveryLabel.resolve(
        _loc(lat: 26.80, area: 'C-Scheme', full: 'B-42, Shanti Nagar, C-Scheme, Jaipur', city: 'Jaipur'),
        [_savedHomeWithPhone()],
      );
      expect(label.addressType, isNull);
      expect(label.place, 'C-Scheme');
      expect(label.cityLine, 'Jaipur, Rajasthan');
      expect(label.address, 'B-42, Shanti Nagar, Jaipur');
    });

    test('no stored location asks for one', () {
      expect(HomeDeliveryLabel.resolve(null, const []).hasLocation, isFalse);
    });
  });

  for (final b in [Brightness.light, Brightness.dark]) {
    final mode = b == Brightness.dark ? 'dark' : 'light';

    group('home header ($mode)', () {
      // Owner's home reference (2 Dec 2026): a small first line over the bold "City, State ▾".
      testWidgets('shows "HOME" over the bold "Jaipur, Rajasthan", never the phone number', (tester) async {
        final saved = _savedHomeWithPhone();
        var taps = 0;
        await pumpKit(tester, b,
            child: HomeDeliveryHeader(
              label: HomeDeliveryLabel.resolve(_locFromSaved(saved), [saved]),
              onTap: () => taps++,
            ));
        expect(find.text('HOME'), findsOneWidget);
        expect(find.text('Jaipur, Rajasthan'), findsOneWidget);
        final top = tester.widget<Text>(find.text('HOME')).style!;
        final main = tester.widget<Text>(find.text('Jaipur, Rajasthan')).style!;
        expect(main.fontWeight, FontWeight.w800);
        expect(main.fontSize!, greaterThan(top.fontSize!), reason: 'the city line is the bold, bigger one');
        expect(_allText(tester), isNot(contains('97995')));
        expect(_allText(tester), isNot(contains('98290')));
        await tester.tap(find.text('Jaipur, Rajasthan'));
        expect(taps, 1);
        await expectKitAccessible(tester);
      });

      testWidgets('an unsaved spot shows its area; nothing stored asks to select one', (tester) async {
        await pumpKit(tester, b,
            child: Column(children: [
              HomeDeliveryHeader(
                label: HomeDeliveryLabel.resolve(
                    _loc(lat: 26.8, area: '$_phone C-Scheme', full: 'C-Scheme, Jaipur', city: 'Jaipur'), const []),
                onTap: () {},
              ),
              HomeDeliveryHeader(label: HomeDeliveryLabel.resolve(null, const []), onTap: () {}),
            ]));
        expect(find.text('C-Scheme'), findsOneWidget);
        expect(find.text('Jaipur, Rajasthan'), findsOneWidget);
        expect(find.text('Select Location'), findsOneWidget);
        expect(find.text('Deliver to'), findsOneWidget, reason: 'over "Select Location"');
        expect(_allText(tester), isNot(contains('97995')));
      });
    });

    group('market categories grid ($mode)', () {
      final roots = kShotMarkets.where((m) => m.parentId == null).map(_market).toList();

      Future<List<Rect>> tiles(WidgetTester tester, int count) async {
        await pumpKit(tester, b,
            scroll: false,
            child: SingleChildScrollView(
              child: HomeMarketCategoriesGrid(categories: roots.take(count).toList(), onOpen: (_) {}),
            ));
        return [for (final e in find.byType(HomeMarketTile).evaluate()) tester.getRect(find.byWidget(e.widget))];
      }

      testWidgets('four or more categories: two rows of two equal tiles', (tester) async {
        final r = await tiles(tester, 6);
        expect(r, hasLength(4), reason: 'two rows; "View all" lists the rest');
        expect(r[0].top, r[1].top);
        expect(r[0].left, lessThan(r[1].left));
        expect(r[0].width, closeTo(r[1].width, 0.01));
        expect(r[0].size, r[1].size);
        expect(r[2].top, greaterThan(r[0].bottom));
        expect(r[2].left, r[0].left);
        // Two columns fill the width (16dp gutters, 12dp gap).
        expect(r[0].width * 2 + 12, closeTo(412 - 32, 0.5));
        expect(find.text('Grocery & Kirana'), findsOneWidget);
        expect(find.text('14 stores'), findsOneWidget);
        await expectKitAccessible(tester);
      });

      testWidgets('three categories: one full-width tile, then a pair (no lone half tile)', (tester) async {
        final r = await tiles(tester, 3);
        expect(r, hasLength(3));
        expect(r[0].width, closeTo(412 - 32, 0.5));
        expect(r[1].top, r[2].top);
        expect(r[1].width, closeTo(r[2].width, 0.01));
        expect(r[1].right, lessThan(r[2].left));
      });

      testWidgets('one category: a single full-width tile', (tester) async {
        final r = await tiles(tester, 1);
        expect(r, hasLength(1));
        expect(r[0].width, closeTo(412 - 32, 0.5));
        expect(r[0].height, lessThan(r[0].width), reason: 'a wide card, not a tall poster');
      });
    });

    group('new rails ($mode)', () {
      testWidgets('empty lists draw nothing, not even a heading', (tester) async {
        await pumpKit(tester, b,
            child: const Column(children: [
              HomePopularMarketsRail(markets: [], onOpen: _noop),
              HomeFeaturedStoresRail(stores: []),
            ]));
        expect(find.byType(HomeSectionHeader), findsNothing);
        expect(find.text('Popular Markets'), findsNothing);
        expect(find.text('Featured Stores'), findsNothing);
        for (final type in [HomePopularMarketsRail, HomeFeaturedStoresRail]) {
          expect(tester.getSize(find.byType(type)).height, 0, reason: '$type');
        }
      });

      testWidgets('with data: a titled rail; store names in capitals with rating, distance, open state',
          (tester) async {
        final opened = <String>[];
        await pumpKit(tester, b,
            child: Column(children: [
              HomePopularMarketsRail(
                markets: [_market(kShotMarkets[6]), _market(kShotMarkets[7])],
                onOpen: (m) => opened.add(m.slug!),
              ),
              HomeFeaturedStoresRail(stores: [_store(kSharmaKirana, recommended: true)]),
            ]));
        expect(find.text('Popular Markets'), findsOneWidget);
        expect(find.text('Bapu Bazaar'), findsOneWidget);
        expect(find.text('8 stores'), findsOneWidget);
        expect(find.text('Featured Stores'), findsOneWidget);
        expect(find.text('SHARMA KIRANA STORE'), findsOneWidget);
        expect(find.text('0.6 km'), findsOneWidget);
        expect(find.text('Open'), findsOneWidget);
        await tester.tap(find.text('Bapu Bazaar'));
        expect(opened, ['bapu-bazaar']);
      });

      // Owner's home reference (2 Dec 2026): Popular Markets and Featured Stores are 2-column grids (four at
      // most, "View all" for the rest); a market card has its picture left of the name, a store card on top.
      testWidgets('Popular Markets and Featured Stores: two columns, two rows at most', (tester) async {
        final locals = kShotMarkets.where((m) => m.parentId != null).map(_market).toList();
        final stores = [kSharmaKirana, kGuptaGeneral, kJaipurFresh, kAgarwalMart, kShreeRamDairy].map(_store).toList();
        await pumpKit(tester, b,
            child: Column(children: [
              HomePopularMarketsRail(markets: [...locals, ...locals], onOpen: _noop),
              HomeFeaturedStoresRail(stores: stores),
            ]));
        final marketCards = [
          for (final e in find.byType(HomePopularMarketCard).evaluate()) tester.getRect(find.byWidget(e.widget)),
        ];
        expect(marketCards, hasLength(HomePopularMarketsRail.maxShown));
        expect(marketCards[0].top, marketCards[1].top);
        expect(marketCards[0].width, closeTo(marketCards[1].width, 0.01));
        final gridWidth = tester.getSize(find.byType(HomeTwoColumnGrid).first).width;
        expect(marketCards[0].width * 2 + 12, closeTo(gridWidth - 32, 0.5), reason: '16dp gutters, 12dp gap');
        expect(marketCards[2].top, greaterThan(marketCards[0].bottom));
        // #169: a big picture on top, the full name under it.
        final firstName = tester.getRect(find.text(locals.first.title!).first);
        expect(firstName.top, greaterThan(marketCards[0].top + marketCards[0].width * 10 / 16 - 1));
        expect(firstName.left, lessThan(marketCards[0].left + 20));

        expect(find.text('SHARMA KIRANA STORE'), findsOneWidget);
        expect(find.text('AGARWAL SUPERMART'), findsOneWidget);
        expect(find.text('SHREE RAM DAIRY'), findsNothing, reason: 'the fifth store is behind "View all"');
        final sharma = tester.getRect(find.text('SHARMA KIRANA STORE'));
        final gupta = tester.getRect(find.text('GUPTA GENERAL STORE'));
        expect(sharma.top, closeTo(gupta.top, 0.5), reason: 'side by side');
        await expectKitAccessible(tester);
      });

      testWidgets('a market category card has the brand badge, a two-line name and a chevron', (tester) async {
        await pumpKit(tester, b,
            scroll: false,
            child: SingleChildScrollView(
              child: HomeMarketCategoriesGrid(
                categories: kShotMarkets.where((m) => m.parentId == null).take(2).map(_market).toList(),
                onOpen: (_) {},
              ),
            ));
        expect(find.byType(HomeChevron), findsNWidgets(2));
        final name = tester.widget<Text>(find.text('Grocery & Kirana'));
        expect(name.maxLines, 2);
      });
    });
  }

  group('section picks', () {
    test('Market Categories keep only top-level categories', () {
      final all = kShotMarkets.map(_market).toList();
      expect(homeRootMarkets(all).map((m) => m.parentId), everyElement(isNull));
      expect(homeRootMarkets(all), hasLength(6));
    });

    test('Popular Markets: local markets, most shops first, each once', () {
      final locals = kShotMarkets.where((m) => m.parentId != null).map(_market).toList();
      final picked = homePopularMarkets(
        categories: kShotMarkets.map(_market).toList(),
        subMarkets: locals.reversed.toList(),
      );
      expect(picked.map((m) => m.title), ['Bapu Bazaar', 'Raja Park Market', 'C-Scheme Market', 'Johari Bazaar']);
      expect(homePopularMarkets(categories: const [], subMarkets: const []), isEmpty);
    });

    test('Featured Stores: recommended first, then open shops, server order inside a group', () {
      final picked = homeFeaturedStores([
        _store(kShreeRamDairy, open: false),
        _store(kJaipurFresh, open: true),
        _store(kAgarwalMart, recommended: true, open: false),
        _store(kGuptaGeneral, open: true),
      ]);
      expect(picked.map((s) => s.slug), [
        'agarwal-supermart',
        'jaipur-fresh-fruits-veg',
        'gupta-general-store',
        'shree-ram-dairy',
      ]);
    });

  });
}

void _noop(MarketCategoryData _) {}
