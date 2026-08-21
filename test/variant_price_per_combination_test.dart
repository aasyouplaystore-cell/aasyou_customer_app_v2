import 'package:flutter_test/flutter_test.dart';

import 'package:aasyou/screens/product_detail_page/model/product_detail_model.dart';
import 'package:aasyou/screens/product_detail_page/widgets/product_variant_selector.dart';

/// A price belongs to a full COMBINATION, not to one attribute value.
///
/// Live data from production product #43 "Note 60 Pro": 5 colours x 2 storages.
/// Matching a chip on its own axis returns whichever variant sits first in the
/// list, so every Storage chip showed Mocha Brown's price — the customer read
/// "8GB/128GB Rs.9000" while the header (which does match the full
/// combination) said Rs.6000 for the Solar Orange they had selected.
void main() {
  ProductVariants v({
    required int id,
    required String colour,
    required String storage,
    required double price,
    required double special,
  }) =>
      ProductVariants(
        id: id,
        title: '$colour / $storage',
        price: price,
        specialPrice: special,
        stock: 55,
        attributes: {'color': colour, 'storage': storage},
      );

  // Exactly the production rows.
  final variants = <ProductVariants>[
    v(id: 73, colour: 'Mocha Brown', storage: '8GB/128GB', price: 12000, special: 9000),
    v(id: 74, colour: 'Mocha Brown', storage: '8GB/256GB', price: 11000, special: 10000),
    v(id: 75, colour: 'Frost Silver', storage: '8GB/128GB', price: 13000, special: 9000),
    v(id: 76, colour: 'Frost Silver', storage: '8GB/256GB', price: 14000, special: 8000),
    v(id: 77, colour: 'Solar Orange', storage: '8GB/128GB', price: 6000, special: 6000),
    v(id: 78, colour: 'Solar Orange', storage: '8GB/256GB', price: 6000, special: 6000),
  ];

  ProductVariantSelector storageSelector(Map<String, String> selected) =>
      ProductVariantSelector(
        label: 'Storage',
        attributeSlug: 'storage',
        variantType: 'text',
        selectedValue: null,
        onSelected: (_) {},
        productAttributes: const [],
        variants: variants,
        selectedBySlug: selected,
      );

  SwatchValues swatch(String value) => SwatchValues(value: value);

  test('storage options price the SELECTED colour, not the first one', () {
    final sel = storageSelector({'color': 'Solar Orange'});

    expect(sel.variantForSwatch(swatch('8GB/128GB'))?.id, 77);
    expect(sel.variantForSwatch(swatch('8GB/256GB'))?.id, 78);
  });

  test('switching colour re-prices every storage option', () {
    final orange = storageSelector({'color': 'Solar Orange'});
    final silver = storageSelector({'color': 'Frost Silver'});

    expect(orange.variantForSwatch(swatch('8GB/256GB'))?.specialPrice, 6000);
    expect(silver.variantForSwatch(swatch('8GB/256GB'))?.specialPrice, 8000);
  });

  test('colour options price the SELECTED storage', () {
    final colourSelector = ProductVariantSelector(
      label: 'Color',
      attributeSlug: 'color',
      variantType: 'color',
      selectedValue: null,
      onSelected: (_) {},
      productAttributes: const [],
      variants: variants,
      selectedBySlug: const {'storage': '8GB/256GB'},
    );

    // Frost Silver at 256GB is 8000, not the 9000 its 128GB row carries.
    expect(colourSelector.variantForSwatch(swatch('Frost Silver'))?.id, 76);
    expect(colourSelector.variantForSwatch(swatch('Mocha Brown'))?.id, 74);
  });

  test('with nothing picked on the other axis it still resolves', () {
    final sel = storageSelector(const {});
    expect(sel.variantForSwatch(swatch('8GB/128GB')), isNotNull);
  });

  test('an impossible combination falls back instead of showing nothing', () {
    // No such colour in the list — must not blank the chip.
    final sel = storageSelector({'color': 'Not A Real Colour'});
    expect(sel.variantForSwatch(swatch('8GB/128GB')), isNotNull);
  });

  test('an unknown value has no variant', () {
    final sel = storageSelector(const {});
    expect(sel.variantForSwatch(swatch('1TB')), isNull);
  });
}
