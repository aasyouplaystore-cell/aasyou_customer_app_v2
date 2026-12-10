// Stores tab card (client 2026-12-03: "Nearby Stores" look with one big card per store): cover photo (or a soft
// brand-tint block with the store's initial), round logo, follow heart, CAPS name, location, rating pill (only
// when the store has reviews), distance, Open / Closed and the Recommended badge.
import 'package:aasyou/config/theme.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/near_by_stores/model/near_by_store_model.dart';
import 'package:aasyou/screens/near_by_stores/widgets/store_banner_card.dart';
import 'package:aasyou/screens/store_follow/bloc/store_follow_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'widgets/ds/ds_test_support.dart';

StoreData _store({
  int id = 9001,
  String name = 'sharma kirana store',
  String? banner,
  String? logo,
  String? rating = '4.6',
  int? reviews = 87,
  bool open = true,
  double distance = 0.6,
  bool followed = false,
  bool pickupOnly = false,
  String? address = 'Shop 14, Gandhi Market, C-Scheme, Jaipur',
}) =>
    StoreData(
      id: id,
      name: name,
      slug: 'store-$id',
      address: address,
      banner: banner,
      logo: logo,
      distance: distance,
      avgStoreRating: rating,
      totalStoreFeedback: reviews,
      status: StoreStatus(isOpen: open),
      isFollowed: followed,
      followersCount: 4,
      allowHomeDelivery: !pickupOnly,
    );

Future<void> _pump(
  WidgetTester tester,
  StoreData store, {
  Brightness brightness = Brightness.light,
  bool recommended = false,
  VoidCallback? onTap,
  Size size = const Size(412, 915),
}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final router = GoRouter(routes: [
    GoRoute(
      path: '/',
      builder: (_, __) => Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            child: StoreBannerCard(store: store, isRecommended: recommended, onTap: onTap),
          ),
        ),
      ),
    ),
    GoRoute(path: '/login', builder: (_, __) => const Scaffold(body: Text('LOGIN SCREEN'))),
  ]);
  await tester.pumpWidget(MaterialApp.router(
    routerConfig: router,
    theme: AppTheme.lightTheme,
    darkTheme: AppTheme.darkTheme,
    themeMode: brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
  ));
  await tester.pumpAndSettle();
}

const _placeholder = Key('store-cover-placeholder');
const _ratingPill = Key('store-rating-pill');

void main() {
  testWidgets('no banner: soft brand-tint cover with the store initial', (tester) async {
    await _pump(tester, _store(banner: null));
    expect(find.byKey(_placeholder), findsOneWidget);
    // The initial of the CAPS name sits on the cover (the logo monogram is "S" too, so look inside the cover).
    expect(find.descendant(of: find.byKey(_placeholder), matching: find.text('S')), findsOneWidget);
    expect(find.byIcon(Icons.broken_image), findsNothing);
  });

  testWidgets('blank banner string counts as no banner', (tester) async {
    await _pump(tester, _store(banner: '   ', name: 'Brd super mart'));
    expect(find.descendant(of: find.byKey(_placeholder), matching: find.text('B')), findsOneWidget);
  });

  testWidgets('a banner replaces the placeholder', (tester) async {
    await _pump(tester, _store(banner: 'assets/images/placeholder.png'));
    expect(find.byKey(_placeholder), findsNothing);
    expect(find.byType(Image), findsWidgets);
  });

  testWidgets('name is shown in capitals, 2 lines at most', (tester) async {
    final long = 'a very long store name that keeps going on and on ' * 3;
    await _pump(tester, _store(name: long));
    final text = tester.widget<Text>(find.text(long.toUpperCase()));
    expect(text.maxLines, 2);
    expect(text.overflow, TextOverflow.ellipsis);
    expect(tester.takeException(), isNull);
  });

  testWidgets('rating pill shows the rating and the review count', (tester) async {
    await _pump(tester, _store());
    expect(find.byKey(_ratingPill), findsOneWidget);
    expect(find.text('4.6'), findsOneWidget);
    expect(find.text('(87)'), findsOneWidget);
  });

  testWidgets('no reviews: the rating pill is hidden (even for a stored 0.0 or a stale rating)', (tester) async {
    await _pump(tester, _store(rating: '0.0', reviews: 0));
    expect(find.byKey(_ratingPill), findsNothing);
    await _pump(tester, _store(rating: '5.0', reviews: 0, id: 9002));
    expect(find.byKey(_ratingPill), findsNothing);
    await _pump(tester, _store(rating: null, reviews: null, id: 9003));
    expect(find.byKey(_ratingPill), findsNothing);
  });

  testWidgets('distance, open and closed pills', (tester) async {
    await _pump(tester, _store());
    expect(find.text('0.6 km'), findsOneWidget);
    expect(find.text('Open'), findsOneWidget);
    await _pump(tester, _store(open: false, distance: 0, id: 9004));
    expect(find.text('Closed'), findsOneWidget);
    expect(find.textContaining('km'), findsNothing);
  });

  testWidgets('Recommended badge only for a recommended store; pickup-only tag when it does not deliver',
      (tester) async {
    await _pump(tester, _store());
    expect(find.text('Recommended'), findsNothing);
    expect(find.text('Self pickup only'), findsNothing);
    await _pump(tester, _store(id: 9005, pickupOnly: true), recommended: true);
    expect(find.text('Recommended'), findsOneWidget);
    expect(find.text('Self pickup only'), findsOneWidget);
  });

  testWidgets('tapping the card opens the store', (tester) async {
    var taps = 0;
    await _pump(tester, _store(id: 9006), onTap: () => taps++);
    // The tap surface sits above the text on purpose (splash visible over the pictures).
    await tester.tap(find.text('SHARMA KIRANA STORE'), warnIfMissed: false);
    expect(taps, 1);
  });

  testWidgets('heart: follows the controller (flips with any other card of the store)', (tester) async {
    await _pump(tester, _store(id: 9007, followed: false));
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    expect(find.byIcon(Icons.favorite), findsNothing);
    StoreFollowController.instance.markFollowedByServer(9007);
    await tester.pump();
    expect(find.byIcon(Icons.favorite), findsOneWidget);
    expect(find.byIcon(Icons.favorite_border), findsNothing);
  });

  testWidgets('heart: a guest tapping it goes to login and does not open the store', (tester) async {
    var taps = 0;
    await _pump(tester, _store(id: 9008), onTap: () => taps++);
    await tester.tap(find.byTooltip('Follow'));
    await tester.pumpAndSettle();
    expect(find.text('LOGIN SCREEN'), findsOneWidget);
    expect(taps, 0);
  });

  testWidgets('heart has a 48dp target and a label', (tester) async {
    await _pump(tester, _store(id: 9009));
    final size = tester.getSize(find.ancestor(of: find.byIcon(Icons.favorite_border), matching: find.byType(IconButton)));
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
    expect(find.byTooltip('Follow'), findsOneWidget);
  });

  for (final brightness in Brightness.values) {
    testWidgets('accessible in ${brightness.name}, no overflow on a narrow phone with every pill', (tester) async {
      await _pump(
        tester,
        _store(id: 9010, open: false, pickupOnly: true, name: 'Shree Ram Pooja & General Store Bansa Road'),
        brightness: brightness,
        recommended: true,
        size: const Size(320, 700),
      );
      expect(tester.takeException(), isNull);
      await expectKitAccessible(tester, contrast: false);
    });
  }
}
