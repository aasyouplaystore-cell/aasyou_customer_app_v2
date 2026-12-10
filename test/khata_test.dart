import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/khata_page/model/khata_models.dart';
import 'package:aasyou/screens/khata_page/widgets/khata_widgets.dart';

/// Client ask (WhatsApp, 2026-11-16): "Mera Khata" — the customer sees the
/// udhaar each store keeps for them, including amounts a store added straight
/// to the khata (e.g. Rs 10,000 at "new test"), which the Khata order filter
/// never showed.
void main() {
  // Shape of GET user/khata as the server sends it.
  final summaryJson = {
    'mobile_verified': true,
    'total_balance': 54500,
    'total_advance': 0,
    'accounts': [
      {
        'id': 3,
        'store_id': 3,
        'store_name': 'new test',
        'store_phone': '9828813881',
        'balance': 10000,
        'updated_at': '2026-11-15T21:00:00+00:00'
      },
      {
        'id': 2,
        'store_id': 4,
        'store_name': 'Ganpati computers',
        'store_phone': null,
        'balance': '44500.00',
        'updated_at': null
      },
    ],
  };

  Future<void> pump(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
      ),
    );
    await tester.pumpAndSettle();
  }

  test('reads the server shape, numbers as numbers or strings', () {
    final summary = KhataSummary.fromJson(summaryJson);

    expect(summary.mobileVerified, isTrue);
    expect(summary.totalBalance, 54500);
    expect(summary.accounts.map((a) => a.storeName),
        ['new test', 'Ganpati computers']);
    expect(summary.accounts[1].balance, 44500);
    expect(summary.accounts[1].updatedAt, isNull);
  });

  test('money uses Indian grouping and shows paise only when there are any',
      () {
    expect(khataMoney(100000), '₹1,00,000');
    expect(khataMoney(1372.88), '₹1,372.88');
    expect(khataMoney(-2000), '₹2,000');
  });

  testWidgets('lists every store with what the customer owes', (tester) async {
    KhataAccountRow? opened;
    await pump(
      tester,
      KhataSummaryView(
        summary: KhataSummary.fromJson(summaryJson),
        onOpenAccount: (a) => opened = a,
      ),
    );

    expect(find.byKey(const ValueKey('khata-total')), findsOneWidget);
    expect(find.text('₹54,500'), findsOneWidget);
    expect(find.text('You owe ₹10,000'), findsOneWidget);
    expect(find.text('You owe ₹44,500'), findsOneWidget);

    // Store names show in capitals (client, 2 Dec 2026); the data keeps
    // the seller's spelling.
    expect(find.text('new test'), findsNothing);
    await tester.tap(find.text('NEW TEST'));
    expect(opened?.id, 3);
  });

  testWidgets(
      'an unverified mobile is asked to verify, not shown an empty khata',
      (tester) async {
    await pump(
      tester,
      KhataSummaryView(
        summary:
            KhataSummary.fromJson({'mobile_verified': false, 'accounts': []}),
        onOpenAccount: (_) {},
      ),
    );

    expect(find.text('Verify your mobile number to see your khata.'),
        findsOneWidget);
    expect(find.byKey(const ValueKey('khata-total')), findsNothing);
  });

  // #209: a customer who signed up without OTP saw only this line and no way forward.
  testWidgets('an unverified mobile gets a Verify button that opens verification',
      (tester) async {
    var verifyTapped = 0;
    await pump(
      tester,
      KhataSummaryView(
        summary:
            KhataSummary.fromJson({'mobile_verified': false, 'accounts': []}),
        onOpenAccount: (_) {},
        onVerifyMobile: () => verifyTapped++,
      ),
    );

    await tester.tap(find.text('Verify'));
    expect(verifyTapped, 1);
  });

  testWidgets('no khata anywhere says so', (tester) async {
    await pump(
      tester,
      KhataSummaryView(
        summary: KhataSummary.fromJson(
            {'mobile_verified': true, 'total_balance': 0, 'accounts': []}),
        onOpenAccount: (_) {},
      ),
    );

    expect(find.text('No store keeps a khata for you yet.'), findsOneWidget);
  });

  testWidgets(
      'passbook lines show udhaar in, payments out and the balance after',
      (tester) async {
    final passbook = KhataPassbook.fromJson({
      'account': {'id': 2, 'store_name': 'Ganpati computers', 'balance': 7000},
      'entries': [
        {
          'id': 10,
          'type': 'sale',
          'amount': 9000,
          'balance_after': 9000,
          'order_id': 46,
          'items': [
            {'title': 'Note 60 Pro', 'quantity': '1.000'}
          ],
          'note': null,
          'created_at': '2026-11-15T21:14:00+05:30'
        },
        {
          'id': 11,
          'type': 'payment',
          'amount': -2000,
          'balance_after': 7000,
          'order_id': null,
          'items': [],
          'note': 'Cash',
          'created_at': '2026-11-16T10:00:00+05:30'
        },
      ],
    });

    await pump(
      tester,
      ListView(children: [
        for (final e in passbook.entries) KhataEntryTile(entry: e)
      ]),
    );

    expect(find.text('Credit · #46'), findsOneWidget);
    expect(find.text('+₹9,000'), findsOneWidget);
    expect(find.textContaining('Note 60 Pro ×1'), findsOneWidget);
    expect(find.text('Payment'), findsOneWidget);
    expect(find.text('−₹2,000'), findsOneWidget);
    expect(find.text('Balance ₹7,000'), findsOneWidget);
    expect(find.textContaining('Cash'), findsOneWidget);
  });
}
