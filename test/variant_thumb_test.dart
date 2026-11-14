import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aasyou/screens/product_detail_page/model/product_detail_model.dart';
import 'package:aasyou/utils/widgets/bottom_variant_selector_with_addons.dart';

/// Client report (WhatsApp, 2026-11-14): "Photo nhi aa rhi hai" on the variant
/// list of Note 60 Pro. Each row showed a hard-coded green "veg" mark and no
/// picture, although every variant carries its own image.
void main() {
  ProductVariants variant(String image) => ProductVariants(
        id: 1,
        title: 'Mocha Brown-8GB/128GB',
        price: 12000,
        specialPrice: 9000,
        stock: 5,
        attributes: const {},
        image: image,
      );

  group('variantThumbPath', () {
    test('uses the variant photo when it has one', () {
      expect(
        variantThumbPath(variant('https://x/variant.png'), 'https://x/main.png'),
        'https://x/variant.png',
      );
    });

    test('falls back to the product photo when the variant has none', () {
      expect(variantThumbPath(variant(''), 'https://x/main.png'),
          'https://x/main.png');
      expect(variantThumbPath(variant('   '), 'https://x/main.png'),
          'https://x/main.png');
    });
  });

  testWidgets('a variant without any photo still gets a placeholder thumb',
      (tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => const MaterialApp(
          home: Scaffold(body: VariantThumb(imagePath: '')),
        ),
      ),
    );
    expect(find.byKey(const ValueKey('variant-thumb')), findsOneWidget);
    expect(find.byIcon(Icons.image_outlined), findsOneWidget);
  });

  test('the variant list no longer prints the hard-coded veg mark', () {
    final src = File('lib/utils/widgets/bottom_variant_selector_with_addons.dart')
        .readAsStringSync();
    expect(src.contains("productIndicator('veg')"), isFalse);
    expect(src.contains('VariantThumb(imagePath: variantThumbPath(variant, mainImage))'),
        isTrue);
  });
}
