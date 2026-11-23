import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/product_detail_page/model/product_detail_model.dart';
import 'package:aasyou/screens/product_detail_page/widgets/product_variant_selector.dart';
import 'package:aasyou/utils/widgets/custom_image_container.dart';

/// Client, 23 Nov: production product #60 "Green pot" has one option, "Type"
/// (Type_1 / Type_2), and each variant has its own photo, yet the page showed
/// plain text chips because only colour-named options got photo cards.
void main() {
  ProductVariants v(int id, Map<String, dynamic> attrs, String image) =>
      ProductVariants(
        id: id,
        title: attrs.values.join(' / '),
        price: 280,
        specialPrice: 160,
        stock: 5,
        image: image,
        attributes: attrs,
      );

  Future<void> pump(WidgetTester tester, ProductVariantSelector sel) async {
    await tester.pumpWidget(ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: sel),
      ),
    ));
    await tester.pump();
  }

  testWidgets('a product whose only option is "Type" shows variant photos',
      (tester) async {
    final variants = [
      v(175, {'type': 'Type_1'}, 'https://example.com/t1.jpg'),
      v(176, {'type': 'Type_2'}, 'https://example.com/t2.jpg'),
    ];
    final sel = ProductVariantSelector(
      label: 'Type',
      attributeSlug: 'type',
      variantType: 'text',
      selectedValue: null,
      onSelected: (_) {},
      productAttributes: [
        SwatchValues(value: 'Type_1'),
        SwatchValues(value: 'Type_2'),
      ],
      variants: variants,
    );
    expect(sel.isOnlyAxis, isTrue);
    await pump(tester, sel);
    expect(find.byType(CustomImageContainer), findsNWidgets(2));
  });

  testWidgets('Storage on a colour+storage product stays text chips',
      (tester) async {
    final variants = [
      v(1, {'color': 'Red', 'storage': '128GB'}, 'https://example.com/r.jpg'),
      v(2, {'color': 'Red', 'storage': '256GB'}, 'https://example.com/r.jpg'),
    ];
    final sel = ProductVariantSelector(
      label: 'Storage',
      attributeSlug: 'storage',
      variantType: 'text',
      selectedValue: null,
      onSelected: (_) {},
      productAttributes: [
        SwatchValues(value: '128GB'),
        SwatchValues(value: '256GB'),
      ],
      variants: variants,
    );
    expect(sel.isOnlyAxis, isFalse);
    await pump(tester, sel);
    expect(find.byType(CustomImageContainer), findsNothing);
  });
}
