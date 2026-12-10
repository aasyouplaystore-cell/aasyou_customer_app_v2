import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/product_detail_page/model/product_detail_model.dart';
import 'package:aasyou/screens/product_detail_page/widgets/product_description_section.dart';

/// #237 (client, 10 Dec 2026): the weight / length / breadth / height a seller
/// fills on Add product were never shown on the customer product page.
void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  test('server decimals survive parsing (15.24 cm was cut to 15)', () {
    final v = ProductVariants.fromJson(const {
      'id': 1, 'title': 'Type_1', 'weight': 2, 'height': 15.24,
      'length': '300', 'breadth': 1,
    });
    expect(v.weight, 2);
    expect(v.height, 15.24);
    expect(v.length, 300);
  });

  test('weight in kg and size as L × B × H in cm', () {
    final v = ProductVariants(
        id: 1, title: 'T', weight: 2, length: 300, breadth: 1, height: 15.24);
    final specs = ProductDescriptionSection.measureSpecs(v, l10n);
    expect(specs.map((e) => '${e.key}=${e.value}'), [
      'Weight=2 kg',
      'Size (L × B × H)=300 × 1 × 15.24 cm',
    ]);
  });

  test('no rows when the seller left them empty', () {
    final v = ProductVariants(id: 1, title: 'T');
    expect(ProductDescriptionSection.measureSpecs(v, l10n), isEmpty);
    expect(ProductDescriptionSection.measureSpecs(null, l10n), isEmpty);
  });

  test('trailing zeros trimmed', () {
    expect(ProductDescriptionSection.formatMeasure(10), '10');
    expect(ProductDescriptionSection.formatMeasure(0.5), '0.5');
    expect(ProductDescriptionSection.formatMeasure(15.2), '15.2');
  });

  test('#241: server placeholder 1 / 1 / 1 / 1 (field left empty) shows nothing', () {
    final v = ProductVariants(id: 1, title: 'Samosa', weight: 1, length: 1, breadth: 1, height: 1);
    expect(ProductDescriptionSection.measureSpecs(v, l10n), isEmpty);
  });

  test('#241: a real weight with placeholder size shows only the weight', () {
    final v = ProductVariants(id: 1, title: 'Atta', weight: 5, length: 1, breadth: 1, height: 1);
    expect(ProductDescriptionSection.measureSpecs(v, l10n).map((e) => e.value), ['5 kg']);
  });
}
