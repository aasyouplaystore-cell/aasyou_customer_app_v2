import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/product_detail_page/widgets/seller_store_name_card.dart';
import 'package:aasyou/utils/store_name_display.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

// Client, 2 Dec 2026: "BRD SUPER MART" looked right on Nearby Stores but
// "Satyam Telecom" did not. Store names render in capitals everywhere a
// customer sees one; the data itself keeps the seller's spelling.
void main() {
  group('toStoreDisplayName', () {
    test('mixed case becomes capitals', () {
      expect('Satyam Telecom'.toStoreDisplayName(), 'SATYAM TELECOM');
      expect('new test'.toStoreDisplayName(), 'NEW TEST');
    });

    test('a name already in capitals is unchanged', () {
      expect('BRD SUPER MART'.toStoreDisplayName(), 'BRD SUPER MART');
    });

    test('digits, symbols and scripts without case are left alone', () {
      expect('Shree Ganesh & Sons 2'.toStoreDisplayName(), 'SHREE GANESH & SONS 2');
      expect('श्री किराना'.toStoreDisplayName(), 'श्री किराना');
      expect(''.toStoreDisplayName(), '');
    });

    test('a missing name still falls back to the caller\'s default', () {
      const String? missing = null;
      expect(missing?.toStoreDisplayName() ?? 'Unknown Store', 'Unknown Store');
    });

    test('the source string is not modified', () {
      const name = 'Satyam Telecom';
      name.toStoreDisplayName();
      expect(name, 'Satyam Telecom');
    });
  });

  testWidgets('product page "Sold by" shows the store name in capitals',
      (tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SellerStoreNameCard(
              storeName: 'Satyam Telecom',
              storeSlug: 'satyam-telecom',
              sellerName: 'Satyam',
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('SATYAM TELECOM'), findsOneWidget);
    expect(find.text('Satyam Telecom'), findsNothing);
    // The widget still carries the seller's spelling for routing.
    final card =
        tester.widget<SellerStoreNameCard>(find.byType(SellerStoreNameCard));
    expect(card.storeName, 'Satyam Telecom');
  });
}
