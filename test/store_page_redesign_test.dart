// Store page redesign (Dec 2026, the client's "dukan" mockup): the header facts come only from real data
// (WhatsApp needs a number, "Closes at" needs plain daily hours), the category tabs filter the product grid,
// and a left / right swipe on the products moves between the tabs.
//
// The last group drives the real page (real router, blocs, repositories, Dio) against the screenshot
// harness's fake network (test/support/shot_http.dart, test/shots/fixtures_store3.dart); no files are written.
import 'package:aasyou/screens/near_by_stores/model/near_by_store_model.dart';
import 'package:aasyou/screens/near_by_stores/utils/store_page_info.dart';
import 'package:aasyou/screens/near_by_stores/widgets/store_category_tabs.dart';
import 'package:aasyou/screens/near_by_stores/widgets/store_header_parts.dart';
import 'package:aasyou/screens/product_detail_page/model/product_detail_model.dart' show ProductData;
import 'package:aasyou/screens/product_listing_page/model/product_listing_type.dart';
import 'package:aasyou/utils/widgets/custom_product_card.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'shots/fixtures.dart';
import 'shots/fixtures_catalog.dart';
import 'shots/fixtures_store3.dart';
import 'shots/shot_app.dart';
import 'support/shot_harness.dart';
import 'support/shot_http.dart';
import 'widgets/ds/ds_test_support.dart';

void main() {
  group('store page info', () {
    test('WhatsApp number: Indian mobiles in any common form, nothing else', () {
      for (final raw in ['9829012345', '09829012345', '+91 98290 12345', '+91-9829012345', '919829012345',
          '0091 9829012345', ' 98290-12345 ']) {
        expect(storeWhatsAppNumber(raw), '919829012345', reason: raw);
      }
      expect(storeWhatsAppNumber('+44 7700 900123'), '447700900123');
      for (final raw in [null, '', '   ', '12345', '0141 2345678', '1412345678', '915829012345', 'call us']) {
        expect(storeWhatsAppNumber(raw), isNull, reason: '$raw');
      }
    });

    test('closing time only from one plain daily range', () {
      expect(storeClosingTime('08:00 AM - 10:00 PM'), const TimeOfDay(hour: 22, minute: 0));
      expect(storeClosingTime('9am-9pm'), const TimeOfDay(hour: 21, minute: 0));
      expect(storeClosingTime('9 a.m. to 8:30 p.m.'), const TimeOfDay(hour: 20, minute: 30));
      expect(storeClosingTime('09:00 – 21:00'), const TimeOfDay(hour: 21, minute: 0));
      expect(storeClosingTime('10 AM - 12 AM'), const TimeOfDay(hour: 0, minute: 0));
      for (final timing in [null, '', 'Mon-Sat 9am-6pm', '9am-1pm, 4pm-9pm', 'Open 24 hours', '9-9', '9am-13pm',
          '25:00 - 26:00', 'closed on Sunday']) {
        expect(storeClosingTime(timing), isNull, reason: '$timing');
      }
    });

    test('categories line: first three distinct titles in server order', () {
      expect(storeCategoriesLine(['Mobile', 'Accessories', ' Repair ', 'Cables']), 'Mobile · Accessories · Repair');
      expect(storeCategoriesLine(['Mobile', null, '', 'Mobile', 'Cables']), 'Mobile · Cables');
      expect(storeCategoriesLine(const []), isEmpty);
    });

    test('verified only for an approved store', () {
      expect(isStoreVerified('approved'), isTrue);
      expect(isStoreVerified('not_approved'), isFalse);
      expect(isStoreVerified(null), isFalse);
    });

    test('a swipe moves one tab and stops at either end', () {
      expect(storeSwipeTarget(0, 4, next: true), 1);
      expect(storeSwipeTarget(3, 4, next: true), 3);
      expect(storeSwipeTarget(2, 4, next: false), 1);
      expect(storeSwipeTarget(0, 4, next: false), 0);
      expect(storeSwipeTarget(-1, 4, next: true), 1);
    });

    test('a tab asks for this store only, keeping brand / attribute filters', () {
      final e = storeCategoryFilterEvent(
          storeSlug: 'satyam-telecom', categorySlug: 'cables', brandSlugs: const ['boat'], attributeIds: const [7]);
      expect(e.type, ProductListingType.store);
      expect(e.storeSlug, 'satyam-telecom');
      expect(e.categorySlugs, ['cables']);
      expect(e.brandSlugs, ['boat']);
      expect(e.attributeIds, [7]);
      expect(storeCategoryFilterEvent(storeSlug: 'satyam-telecom').categorySlugs, isEmpty);
    });
  });

  group('StoreStatusLine', () {
    Future<void> pump(WidgetTester tester, {required bool isOpen, String? timing}) =>
        pumpKit(tester, Brightness.light, child: StoreStatusLine(isOpen: isOpen, timing: timing));

    testWidgets('open with plain daily hours: "Closes at"', (tester) async {
      await pump(tester, isOpen: true, timing: '08:00 AM - 10:00 PM');
      expect(find.textContaining('Open Now'), findsOneWidget);
      expect(find.textContaining('Closes at 10:00 PM'), findsOneWidget);
    });

    testWidgets('no timing: only open / closed', (tester) async {
      await pump(tester, isOpen: true);
      expect(find.textContaining('Open Now'), findsOneWidget);
      expect(find.textContaining('Closes at'), findsNothing);
      expect(find.textContaining('·'), findsNothing);
    });

    testWidgets('hours that are not one daily range are shown as written, never as "Closes at"', (tester) async {
      await pump(tester, isOpen: true, timing: 'Mon-Sat 9am-6pm');
      expect(find.textContaining('Mon-Sat 9am-6pm'), findsOneWidget);
      expect(find.textContaining('Closes at'), findsNothing);
    });

    testWidgets('server times (#175 follow-up): "Closes at" / "Opens at" / tomorrow / weekday', (tester) async {
      Future<void> line({required bool isOpen, String? closesAt, String? opensAt, String? opensDay}) =>
          pumpKit(tester, Brightness.light,
              child: StoreStatusLine(
                isOpen: isOpen,
                timing: 'Mon-Sat 9:00 AM-8:00 PM, Sun closed',
                closesAt: closesAt,
                opensAt: opensAt,
                opensDay: opensDay,
              ));

      await line(isOpen: true, closesAt: '20:00');
      expect(find.textContaining('Closes at 8:00 PM'), findsOneWidget);

      await line(isOpen: false, opensAt: '09:00', opensDay: 'today');
      expect(find.textContaining('Closed'), findsOneWidget);
      expect(find.textContaining('Opens at 9:00 AM'), findsOneWidget);

      await line(isOpen: false, opensAt: '09:30', opensDay: 'tomorrow');
      expect(find.textContaining('Opens tomorrow at 9:30 AM'), findsOneWidget);

      await line(isOpen: false, opensAt: '09:00', opensDay: 'mon');
      expect(find.textContaining('Opens Monday at 9:00 AM'), findsOneWidget);

      // Closed by the Offline switch: no times from the server, the hours text as written.
      await line(isOpen: false);
      expect(find.textContaining('Mon-Sat 9:00 AM-8:00 PM, Sun closed'), findsOneWidget);
      expect(find.textContaining('Opens'), findsNothing);
    });

    test('status times parse from the API', () {
      final s = StoreStatus.fromJson({'is_open': false, 'status': 'online', 'opens_at': '09:00', 'opens_day': 'tomorrow'});
      expect(s.opensAt, '09:00');
      expect(s.opensDay, 'tomorrow');
      expect(s.closesAt, isNull);
      expect(storeApiTime('21:30'), const TimeOfDay(hour: 21, minute: 30));
      expect(storeApiTime('9:30'), isNull);
      expect(storeApiTime(null), isNull);
    });

    testWidgets('closed: "Closed" and the hours, no closing time', (tester) async {
      await pump(tester, isOpen: false, timing: '08:00 AM - 10:00 PM');
      expect(find.textContaining('Closed'), findsOneWidget);
      expect(find.textContaining('08:00 AM - 10:00 PM'), findsOneWidget);
      expect(find.textContaining('Closes at'), findsNothing);
    });
  });

  group('StoreActionsRow', () {
    Future<List<String>> pump(WidgetTester tester, String? phone, {bool withDirections = true}) async {
      final calls = <String>[];
      await pumpKit(
        tester,
        Brightness.light,
        child: StoreActionsRow(
          phone: phone,
          onCall: (n) => calls.add('call:$n'),
          onWhatsApp: (n) => calls.add('wa:$n'),
          onShare: () => calls.add('share'),
          onDirections: withDirections ? () => calls.add('directions') : null,
          follow: const StoreActionButton(icon: Icons.favorite_border, label: 'Follow'),
        ),
      );
      return calls;
    }

    testWidgets('a mobile number: Call and WhatsApp (wa.me form)', (tester) async {
      final calls = await pump(tester, '98290 12345');
      expect(find.text('WhatsApp'), findsOneWidget);
      expect(find.text('Directions'), findsNothing);
      await tester.tap(find.text('WhatsApp'));
      await tester.tap(find.text('Call'));
      expect(calls, ['wa:919829012345', 'call:98290 12345']);
    });

    testWidgets('no number: no WhatsApp, Directions instead, Call disabled', (tester) async {
      final calls = await pump(tester, null);
      expect(find.text('WhatsApp'), findsNothing);
      expect(find.text('Directions'), findsOneWidget);
      await tester.tap(find.text('Call'));
      expect(calls, isEmpty);
      expect(tester.getSemantics(find.text('Call')), containsSemantics(isButton: true, isEnabled: false));
    });

    testWidgets('a landline: no WhatsApp; without a location no Directions either', (tester) async {
      await pump(tester, '0141 2345678', withDirections: false);
      expect(find.text('WhatsApp'), findsNothing);
      expect(find.text('Directions'), findsNothing);
      expect(find.text('Call'), findsOneWidget);
      expect(find.text('Share'), findsOneWidget);
      expect(find.text('Follow'), findsOneWidget);
    });

    testWidgets('meets the tap target and label guidelines', (tester) async {
      await pump(tester, '9829012345');
      await expectKitAccessible(tester);
    });
  });

  group('StoreCategoryTabs and StoreCategorySwipe', () {
    testWidgets('tapping a tab selects it; the selected tab is marked for screen readers', (tester) async {
      var selected = 0;
      await pumpKit(
        tester,
        Brightness.light,
        scroll: false,
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: Column(
              children: [
                StoreCategoryTabs(
                  labels: const ['All products', 'Mobiles', 'Accessories', 'Cables', 'Repair', 'Covers'],
                  selectedIndex: selected,
                  onSelected: (i) => setState(() => selected = i),
                ),
              ],
            ),
          ),
        ),
      );
      // The row scrolls sideways; a tab past the edge is scrolled to, then tapped.
      expect(tester.getRect(find.text('Accessories')).right, greaterThan(412));
      await tester.ensureVisible(find.text('Accessories'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Accessories'));
      await tester.pumpAndSettle();
      expect(selected, 2);
      // The selected tab is brought fully into view.
      final rect = tester.getRect(find.text('Accessories'));
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.right, lessThanOrEqualTo(412));
      expect(tester.getSemantics(find.text('Accessories')),
          containsSemantics(isSelected: true, isButton: true, label: 'Accessories'));
      expect(tester.getSemantics(find.text('Mobiles')), containsSemantics(isSelected: false, isButton: true));
      await expectKitAccessible(tester);
    });

    testWidgets('horizontal swipes switch tabs, vertical drags scroll and do not', (tester) async {
      final swipes = <int>[];
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await pumpKit(
        tester,
        Brightness.light,
        scroll: false,
        home: Scaffold(
          body: StoreCategorySwipe(
            onSwipe: swipes.add,
            child: ListView(
              controller: scroll,
              children: [for (var i = 0; i < 30; i++) SizedBox(height: 80, child: Text('Product $i'))],
            ),
          ),
        ),
      );
      await flingProducts(tester, find.text('Product 2'), const Offset(-250, 0), 1000);
      await tester.pumpAndSettle();
      await flingProducts(tester, find.text('Product 2'), const Offset(250, 0), 1000);
      await tester.pumpAndSettle();
      expect(swipes, [1, -1]);
      await tester.drag(find.text('Product 2'), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(swipes, [1, -1]);
      expect(scroll.offset, greaterThan(0));
      // A short nudge is not a swipe.
      await tester.timedDrag(find.text('Product 5'), const Offset(-20, 0), const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      expect(swipes, [1, -1]);
    });

    testWidgets('drags from the screen edges (the iOS back swipe) or outside the allowed area never switch',
        (tester) async {
      final swipes = <int>[];
      await pumpKit(
        tester,
        Brightness.light,
        scroll: false,
        home: Scaffold(
          body: StoreCategorySwipe(
            onSwipe: swipes.add,
            allowStart: (p) => p.dy > 300,
            child: const SizedBox.expand(),
          ),
        ),
      );
      await tester.flingFrom(const Offset(10, 500), const Offset(300, 0), 1000);
      await tester.flingFrom(const Offset(200, 100), const Offset(-150, 0), 1000);
      await tester.pumpAndSettle();
      expect(swipes, isEmpty);
      await tester.flingFrom(const Offset(200, 500), const Offset(-150, 0), 1000);
      await tester.pumpAndSettle();
      expect(swipes, [1]);
    });

    testWidgets('a shop without categories (no tabs): swipes do nothing', (tester) async {
      final swipes = <int>[];
      await pumpKit(
        tester,
        Brightness.light,
        scroll: false,
        home: Scaffold(body: StoreCategorySwipe(onSwipe: swipes.add, enabled: false, child: const SizedBox.expand())),
      );
      await tester.flingFrom(const Offset(200, 500), const Offset(-200, 0), 1000);
      await tester.pumpAndSettle();
      expect(swipes, isEmpty);
    });
  });

  group('unrated products on a narrow shop page (#287)', () {
    for (final (locale, label) in const [
      (Locale('en'), 'No ratings yet'),
      (Locale('hi'), 'अभी कोई रेटिंग नहीं'),
      (Locale.fromSubtags(languageCode: 'hi', scriptCode: 'Latn'), 'Abhi koi rating nahi'),
    ]) {
      testWidgets('a row with no reviews reserves the line in $locale', (tester) async {
        final products = [ProductData(), ProductData()];
        const width = 144.0; // Two columns on a 320dp phone.
        await pumpKit(
          tester,
          Brightness.dark,
          size: const Size(320, 740),
          child: Builder(
            builder: (context) => Localizations.override(
              context: context,
              locale: locale,
              child: MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.6)),
                child: Builder(builder: (context) {
                  final height = productGridInfoExtent(context, products, variant: ProductCardVariant.storeGrid);
                  expect(height, DsProductCard.infoExtent(context, rating: true));
                  expect(productGridInfoExtent(context, products), DsProductCard.infoExtent(context));
                  return Center(
                    child: SizedBox(
                      width: width,
                      height: width * 0.8 + height,
                      child: const DsProductCard(
                        image: SizedBox.expand(),
                        title: 'Tata Salt Iodised 1 kg',
                        price: DsPriceBlock(price: '₹28'),
                        action: SizedBox(height: 48),
                        showUnrated: true,
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(label), findsOneWidget);
        expect(find.byIcon(Icons.star_outline_rounded), findsOneWidget);
        expect(tester.getSize(find.byType(DsUnrated)).width, lessThanOrEqualTo(width - 16));
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('the real store page', () {
    setUpAll(ShotWorld.setUp);
    tearDownAll(ShotWorld.tearDown);

    Future<void> openStore(WidgetTester tester, ShotScreen screen) async {
      await loadShotFonts();
      setShotView(tester, size: screen.size);
      await ShotWorld.beforePump(tester, Brightness.light);
      ShotWorld.backend.requests.clear();
      await pumpShot(tester, ShotApp(screen: screen));
    }

    Future<void> close(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 5));
    }

    List<String> categoryRequests() => [
          for (final r in ShotWorld.backend.requests)
            if (r.apiPath == 'delivery-zone/products') r.uri.queryParameters['categories'] ?? '',
        ];

    Finder tab(String label) => find.descendant(of: find.byType(StoreCategoryTabs), matching: find.text(label));

    testWidgets('shop and product ratings stay independent when only one item has a review (#287)', (tester) async {
      var active = true;
      addTearDown(() => active = false);
      ShotResponse? reply(Object data) =>
          active ? ShotResponse.json({'success': true, 'message': 'OK', 'data': data}) : null;
      ShotWorld.backend.on('GET', 'stores/${kSharmaKirana.slug}', (_) => reply({
            ...storeJson(kSharmaKirana),
            'avg_store_rating': '0.00',
            'total_store_feedback': 0,
            'avg_products_rating': '5.00',
          }));
      ShotWorld.backend.on('GET', 'delivery-zone/products', (_) => reply({
            'current_page': 1,
            'last_page': 1,
            'per_page': 30,
            'total': 2,
            'data': [
              {...productJson(kAtta), 'ratings': '0', 'rating_count': 0},
              {...productJson(kSalt), 'ratings': '5.0', 'rating_count': 1},
            ],
          }));
      await openStore(tester, ShotScreen.store);
      final cards = find.byType(DsProductCard);
      expect(cards, findsNWidgets(2));
      expect(find.text('No ratings yet'), findsNWidgets(2)); // Shop + first product.
      expect(find.descendant(of: cards.first, matching: find.text('No ratings yet')), findsOneWidget);
      expect(find.text('0.0'), findsNothing);
      expect(find.text('5.0'), findsOneWidget);
      expect(find.descendant(of: cards.last, matching: find.text('5.0')), findsOneWidget);
      expect(find.descendant(of: cards.last, matching: find.text('(1)')), findsOneWidget);
      await close(tester);
    });

    testWidgets('header: tabs of the shop categories, WhatsApp for its mobile, closing time from its hours',
        (tester) async {
      await openStore(tester, ShotScreen.store);
      final categories = storeCategories(kSharmaKirana.slug);
      expect(tab('All products'), findsOneWidget);
      for (final c in categories.take(2)) {
        expect(tab(c.title), findsOneWidget);
      }
      expect(find.text('WhatsApp'), findsOneWidget);
      expect(find.textContaining('Closes at 10:00 PM'), findsOneWidget);
      expect(find.byTooltip('Verified shop'), findsOneWidget);
      expect(find.text('(87)'), findsOneWidget);
      expect(find.text('No ratings yet'), findsNothing);
      await close(tester);
    });

    testWidgets('a tab filters the grid to that category of this store', (tester) async {
      await openStore(tester, ShotScreen.store);
      final categories = storeCategories(kSharmaKirana.slug);
      final own = kShotProducts.where((p) => p.store.slug == kSharmaKirana.slug).toList();
      final first = categories.first;

      ShotWorld.backend.requests.clear();
      await tester.tap(tab(first.title));
      await settleShot(tester);
      final request = ShotWorld.backend.requests.lastWhere((r) => r.apiPath == 'delivery-zone/products');
      expect(request.uri.queryParameters['store'], kSharmaKirana.slug);
      expect(request.uri.queryParameters['categories'], first.slug);
      // The grid builds lazily: the category's first product is on screen, no other category's product is.
      expect(find.text(own.firstWhere((p) => p.categorySlug == first.slug).title), findsOneWidget);
      for (final p in own.where((p) => p.categorySlug != first.slug)) {
        expect(find.text(p.title), findsNothing, reason: p.title);
      }

      // "All products" brings every product of the shop back.
      ShotWorld.backend.requests.clear();
      await tester.tap(tab('All products'));
      await settleShot(tester);
      expect(categoryRequests(), ['']);
      expect(find.text(own.firstWhere((p) => p.categorySlug != first.slug).title), findsOneWidget);
      await close(tester);
    });

    testWidgets('a swipe on the products moves to the next / previous category', (tester) async {
      await openStore(tester, ShotScreen.store);
      final categories = storeCategories(kSharmaKirana.slug);
      final own = kShotProducts.where((p) => p.store.slug == kSharmaKirana.slug).toList();

      // All products -> first category.
      ShotWorld.backend.requests.clear();
      await flingProducts(tester, find.text(own.first.title), const Offset(-260, 0), 1200);
      await settleShot(tester);
      expect(categoryRequests(), [categories.first.slug]);

      // -> second category.
      ShotWorld.backend.requests.clear();
      await flingProducts(tester, find.text(own.firstWhere((p) => p.categorySlug == categories.first.slug).title),
          const Offset(-260, 0), 1200);
      await settleShot(tester);
      expect(categoryRequests(), [categories[1].slug]);
      expect(tester.getSemantics(tab(categories[1].title)), containsSemantics(isSelected: true, isButton: true));

      // Back left-to-right -> first category again.
      ShotWorld.backend.requests.clear();
      await flingProducts(tester, find.text(own.firstWhere((p) => p.categorySlug == categories[1].slug).title),
          const Offset(260, 0), 1200);
      await settleShot(tester);
      expect(categoryRequests(), [categories.first.slug]);
      await close(tester);
    });

    testWidgets('a closed shop: "Closed" with its hours, no closing time', (tester) async {
      await openStore(tester, ShotScreen.storeClosed);
      expect(find.textContaining('Closes at'), findsNothing);
      expect(find.textContaining('08:00 AM - 10:00 PM'), findsOneWidget);
      await close(tester);
    });
  });
}

/// The store header shows the whole banner (#165), so the first products can sit below the fold: scroll the
/// product into view before swiping on it.
Future<void> flingProducts(WidgetTester tester, Finder target, Offset offset, double speed) async {
  await tester.ensureVisible(target);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.fling(target, offset, speed);
}
