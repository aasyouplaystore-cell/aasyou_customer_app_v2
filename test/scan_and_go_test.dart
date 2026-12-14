// Scan & Go (owner's design, 15 Dec 2026): what a scanned QR / typed code opens, the local scan history,
// the bottom bar's Scan & Go tab, and the real screen opened from the bar (camera replaced by a fake).
import 'package:aasyou/screens/dashboard/view/dashboard.dart';
import 'package:aasyou/screens/near_by_stores/view/nearby_store_details.dart';
import 'package:aasyou/screens/scan_and_go/model/shop_code.dart';
import 'package:aasyou/screens/scan_and_go/view/scan_and_go_page.dart';
import 'package:aasyou/screens/scan_and_go/view/scan_history_page.dart';
import 'package:aasyou/screens/scan_and_go/widgets/scan_camera_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'shots/fixtures.dart';
import 'shots/fixtures_catalog.dart';
import 'shots/shot_app.dart';
import 'support/shot_harness.dart';
import 'support/shot_http.dart';
import 'widgets/ds/ds_test_support.dart';

ShopCode? _p(String raw) => ShopCode.parse(raw);

void main() {
  group('ShopCode.parse', () {
    test("a shop's QR link: slug (and the store number from ?ref)", () {
      final c = _p('https://aasyou.com/stores/sharma-kirana-store/?ref=st12')!;
      expect(c.slug, 'sharma-kirana-store');
      expect(c.storeId, 12);
      expect(c.isIdOnly, isFalse);
      expect(_p('https://www.aasyou.com/store/Gupta-General-Store')!.slug, 'gupta-general-store');
      expect(_p('aasyou.com/stores/jaipur-fresh')!.slug, 'jaipur-fresh');
      expect(_p('https://aasyou.com/shop?store_slug=agarwal-mart')!.slug, 'agarwal-mart');
      expect(_p('aasyou://stores?slug=shree-ram-dairy')!.slug, 'shree-ram-dairy');
    });

    test('a typed shop code: the slug, spaces become hyphens, case ignored', () {
      expect(_p('  sharma-kirana-store ')!.slug, 'sharma-kirana-store');
      expect(_p('Sharma Kirana Store')!.slug, 'sharma-kirana-store');
    });

    test('only the store number: st123 / 123 (opened by its shop code AY123)', () {
      expect(_p('st123')!.isIdOnly, isTrue);
      expect(_p('ST123')!.storeId, 123);
      expect(_p('456')!.storeId, 456);
      expect(_p('456')!.shopCode, 'AY456');
      expect(_p('https://aasyou.com/?ref=st9')!.isIdOnly, isTrue);
      expect(_p('0'), isNull);
    });

    test('the short shop code AY1023, however it is typed', () {
      for (final typed in ['AY1023', 'ay1023', 'Ay1023', 'AY 1023', 'ay 1023', 'AY-1023', 'ay_1023', ' AY1023 ',
        'AY - 1023', 'st-1023', 'st 1023']) {
        final c = _p(typed);
        expect(c, isNotNull, reason: typed);
        expect(c!.storeId, 1023, reason: typed);
        expect(c.slug, isNull, reason: typed);
        expect(c.isIdOnly, isTrue, reason: typed);
        expect(c.shopCode, 'AY1023', reason: typed);
      }
      expect(ShopCode.shopCodeFor(7), 'AY7');
      expect(_p('AY9999999999')!.storeId, 9999999999);
      // not a shop code: a zero / leading zero / too long id is not a number we hand out
      expect(_p('AY0')?.storeId, isNull);
      expect(_p('AY01023')?.storeId, isNull);
      expect(_p('AY12345678901')?.storeId, isNull);
      // a slug that merely starts with "ay" stays a slug
      expect(_p('ayodhya-sweets')!.slug, 'ayodhya-sweets');
      expect(_p('AY1023x')!.slug, 'ay1023x');
    });

    test('anything else is not ours', () {
      for (final raw in [
        '',
        '   ',
        'https://evil.example/stores/sharma-kirana-store',
        'https://aasyou.com.evil.example/stores/x',
        'https://aasyou.com/products/atta-5kg',
        'https://aasyou.com/stores/../../admin',
        'javascript:alert(1)',
        'WIFI:S:shop;T:WPA;P:secret;;',
        '8901234567890123456789',
        'stores/abc',
        'x' * 3000,
      ]) {
        expect(_p(raw), isNull, reason: raw);
      }
    });
  });

  group('scan history', () {
    ScanHistoryEntry e(String slug, int minute) =>
        ScanHistoryEntry(slug: slug, name: slug, scannedAt: DateTime(2026, 12, 15, 10, minute));

    test('newest first, one row per shop, capped', () {
      var h = <ScanHistoryEntry>[];
      h = addToScanHistory(h, e('a', 1));
      h = addToScanHistory(h, e('b', 2));
      h = addToScanHistory(h, e('a', 3));
      expect(h.map((x) => x.slug), ['a', 'b']);
      expect(h.first.scannedAt.minute, 3);
      for (var i = 0; i < 30; i++) {
        h = addToScanHistory(h, e('s$i', i));
      }
      expect(h, hasLength(kScanHistoryMax));
      expect(h.first.slug, 's29');
    });

    test('json round trip; malformed rows are dropped', () {
      final entry = ScanHistoryEntry(
          slug: 'sharma-kirana-store', name: 'Sharma Kirana Store', logo: 'x.png', scannedAt: DateTime(2026, 12, 15));
      final back = ScanHistoryEntry.fromJson(entry.toJson())!;
      expect(back.slug, entry.slug);
      expect(back.name, entry.name);
      expect(back.logo, entry.logo);
      expect(back.scannedAt, entry.scannedAt);
      expect(ScanHistoryEntry.fromJson({'slug': '', 'name': 'x', 'scanned_at': '2026-12-15'}), isNull);
      expect(ScanHistoryEntry.fromJson('junk'), isNull);
    });
  });

  test('Scan & Go is shell branch 5: no tab item highlighted', () {
    expect(dashboardNavIndex(kScanAndGoBranch, singleVendor: false), -1);
    expect(dashboardNavIndex(kScanAndGoBranch, singleVendor: true), -1);
  });

  for (final b in [Brightness.light, Brightness.dark]) {
    testWidgets('scan history page (${b.name}): rows open the shop; empty state', (tester) async {
      await pumpKit(tester, b,
          home: ScanHistoryPage(
            load: () async => [
              ScanHistoryEntry(slug: 'sharma-kirana-store', name: 'Sharma Kirana Store', scannedAt: DateTime(2026, 12, 15, 10, 5)),
            ],
            clear: () async {},
          ));
      await tester.pump();
      expect(find.text('SHARMA KIRANA STORE'), findsOneWidget);
      expect(find.textContaining('Scanned 15 Dec'), findsOneWidget);

      await pumpKit(tester, b, home: ScanHistoryPage(key: UniqueKey(), load: () async => const [], clear: () async {}));
      await tester.pump();
      expect(find.text('No scans yet'), findsOneWidget);
    });
  }

  group('the Scan & Go tab in the real app', () {
    late ValueChanged<String> fakeScan;

    setUpAll(() async {
      await ShotWorld.setUp();
      ShotWorld.backend.on(
        'GET',
        'stores/by-code/AY12',
        (_) => ShotResponse.json(
            {'success': true, 'message': 'Store retrieved successfully', 'data': storeJson(kSharmaKirana)}),
      );
      ShotWorld.backend.on(
        'GET',
        'stores/by-code/AY999',
        (_) => ShotResponse.json({'success': false, 'message': 'Store not found', 'data': const []}, status: 404),
      );
      ShotWorld.backend.on(
        'GET',
        'stores/no-such-shop',
        (_) => ShotResponse.json({'success': false, 'message': 'Store not found', 'data': const []}, status: 404),
      );
    });
    tearDownAll(ShotWorld.tearDown);
    setUp(() {
      ScanCameraCard.debugCamera = (context, onCode) {
        fakeScan = onCode;
        return const ColoredBox(color: Color(0xFF1F2430));
      };
    });
    tearDown(() => ScanCameraCard.debugCamera = null);

    Future<void> openScanTab(WidgetTester tester, Size size) async {
      await loadShotFonts();
      setShotView(tester, size: size);
      await ShotWorld.beforePump(tester, Brightness.light);
      await pumpShot(tester, const ShotApp(screen: ShotScreen.home));
      final button = find.byKey(ValueKey(size.width >= 840 ? 'rail-scan-and-go' : 'nav-scan-and-go'));
      await tester.tap(button);
      await settleShot(tester);
      expect(find.byType(ScanAndGoPage), findsOneWidget);
    }

    Future<void> close(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 11));
    }

    for (final size in [kShotSize, const Size(360, 740), const Size(800, 1280), const Size(1280, 800)]) {
      testWidgets('$size: the design sections lay out without errors', (tester) async {
        await openScanTab(tester, size);
        expect(find.text('Scan QR, Visit Shop, Shop & Save Time'), findsOneWidget);
        expect(find.text('Enter Shop Code'), findsOneWidget);
        expect(find.text('Find Nearby Shops'), findsOneWidget);
        expect(find.text('Scan History'), findsOneWidget);
        expect(find.text('Scan • Shop • Save'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await close(tester);
      }, timeout: const Timeout(Duration(minutes: 3)));
    }

    testWidgets("scanning a shop's QR opens its store page (asked with the slug)", (tester) async {
      await openScanTab(tester, kShotSize);
      ShotWorld.backend.requests.clear();
      fakeScan('https://aasyou.com/stores/sharma-kirana-store/?ref=st12');
      await settleShot(tester);
      expect(ShotWorld.backend.requests.where((r) => r.apiPath == 'stores/sharma-kirana-store'), isNotEmpty);
      expect(find.byType(NearbyStoreDetails), findsOneWidget);
      await close(tester);
    }, timeout: const Timeout(Duration(minutes: 3)));

    testWidgets('a shop code (AY12, st12, 12) opens the store page, looked up by code', (tester) async {
      for (final code in ['AY12', 'st12', '12', 'ay-12']) {
        await openScanTab(tester, kShotSize);
        ShotWorld.backend.requests.clear();
        fakeScan(code);
        await settleShot(tester);
        expect(ShotWorld.backend.requests.where((r) => r.apiPath == 'stores/by-code/AY12'), isNotEmpty, reason: code);
        expect(find.byType(NearbyStoreDetails), findsOneWidget, reason: code);
        await close(tester);
      }
    }, timeout: const Timeout(Duration(minutes: 5)));

    testWidgets('an unknown shop code: no store page, no crash', (tester) async {
      await openScanTab(tester, kShotSize);
      fakeScan('AY999');
      await settleShot(tester);
      expect(find.byType(NearbyStoreDetails), findsNothing);
      expect(find.byType(ScanAndGoPage), findsOneWidget);
      expect(tester.takeException(), isNull);
      await close(tester);
    }, timeout: const Timeout(Duration(minutes: 3)));

    testWidgets('a foreign QR or an unknown shop: no store page, no crash', (tester) async {
      await openScanTab(tester, kShotSize);
      ShotWorld.backend.requests.clear();
      fakeScan('https://evil.example/pay');
      await settleShot(tester);
      expect(ShotWorld.backend.requests.where((r) => r.apiPath.startsWith('stores/')), isEmpty,
          reason: 'a foreign code never reaches the API');
      fakeScan('https://aasyou.com/stores/no-such-shop');
      await settleShot(tester);
      expect(find.byType(NearbyStoreDetails), findsNothing);
      expect(find.byType(ScanAndGoPage), findsOneWidget);
      expect(tester.takeException(), isNull);
      await close(tester);
    }, timeout: const Timeout(Duration(minutes: 3)));
  });
}
