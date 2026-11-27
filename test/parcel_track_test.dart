import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aasyou/config/app_locales.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/parcel_track/parcel_track_page.dart';
import 'package:aasyou/screens/parcel_track/parcel_tracking.dart';

/// #123: `aasyou.com/parcel/<token>/` opens a small tracking screen in the app.
void main() {
  const token = 'Xk29fQ0aLmP4rT7uVw1yZ3bC5dE8gH6jK2nM9pQsRtUvWxYz0aB1cD3eF5gH7iJ9';

  group('ParcelTracking.tokenFromLink', () {
    test('reads the token from the shared link, with or without the trailing slash', () {
      expect(ParcelTracking.tokenFromLink(Uri.parse('https://aasyou.com/parcel/$token/')), token);
      expect(ParcelTracking.tokenFromLink(Uri.parse('https://aasyou.com/parcel/$token')), token);
      expect(ParcelTracking.tokenFromLink(Uri.parse('https://aasyou.com/PARCEL/$token/?utm=wa')), token);
    });

    test('ignores links that are not a parcel', () {
      expect(ParcelTracking.tokenFromLink(Uri.parse('https://aasyou.com/parcel/')), isNull);
      expect(ParcelTracking.tokenFromLink(Uri.parse('https://aasyou.com/parcel/abc/')), isNull);
      expect(ParcelTracking.tokenFromLink(Uri.parse('https://aasyou.com/parcel/a%20b%3Cscript%3E/')), isNull);
      expect(ParcelTracking.tokenFromLink(Uri.parse('https://aasyou.com/stores/parcel/')), isNull);
      expect(ParcelTracking.tokenFromLink(Uri.parse('https://aasyou.com/bill/$token/')), isNull);
      expect(ParcelTracking.tokenFromLink(Uri.parse('https://aasyou.com/products/rice/')), isNull);
    });
  });

  Map<String, dynamic> payload({
    String status = 'picked_up',
    String direction = 'send',
    Object? rider = const {'first_name': 'Ramesh'},
    Object? eta = 12,
    Object? cod = const {'amount': '250.00', 'paid': false},
    Object? cancelledAt,
  }) =>
      {
        'success': true,
        'message': 'ok',
        'data': {
          'status': status,
          'direction': direction,
          'store': {'name': 'BRD Super Mart', 'logo': null},
          'rider': rider,
          'eta_minutes': eta,
          'cod': cod,
          'created_at': '2026-11-26T10:00:00.000000Z',
          'assigned_at': '2026-11-26T10:05:00.000000Z',
          'picked_up_at': status == 'pending' || status == 'assigned' ? null : '2026-11-26T10:20:00.000000Z',
          'delivered_at': status == 'delivered' ? '2026-11-26T10:45:00.000000Z' : null,
          'cancelled_at': cancelledAt,
        },
      };

  group('ParcelTracking.fromResponse', () {
    test('parses the public tracking payload', () {
      final p = ParcelTracking.fromResponse(payload())!;
      expect(p.status, ParcelTracking.pickedUp);
      expect(p.isReceive, isFalse);
      expect(p.storeName, 'BRD Super Mart');
      expect(p.storeLogo, isNull);
      expect(p.riderFirstName, 'Ramesh');
      expect(p.etaMinutes, 12);
      expect(p.codAmount, 250);
      expect(p.codPaid, isFalse);
      expect(p.createdAt, DateTime.utc(2026, 11, 26, 10).toLocal());
      expect(p.timeOf(ParcelTracking.pickedUp), DateTime.utc(2026, 11, 26, 10, 20).toLocal());
      expect(p.deliveredAt, isNull);
      expect(p.isFinal, isFalse);
      expect(p.visibleSteps, ParcelTracking.steps);
    });

    test('optional parts the API leaves out stay empty', () {
      final p = ParcelTracking.fromResponse(payload(status: 'pending', rider: null, eta: null, cod: null))!;
      expect(p.riderFirstName, isNull);
      expect(p.etaMinutes, isNull);
      expect(p.codAmount, isNull);
      expect(p.assignedAt, isNotNull);
    });

    test('receive direction, paid COD, delivered is final', () {
      final p = ParcelTracking.fromResponse(
        payload(status: 'delivered', direction: 'receive', cod: const {'amount': 99.5, 'paid': true}),
      )!;
      expect(p.isReceive, isTrue);
      expect(p.codPaid, isTrue);
      expect(ParcelTracking.rupees(p.codAmount!), '₹99.50');
      expect(ParcelTracking.rupees(250), '₹250');
      expect(p.isFinal, isTrue);
    });

    test('a cancelled parcel lists the steps it reached, then cancelled', () {
      final p = ParcelTracking.fromResponse(
        payload(status: 'cancelled', cancelledAt: '2026-11-26T10:10:00Z')
          ..['data']['picked_up_at'] = null,
      )!;
      expect(p.isFinal, isTrue);
      expect(p.visibleSteps, [ParcelTracking.pending, ParcelTracking.assigned, ParcelTracking.cancelled]);
    });

    test('anything that is not a parcel gives null', () {
      expect(ParcelTracking.fromResponse(null), isNull);
      expect(ParcelTracking.fromResponse('oops'), isNull);
      expect(ParcelTracking.fromResponse({'success': false, 'message': 'Not found', 'data': null}), isNull);
      expect(ParcelTracking.fromResponse(payload(status: 'lost')), isNull);
      expect(ParcelTracking.fromResponse(payload()..['data']['store'] = {'name': ''}), isNull);
    });
  });

  group('ParcelTrackPage', () {
    Future<void> pumpPage(WidgetTester tester, ParcelTrackLoader loader,
        {Locale locale = const Locale('en')}) async {
      // A phone-sized screen, tall enough that the whole list is built.
      tester.view.physicalSize = const Size(390, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => MaterialApp(
            locale: locale,
            localizationsDelegates: AppLocales.delegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: ParcelTrackPage(token: token, loader: loader),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
    }

    testWidgets('shows the store, steps, rider, ETA and COD', (tester) async {
      String? asked;
      await pumpPage(tester, (t) async {
        asked = t;
        return payload();
      });
      expect(asked, token);
      expect(find.text('BRD Super Mart has sent you a parcel'), findsOneWidget);
      expect(find.text('Finding a rider'), findsOneWidget);
      expect(find.text('On the way'), findsOneWidget);
      expect(find.text('Delivered'), findsOneWidget);
      expect(find.text('Rider: Ramesh'), findsOneWidget);
      expect(find.text('Arriving in about 12 min'), findsOneWidget);
      expect(find.text('Pay ₹250 on delivery'), findsOneWidget);
      // Dispose so the 30 s refresh timer is cancelled.
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('Hinglish shows the same screen in Roman Hindi', (tester) async {
      await pumpPage(tester, (_) async => payload(), locale: AppLocales.hinglishLocale);
      expect(find.text('BRD Super Mart ne aapke liye parcel bheja hai'), findsOneWidget);
      expect(find.text('Rider dhoondh rahe hain'), findsOneWidget);
      expect(find.text('Raste mein'), findsOneWidget);
      expect(find.text('Deliver ho gaya'), findsOneWidget);
      expect(find.text('Lagbhag 12 min mein pahunchega'), findsOneWidget);
      expect(find.text('Delivery pe ₹250 dena hai'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('Hindi shows the screen in Devanagari', (tester) async {
      await pumpPage(tester, (_) async => payload(), locale: const Locale('hi'));
      expect(find.text('BRD Super Mart ने आपके लिए पार्सल भेजा है'), findsOneWidget);
      expect(find.text('राइडर ढूँढ रहे हैं'), findsOneWidget);
      expect(find.text('डिलीवरी पर ₹250 देना है'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('an unknown token shows the not-found message with retry', (tester) async {
      await pumpPage(tester, (_) async => {'success': false, 'message': 'Not found', 'data': null});
      expect(find.textContaining('Parcel not found'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('a receive parcel for the store', (tester) async {
      await pumpPage(tester, (_) async => payload(status: 'delivered', direction: 'receive', cod: null, eta: null));
      expect(find.text('Parcel for BRD Super Mart'), findsOneWidget);
      expect(find.textContaining('on delivery'), findsNothing);
    });
  });
}
