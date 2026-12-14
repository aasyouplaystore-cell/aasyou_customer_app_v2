// #196 (owner, Dec 2026: "sab ek hi header se operate chahiye — full application me kuchh nahi aayega kahi
// ka"): the whole app runs off the ONE header delivery location. Driven through the real app (router, blocs,
// repositories, Dio) against the fake network of test/support/shot_http.dart, like tablet_group_a_test.dart:
//   * no location chosen: Home, Markets, Stores, search and the market page show "choose your location" and
//     no location-scoped list request goes out (GET market-categories answers every place without coordinates);
//   * location chosen but nothing serves it: the same "We're not here yet" everywhere;
//   * served: the lists, fetched with the header location's coordinates;
//   * a new header location fetches again; tablets behave the same.
import 'dart:async';

import 'package:aasyou/model/user_location/user_location_model.dart';
import 'package:aasyou/screens/home_page/bloc/market_category/market_category_bloc.dart';
import 'package:aasyou/screens/home_page/bloc/market_category/market_category_event.dart';
import 'package:aasyou/screens/home_page/bloc/market_category/market_category_state.dart';
import 'package:aasyou/screens/home_page/repo/market_category_repo.dart';
import 'package:aasyou/screens/home_page/widgets/sections/home_market_strip_section.dart';
import 'package:aasyou/screens/market_category_list_page/bloc/all_market_categories_bloc/all_market_categories_bloc.dart';
import 'package:aasyou/screens/market_category_list_page/bloc/all_market_categories_bloc/all_market_categories_event.dart';
import 'package:aasyou/screens/market_category_list_page/bloc/all_market_categories_bloc/all_market_categories_state.dart';
import 'package:aasyou/screens/market_category_list_page/widgets/market_category_grid_widget.dart';
import 'package:aasyou/screens/near_by_stores/bloc/near_by_store/near_by_store_bloc.dart';
import 'package:aasyou/screens/near_by_stores/model/near_by_store_model.dart';
import 'package:aasyou/screens/near_by_stores/view/nearyby_stores_page.dart';
import 'package:aasyou/services/location/header_location.dart';
import 'package:aasyou/services/location/service_area.dart';
import 'package:aasyou/services/location/user_location_hive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'shots/shot_app.dart';
import 'support/shot_harness.dart';
import 'support/shot_http.dart';
import 'support/shot_platform.dart';

const _land = Size(1280, 800);
const _port = Size(800, 1280);

const _choose = ValueKey<String>('choose-location-state');
const _notServed = ValueKey<String>('not-served-state');

/// What the fake backend answers for the header location.
enum _World { served, notServed }

_World _world = _World.served;

/// The seeded Jaipur location of the shot world.
UserLocation _jaipur() => UserLocation(
      latitude: kShotLatitude,
      longitude: kShotLongitude,
      fullAddress: 'B-42, Shanti Nagar, C-Scheme, Jaipur, Rajasthan 302001, India',
      area: 'C-Scheme',
      city: 'Jaipur',
      state: 'Rajasthan',
      country: 'India',
      pincode: '302001',
      landmark: 'Near Hanuman Mandir',
    );

/// Sets (or clears) the header location. Hive changes its in-memory copy and notifies at once; the file write
/// is not awaited (inside a widget test's fake-async zone it may queue behind writes that never finish).
void _setLocation(UserLocation? location) {
  final box = Hive.box<dynamic>(HiveLocationHelper.boxName);
  if (location == null) {
    unawaited(box.delete(HiveLocationHelper.currentLocationKey));
  } else {
    unawaited(box.put(HiveLocationHelper.currentLocationKey, location));
  }
}

/// Requests to [path] since the last clear.
List<ShotRequest> _requests(String path) =>
    ShotWorld.backend.requests.where((r) => r.method == 'GET' && r.apiPath == path).toList();

Map<String, Object?> _ok(Object? data) => {'success': true, 'message': 'ok', 'data': data};

Map<String, Object?> _emptyPage({Map<String, Object?> extra = const {}}) =>
    {'current_page': 1, 'last_page': 1, 'per_page': 15, 'total': 0, 'data': const [], ...extra};

/// Not served: the backend's real answers for a place no zone covers (see the controllers named per route).
void _registerWorldFixtures(ShotBackend backend) {
  ShotHandler notServed(Object? Function(ShotRequest r) json, {int status = 200}) =>
      (r) => _world == _World.notServed ? ShotResponse.json(json(r), status: status) : null;

  // MarketCategoryApiController::index: an empty list; with a slug also an empty main_category_data.
  backend.on(
      'GET',
      'market-categories',
      notServed((r) => _ok(_emptyPage(extra: {
            if ((r.uri.queryParameters['slug'] ?? '').isNotEmpty) 'main_category_data': const [],
          }))));
  backend.on('GET', 'market-categories/sub-categories', notServed((_) => _ok(_emptyPage())));
  // StoreApiController::getStoresByLocation outside every zone: success with `data: []` (no paginator).
  backend.on('GET', 'delivery-zone/stores',
      notServed((_) => {'success': true, 'message': 'No delivery zone found', 'data': const []}));
  // FeaturedSectionApiController::index outside every zone: 404 delivery_not_available_at_location.
  backend.on('GET', 'featured-sections',
      notServed((_) => {'success': false, 'message': 'Delivery not available at location', 'data': const []},
          status: 404));
  backend.on(
      'GET',
      'delivery-zone/check',
      notServed((_) => _ok({
            'is_deliverable': false,
            'zone_count': 0,
            'zone': null,
            'zone_id': null,
            'coordinates': {'latitude': kShotLatitude, 'longitude': kShotLongitude},
          })));
  backend.on('GET', 'delivery-zone/products', notServed((_) => _ok(_emptyPage(extra: {'keywords': const []}))));
}

/// Opens [screen] in the real app with or without a header location, in [world].
Future<void> _open(
  WidgetTester tester,
  ShotScreen screen, {
  Size size = kShotSize,
  bool location = true,
  _World world = _World.served,
}) async {
  await loadShotFonts();
  setShotView(tester, size: size);
  _world = world;
  ServiceArea.reset();
  _setLocation(location ? _jaipur() : null);
  await ShotWorld.beforePump(tester, Brightness.light);
  ShotWorld.backend.requests.clear();
  await pumpShot(tester, ShotApp(screen: screen));
  expect(tester.takeException(), isNull, reason: '${screen.shotName} at $size');
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  // The image cache schedules a 10 s clean-up for pictures first seen inside a test.
  await tester.pump(const Duration(seconds: 11));
  _world = _World.served;
  _setLocation(_jaipur());
}

void _expectChooseLocation(String where) {
  expect(find.byKey(_choose), findsOneWidget, reason: '$where: choose your location');
  expect(find.text('Choose your location'), findsOneWidget, reason: where);
  expect(find.text('Select Location'), findsWidgets, reason: '$where: the button opens the location sheet');
  expect(find.byKey(_notServed), findsNothing, reason: '$where: not "We\'re not here yet"');
}

void _expectNotServed(String where) {
  expect(find.byKey(_notServed), findsOneWidget, reason: '$where: We\'re not here yet');
  expect(find.text('We’re not here yet'), findsOneWidget, reason: where);
  expect(find.text('Change Location'), findsWidgets, reason: where);
  expect(find.byKey(_choose), findsNothing, reason: where);
}

void _expectNoLocationState(String where) {
  expect(find.byKey(_choose), findsNothing, reason: where);
  expect(find.byKey(_notServed), findsNothing, reason: where);
}

/// Every request to [path] carried the header location's coordinates.
void _expectHeaderCoordinates(String path) {
  final requests = _requests(path);
  expect(requests, isNotEmpty, reason: 'GET $path was sent');
  for (final r in requests) {
    expect(r.uri.queryParameters['latitude'], '$kShotLatitude', reason: '$r');
    expect(r.uri.queryParameters['longitude'], '$kShotLongitude', reason: '$r');
  }
}

void main() {
  setUpAll(() async {
    await ShotWorld.setUp();
    _registerWorldFixtures(ShotWorld.backend);
  });
  tearDownAll(ShotWorld.tearDown);

  group('HeaderLocation', () {
    test('reads the header location; no location = nothing to send', () {
      _setLocation(null);
      expect(HeaderLocation.current(), isNull);
      expect(HeaderLocation.isSet, isFalse);
      expect(HeaderLocation.requireQuery, throwsA(isA<NoHeaderLocation>()));

      _setLocation(_jaipur());
      expect(HeaderLocation.current()!.city, 'Jaipur');
      expect(HeaderLocation.requireQuery(), {'latitude': '$kShotLatitude', 'longitude': '$kShotLongitude'});
    });

    test('a location change is the coordinates, not the name', () {
      final a = _jaipur();
      final renamed = _jaipur()..area = 'Shanti Nagar';
      final elsewhere = UserLocation(
          latitude: 28.6139,
          longitude: 77.2090,
          fullAddress: '',
          area: '',
          city: 'Delhi',
          state: '',
          country: '',
          pincode: '',
          landmark: '');
      expect(HeaderLocation.keyOf(null), isNull);
      expect(HeaderLocation.keyOf(a), HeaderLocation.keyOf(renamed));
      expect(HeaderLocation.keyOf(a), isNot(HeaderLocation.keyOf(elsewhere)));
    });
  });

  group('ServiceArea', () {
    tearDown(ServiceArea.reset);

    test('asks once per place and remembers the answer', () async {
      var asked = 0;
      ServiceArea.checker = (_) async {
        asked++;
        return false;
      };
      final place = _jaipur();
      expect(ServiceArea.cachedFor(place), isNull);
      expect(await ServiceArea.check(place), isFalse);
      expect(await ServiceArea.check(_jaipur()), isFalse);
      expect(asked, 1);
      expect(ServiceArea.cachedFor(place), isFalse);
      expect(ServiceArea.cachedFor(null), isNull);
    });

    test('a failed check is "not known" and is asked again', () async {
      var asked = 0;
      ServiceArea.checker = (_) async {
        asked++;
        throw StateError('offline');
      };
      expect(await ServiceArea.check(_jaipur()), isNull);
      expect(await ServiceArea.check(_jaipur()), isNull);
      expect(asked, 2);
    });

    test('reads is_deliverable from GET delivery-zone/check', () async {
      ShotWorld.backend.requests.clear();
      _world = _World.notServed;
      expect(await ServiceArea.check(_jaipur()), isFalse);
      ServiceArea.reset();
      _world = _World.served;
      expect(await ServiceArea.check(_jaipur()), isTrue);
      _expectHeaderCoordinates('delivery-zone/check');
    });
  });

  group('NearbyStoresModel', () {
    test('outside every zone (`data: []`) is an empty list of shops, not a parse error', () {
      final model = NearbyStoresModel.fromJson({'success': true, 'message': 'No delivery zone found', 'data': []});
      expect(model.success, isTrue);
      expect(model.data, isNotNull);
      expect(model.data!.stores, isEmpty);
      expect(model.data!.lastPage, 1);
    });

    test('a paginator still parses; no data stays null', () {
      final model = NearbyStoresModel.fromJson(_ok(_emptyPage()));
      expect(model.data!.stores, isEmpty);
      expect(model.data!.currentPage, 1);
      expect(NearbyStoresModel.fromJson({'success': false, 'message': 'x'}).data, isNull);
      expect(NearbyStoresModel.fromJson({'success': false, 'message': 'x', 'data': ['odd']}).data, isNull);
    });
  });

  group('blocs and repositories', () {
    setUp(() {
      ShotWorld.backend.requests.clear();
      _world = _World.served;
      _setLocation(_jaipur());
    });
    tearDown(() {
      _world = _World.served;
      _setLocation(_jaipur());
    });

    test('market-categories: no request at all without a location (the backend would answer every place)',
        () async {
      _setLocation(null);
      final repo = MarketCategoryRepository();
      await expectLater(repo.fetchMarketCategories(perPage: 80, currentPage: 1), throwsA(isA<NoHeaderLocation>()));
      await expectLater(repo.fetchMarketCategoryDetail(slug: 'bapu-bazaar'), throwsA(isA<NoHeaderLocation>()));
      await expectLater(repo.fetchMarketCategorySubCategories(), throwsA(isA<NoHeaderLocation>()));
      await expectLater(repo.fetchMarketCategorySidebar(), throwsA(isA<NoHeaderLocation>()));
      await expectLater(repo.searchMarketCategories(query: 'mobile'), throwsA(isA<NoHeaderLocation>()));
      expect(await repo.fetchStoresByMarketCategorySlug(marketCategorySlug: 'bapu-bazaar'), isNull);
      expect(ShotWorld.backend.requests.where((r) => r.apiPath.startsWith('market-categories')), isEmpty);
      expect(_requests('delivery-zone/stores'), isEmpty);
    });

    test('Markets bloc: no location fails without a request', () async {
      _setLocation(null);
      final bloc = AllMarketCategoriesBloc()..add(FetchAllMarketCategories());
      final state = await bloc.stream.firstWhere((s) => s is AllMarketCategoriesFailed);
      expect(state, isA<AllMarketCategoriesFailed>());
      expect(_requests('market-categories'), isEmpty);
      await bloc.close();
    });

    test('Markets bloc: served = the markets, asked with the header coordinates', () async {
      final bloc = AllMarketCategoriesBloc()..add(FetchAllMarketCategories());
      final state = await bloc.stream.firstWhere((s) => s is AllMarketCategoriesLoaded || s is AllMarketCategoriesFailed);
      expect(state, isA<AllMarketCategoriesLoaded>());
      expect((state as AllMarketCategoriesLoaded).categoryData, isNotEmpty);
      _expectHeaderCoordinates('market-categories');
      await bloc.close();
    });

    test('Markets bloc: not served = an empty list (the page shows "We\'re not here yet")', () async {
      _world = _World.notServed;
      final bloc = AllMarketCategoriesBloc()..add(FetchAllMarketCategories());
      final state = await bloc.stream.firstWhere((s) => s is AllMarketCategoriesLoaded || s is AllMarketCategoriesFailed);
      expect(state, isA<AllMarketCategoriesLoaded>());
      expect((state as AllMarketCategoriesLoaded).categoryData, isEmpty);
      _expectHeaderCoordinates('market-categories');
      await bloc.close();
    });

    test('Home markets bloc: no location, no request (and no Popular Markets request)', () async {
      _setLocation(null);
      final bloc = HomeMarketCategoriesBloc()..add(FetchHomeMarketCategories());
      await bloc.stream.firstWhere((s) => s is HomeMarketCategoriesFailed);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(ShotWorld.backend.requests.where((r) => r.apiPath.startsWith('market-categories')), isEmpty);
      await bloc.close();
    });

    test('Stores bloc: no location fails without a request', () async {
      _setLocation(null);
      final bloc = NearByStoreBloc()..add(const FetchNearByStores(searchQuery: ''));
      await bloc.stream.firstWhere((s) => s is NearByStoreFailed);
      expect(_requests('delivery-zone/stores'), isEmpty);
      await bloc.close();
    });

    test('Stores bloc: outside every zone = loaded with no shops, not failed', () async {
      _world = _World.notServed;
      final bloc = NearByStoreBloc()..add(const FetchNearByStores(searchQuery: ''));
      final state = await bloc.stream.firstWhere((s) => s is NearByStoreLoaded || s is NearByStoreFailed);
      expect(state, isA<NearByStoreLoaded>());
      expect((state as NearByStoreLoaded).stores.stores, isEmpty);
      expect(state.hasReachedMax, isTrue);
      _expectHeaderCoordinates('delivery-zone/stores');
      await bloc.close();
    });

    test('Stores bloc: served = the shops, asked with the header coordinates', () async {
      final bloc = NearByStoreBloc()..add(const FetchNearByStores(searchQuery: ''));
      final state = await bloc.stream.firstWhere((s) => s is NearByStoreLoaded || s is NearByStoreFailed);
      expect((state as NearByStoreLoaded).stores.stores, isNotEmpty);
      _expectHeaderCoordinates('delivery-zone/stores');
      await bloc.close();
    });
  });

  group('the tabs (phone)', () {
    testWidgets('Home: no location asks for one (not "We\'re not here yet") and sends no market request',
        (tester) async {
      await _open(tester, ShotScreen.home, location: false);
      _expectChooseLocation('home');
      expect(find.text('We’re not here yet'), findsNothing);
      expect(ShotWorld.backend.requests.where((r) => r.apiPath.startsWith('market-categories')), isEmpty);
      expect(_requests('featured-sections'), isEmpty);
      expect(_requests('delivery-zone/stores'), isEmpty);
      await _close(tester);
    });

    testWidgets('Home: a location nothing serves is "We\'re not here yet"', (tester) async {
      await _open(tester, ShotScreen.home, world: _World.notServed);
      _expectNotServed('home');
      await _close(tester);
    });

    testWidgets('Home: served shows the sections, fetched for the header location', (tester) async {
      await _open(tester, ShotScreen.home);
      _expectNoLocationState('home');
      expect(find.byType(HomeMarketStripCard), findsWidgets);
      _expectHeaderCoordinates('market-categories');
      _expectHeaderCoordinates('delivery-zone/stores');
      // Home of 15 Dec 2026: no feature-section products and no sub-markets any more.
      expect(_requests('featured-sections'), isEmpty);
      expect(ShotWorld.backend.requests.where((r) => r.apiPath.startsWith('market-categories/sub-categories')),
          isEmpty);
      await _close(tester);
    });

    testWidgets('Markets: no location asks for one and lists no market', (tester) async {
      await _open(tester, ShotScreen.markets, location: false);
      _expectChooseLocation('markets');
      expect(find.byType(MarketCategoryGridWidget), findsNothing);
      expect(_requests('market-categories'), isEmpty);
      await _close(tester);
    });

    testWidgets('Markets: a location no market serves is "We\'re not here yet"', (tester) async {
      await _open(tester, ShotScreen.markets, world: _World.notServed);
      _expectNotServed('markets');
      expect(find.byType(MarketCategoryGridWidget), findsNothing);
      await _close(tester);
    });

    testWidgets('Markets: served lists the markets of the header location', (tester) async {
      await _open(tester, ShotScreen.markets);
      _expectNoLocationState('markets');
      expect(find.byType(MarketCategoryGridWidget), findsOneWidget);
      _expectHeaderCoordinates('market-categories');
      await _close(tester);
    });

    testWidgets('Markets: choosing a location fetches the markets for it', (tester) async {
      await _open(tester, ShotScreen.markets, location: false);
      _expectChooseLocation('markets before');
      _setLocation(_jaipur());
      await settleShot(tester);
      _expectNoLocationState('markets after');
      expect(find.byType(MarketCategoryGridWidget), findsOneWidget);
      expect(_requests('market-categories'), hasLength(1), reason: 'one fetch for the new place');
      _expectHeaderCoordinates('market-categories');
      await _close(tester);
    });

    testWidgets('Stores: no location asks for one and lists no shop', (tester) async {
      await _open(tester, ShotScreen.storesTab, location: false);
      _expectChooseLocation('stores');
      expect(find.byType(StoreCardBanner), findsNothing);
      expect(_requests('delivery-zone/stores'), isEmpty);
      await _close(tester);
    });

    testWidgets('Stores: outside every zone is "We\'re not here yet" (not "No Store Found")', (tester) async {
      await _open(tester, ShotScreen.storesTab, world: _World.notServed);
      _expectNotServed('stores');
      expect(find.text('No Store Found'), findsNothing);
      await _close(tester);
    });

    testWidgets('Stores: served lists the shops; a new location fetches again', (tester) async {
      await _open(tester, ShotScreen.storesTab);
      _expectNoLocationState('stores');
      expect(find.byType(StoreCardBanner), findsWidgets);
      _expectHeaderCoordinates('delivery-zone/stores');

      ShotWorld.backend.requests.clear();
      _world = _World.notServed;
      _setLocation(UserLocation(
          latitude: 19.0760,
          longitude: 72.8777,
          fullAddress: 'Bandra, Mumbai',
          area: 'Bandra',
          city: 'Mumbai',
          state: 'Maharashtra',
          country: 'India',
          pincode: '400050',
          landmark: ''));
      await settleShot(tester);
      final again = _requests('delivery-zone/stores');
      expect(again, isNotEmpty, reason: 'the new place was asked');
      expect(again.last.uri.queryParameters['latitude'], '19.076');
      _expectNotServed('stores after the change');
      await _close(tester);
    });

    testWidgets('Search: no location asks for one', (tester) async {
      await _open(tester, ShotScreen.search, location: false);
      _expectChooseLocation('search');
      expect(_requests('delivery-zone/check'), isEmpty);
      await _close(tester);
    });

    testWidgets('Search: a location nothing serves is "We\'re not here yet"', (tester) async {
      await _open(tester, ShotScreen.search, world: _World.notServed);
      _expectNotServed('search');
      _expectHeaderCoordinates('delivery-zone/check');
      await _close(tester);
    });

    testWidgets('Search: served shows the search page', (tester) async {
      await _open(tester, ShotScreen.search);
      _expectNoLocationState('search');
      expect(find.text('Recently Viewed'), findsOneWidget);
      await _close(tester);
    });

    testWidgets('Search results: no location asks for one', (tester) async {
      await _open(tester, ShotScreen.searchResults, location: false);
      _expectChooseLocation('search results');
      expect(_requests('delivery-zone/products'), isEmpty);
      await _close(tester);
    });

    testWidgets('Market page: no location asks for one and fetches nothing', (tester) async {
      await _open(tester, ShotScreen.marketDetailStores, location: false);
      _expectChooseLocation('market page');
      expect(_requests('market-categories'), isEmpty);
      expect(_requests('delivery-zone/stores'), isEmpty);
      await _close(tester);
    });

    testWidgets('Market page: a market that does not serve the location is "We\'re not here yet"', (tester) async {
      await _open(tester, ShotScreen.marketDetail, world: _World.notServed);
      _expectNotServed('market page');
      await _close(tester);
    });

    testWidgets('Market page: served shows the market, asked with the header coordinates', (tester) async {
      await _open(tester, ShotScreen.marketDetailStores);
      _expectNoLocationState('market page');
      expect(find.byType(StoreCardBanner), findsWidgets);
      _expectHeaderCoordinates('market-categories');
      _expectHeaderCoordinates('delivery-zone/stores');
      await _close(tester);
    });
  });

  group('tablets behave the same', () {
    for (final size in [_land, _port]) {
      final name = size == _land ? 'landscape' : 'portrait';
      testWidgets('$name: Home, Markets and Stores ask for a location when none is chosen', (tester) async {
        for (final screen in [ShotScreen.home, ShotScreen.markets, ShotScreen.storesTab]) {
          await _open(tester, screen, size: size, location: false);
          _expectChooseLocation('${screen.shotName} $name');
          await _close(tester);
        }
      });

      testWidgets('$name: Home, Markets and Stores say "We\'re not here yet" when nothing serves', (tester) async {
        for (final screen in [ShotScreen.home, ShotScreen.markets, ShotScreen.storesTab]) {
          await _open(tester, screen, size: size, world: _World.notServed);
          _expectNotServed('${screen.shotName} $name');
          await _close(tester);
        }
      });
    }
  });
}
