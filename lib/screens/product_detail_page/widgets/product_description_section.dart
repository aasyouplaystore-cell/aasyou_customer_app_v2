import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:aasyou/config/helper.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/product_detail_page/model/product_detail_model.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// Expandable "View product details" section: a label / value table, then the seller's descriptions.
class ProductDescriptionSection extends StatelessWidget {
  final ProductData product;

  const ProductDescriptionSection({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ds = context.ds;
    final htmlStyle = {
      'body': Style(
        margin: Margins.zero,
        padding: HtmlPaddings.zero,
        color: ds.text,
        fontSize: FontSize(14),
        lineHeight: const LineHeight(1.5),
      ),
    };
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        expansionAnimationStyle: const AnimationStyle(
          duration: Duration(milliseconds: 350),
          curve: Curves.easeInOutCubic,
          reverseDuration: Duration(milliseconds: 250),
        ),
        title: Text(l10n.viewProductDetails, style: DsText.cardTitle(ds)),
        collapsedIconColor: ds.textStrong,
        iconColor: ds.textStrong,
        initiallyExpanded: false,
        tilePadding: EdgeInsets.zero,
        childrenPadding: EdgeInsets.zero,
        shape: const Border(),
        collapsedShape: const Border(),
        children: [
          Divider(height: 1, color: ds.divider),
          const SizedBox(height: DsSpace.sm),
          Column(children: _buildSpecTableRows(context, product, l10n)),
          const SizedBox(height: DsSpace.sm),
          Html(data: product.shortDescription, shrinkWrap: true, style: htmlStyle),
          Html(data: product.description, shrinkWrap: true, style: htmlStyle),
          const SizedBox(height: DsSpace.sm),
        ],
      ),
    );
  }

  List<Widget> _buildSpecTableRows(
    BuildContext context,
    ProductData product,
    AppLocalizations l10n,
  ) {
    final ds = context.ds;

    final List<MapEntry<String, String>> specs = [];

    if (product.brand.isNotEmpty) {
      specs.add(MapEntry(l10n.brand, product.brandName));
    }
    if (product.category.isNotEmpty) {
      specs.add(MapEntry(l10n.category, product.categoryName));
    }
    specs.add(MapEntry(
      l10n.packOf,
      l10n.shopUnitCount(product.quantityStepSize),
    ));

    if (product.madeIn.isNotEmpty) {
      specs.add(MapEntry(l10n.madeIn, product.madeIn));
    }
    if (product.indicator.isNotEmpty) {
      specs.add(MapEntry(
        l10n.indicator,
        removeUnderscores(capitalizeFirstLetter(product.indicator)),
      ));
    }

    // Guarantee & Warranty
    final guarantee = product.guaranteePeriod.toString();
    if (guarantee.isNotEmpty && guarantee != '0') {
      specs.add(MapEntry(l10n.guaranteePeriod, guarantee));
    }

    final warranty = product.warrantyPeriod.toString();
    if (warranty.isNotEmpty && warranty != '0') {
      specs.add(MapEntry(l10n.warrantyPeriod, warranty));
    }

    // Returnable
    final isReturnable = product.isReturnable;
    specs.add(MapEntry(
      l10n.returnable,
      isReturnable ? l10n.yes : l10n.na,
    ));

    // All custom fields
    for (final field in product.customFields) {
      final valueStr = field.value?.toString().trim() ?? '';
      if (valueStr.isNotEmpty) {
        specs.add(MapEntry(field.key, valueStr));
      }
    }

    if (specs.isEmpty) {
      return [const SizedBox.shrink()];
    }

    // Label / value rows with hairline dividers.
    return List.generate(specs.length, (index) {
      final entry = specs[index];
      final isLast = index == specs.length - 1;

      return Container(
        padding: const EdgeInsets.symmetric(vertical: DsSpace.md - 2),
        decoration: BoxDecoration(
          border: isLast ? null : Border(bottom: BorderSide(color: ds.divider)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 128,
              child: Text(
                entry.key,
                style: TextStyle(fontSize: 13, color: ds.textMuted, height: 1.4),
              ),
            ),
            const SizedBox(width: DsSpace.md),
            Expanded(
              child: Text(
                entry.value,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: ds.textStrong,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}
