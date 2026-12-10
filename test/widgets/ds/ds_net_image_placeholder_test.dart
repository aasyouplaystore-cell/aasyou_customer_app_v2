import 'package:aasyou/config/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aasyou/widgets/ds/ds.dart';

/// #208: products without a photo come back from the server as its grey stock picture
/// (assets/images/product-placeholder.jpg). The market listing showed a page of big grey landscapes;
/// the card must draw the name tile instead.
void main() {
  test('recognises the server stock picture, not real photos', () {
    expect(isServerPlaceholderImage('https://seller.aasyou.com/assets/images/product-placeholder.jpg'), isTrue);
    expect(isServerPlaceholderImage('https://seller.aasyou.com/storage/1234/kaju-katli.jpg'), isFalse);
    expect(isServerPlaceholderImage(''), isFalse);
  });

  testWidgets('a product with only the stock picture shows its name tile', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(
          body: SizedBox(
            width: 160,
            height: 160,
            child: DsNetImage(
              path: 'https://seller.aasyou.com/assets/images/product-placeholder.jpg',
              fallbackText: 'Moong Halwa (1 kg)',
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('M'), findsOneWidget);
  });
}
