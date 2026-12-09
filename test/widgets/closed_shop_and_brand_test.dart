import 'package:aasyou/config/theme.dart';
import 'package:aasyou/utils/widgets/custom_brands_card.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.lightTheme,
    home: Scaffold(body: Center(child: child)),
  ));
  await tester.pump();
}

void main() {
  // #216 (client, 9 Dec 2026: "close hone par dark ho jata hai"): a closed shop's picture was drawn at
  // 55% opacity. It now stays in full colour; the Closed pill says it is closed.
  for (final layout in DsStoreCardLayout.values) {
    testWidgets('a closed shop is not dimmed ($layout)', (tester) async {
      await _pump(
        tester,
        SizedBox(
          width: 320,
          child: DsStoreCard(
            image: Container(key: const ValueKey('shop-picture'), color: Colors.red),
            name: 'BRD SUPER MART',
            isOpen: false,
            layout: layout,
          ),
        ),
      );

      final dimmers = find.ancestor(of: find.byKey(const ValueKey('shop-picture')), matching: find.byType(Opacity));
      for (final e in dimmers.evaluate()) {
        expect((e.widget as Opacity).opacity, 1.0);
      }
    });
  }

  // #221 (client, 9 Dec 2026): brands without a logo came back as the server's grey "LOGO" picture.
  testWidgets('a brand with only the stock picture shows its name', (tester) async {
    await _pump(
      tester,
      const CustomBrandsCard(
        brandName: 'Anjali',
        brandImage: 'https://seller.aasyou.com/assets/images/brand-placeholder.png',
      ),
    );

    expect(find.text('Anjali'), findsOneWidget);
  });

  // #224: filter sheet / brands page / brand header use the same rule.
  test('the stock brand picture is recognised as no logo', () {
    expect(isServerPlaceholderImage('https://seller.aasyou.com/assets/images/brand-placeholder.png'), isTrue);
    expect(isServerPlaceholderImage('https://seller.aasyou.com/storage/485/brand_2_logo.png'), isFalse);
  });

  testWidgets('a brand with its own logo shows the logo, not the name', (tester) async {
    await _pump(
      tester,
      const CustomBrandsCard(
        brandName: 'Apple',
        brandImage: 'https://seller.aasyou.com/storage/485/brand_2_logo.png',
      ),
    );

    expect(find.text('Apple'), findsNothing);
  });
}
