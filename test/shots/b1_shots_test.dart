// B1 shots: the add sheets on top of the product page (variant + add-ons sheet, add-on picker, customisations).
//
//   flutter test test/shots/b1_shots_test.dart --dart-define=AASYOU_SHOTS=true --dart-define=AASYOU_SHOTS_TAG=after
//
// Same harness as screens_shots_test.dart (real app, fake network); the sheets are opened through the app's own
// show... functions from the product page's context. The plain page shots (product-details, product-details-full,
// product-details-add, reviews-list, faq-list) are ShotScreen values run by screens_shots_test.dart.
import 'package:aasyou/screens/product_detail_page/model/product_detail_model.dart';
import 'package:aasyou/screens/product_detail_page/view/product_detail_page.dart';
import 'package:aasyou/screens/product_detail_page/widgets/addon_picker_sheet.dart';
import 'package:aasyou/utils/widgets/bottom_variant_selector_with_addons.dart';
import 'package:aasyou/utils/widgets/customisations_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/shot_harness.dart';
import 'fixtures_b1.dart';
import 'fixtures_catalog.dart';
import 'shot_app.dart';

void main() {
  setUpAll(() async {
    if (kShotsEnabled) await ShotWorld.setUp();
  });
  tearDownAll(() async {
    if (kShotsEnabled) await ShotWorld.tearDown();
  });

  Future<void> shoot(
    WidgetTester tester,
    String name,
    Future<void> Function(BuildContext context) open,
  ) async {
    final result = await shootLightAndDark(
      tester,
      name,
      (_) => const ShotApp(screen: ShotScreen.productDetailsAdd),
      before: ShotWorld.beforePump,
      prepare: (tester) async {
        final context = tester.element(find.byType(ProductDetailPage));
        await open(context);
        await settleShot(tester);
      },
    );
    for (final f in result.files) {
      expect(f.lengthSync(), greaterThan(10000), reason: f.path);
    }
  }

  // The page scrolled to its very end: the last section must clear the floating "View cart" bar.
  testWidgets('shot: product-details-end', (tester) async {
    final result = await shootLightAndDark(
      tester,
      'product-details-end',
      (_) => const ShotApp(screen: ShotScreen.productDetails),
      before: ShotWorld.beforePump,
      size: kShotSize,
      prepare: (tester) async {
        for (var i = 0; i < 8; i++) {
          await tester.drag(find.byType(ProductDetailPage), const Offset(0, -900), warnIfMissed: false);
          await settleShot(tester, frames: 3, rounds: 1);
        }
      },
    );
    for (final f in result.files) {
      expect(f.lengthSync(), greaterThan(10000), reason: f.path);
    }
  }, skip: !kShotsEnabled || !shotSelected('product-details-end'), timeout: const Timeout(Duration(minutes: 4)));

  testWidgets('shot: variant-sheet', (tester) async {
    await shoot(tester, 'variant-sheet', (context) async {
      final product = ProductData.fromJson(b1CafeNoodlesJson());
      showVariantBottomSheetWithAddons(
        variantsList: product.variants,
        productData: product,
        productImage: product.mainImage,
        quantityStepSize: product.quantityStepSize,
        context: context,
      );
    });
  }, skip: !kShotsEnabled || !shotSelected('variant-sheet'), timeout: const Timeout(Duration(minutes: 4)));

  testWidgets('shot: addon-sheet', (tester) async {
    await shoot(tester, 'addon-sheet', (context) async {
      final product = ProductData.fromJson(b1CafeNoodlesJson());
      showAddonPickerSheet(context: context, product: product, selectedVariant: product.variants.first);
    });
  }, skip: !kShotsEnabled || !shotSelected('addon-sheet'), timeout: const Timeout(Duration(minutes: 4)));

  testWidgets('shot: customisations-sheet', (tester) async {
    await shoot(tester, 'customisations-sheet', (context) async {
      showCustomisationsBottomSheet(
        context: context,
        productId: kAtta.id,
        storeId: kAtta.store.id,
        productName: kAtta.title,
        productSlug: kAtta.slug,
        productImage: 'shots/img/atta.png',
        quantityStepSize: 1,
        minQty: 1,
        totalAllowedQuantity: 10,
        isStoreOpen: true,
        onAddNewCustomisation: () {},
      );
    });
  }, skip: !kShotsEnabled || !shotSelected('customisations-sheet'), timeout: const Timeout(Duration(minutes: 4)));
}
