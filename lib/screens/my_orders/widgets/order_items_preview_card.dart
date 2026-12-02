import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:aasyou/config/helper.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/my_orders/model/order_detail_model.dart';
import 'package:aasyou/screens/my_orders/widgets/order_items_bottom_sheet.dart';
import 'package:aasyou/screens/my_orders/widgets/order_items_row.dart';
import 'package:aasyou/widgets/ds/ds.dart';

const int _kVisibleCount = 5;
const int _kCapThreshold = 7;

/// "N items" card of the order detail: the first five rows, then a "View N more items" row that opens the
/// full list in a sheet.
class OrderItemsPreviewCard extends StatelessWidget {
  final List<OrderItems> items;
  final String? subtotal;

  const OrderItemsPreviewCard({
    super.key,
    required this.items,
    this.subtotal,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ds = context.ds;
    final showCap = items.length >= _kCapThreshold;
    final visible = showCap ? items.take(_kVisibleCount).toList() : items;
    final hidden = showCap ? items.length - _kVisibleCount : 0;

    return DsCard(
      padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.lg, DsSpace.lg, DsSpace.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n?.itemsCount(items.length) ?? '${items.length} items',
                  style: DsText.cardTitle(ds),
                ),
              ),
              if (subtotal != null && subtotal!.isNotEmpty)
                Text(
                  '${l10n?.subtotalLabel ?? 'Subtotal'} ${AppHelpers.currency}$subtotal',
                  style: DsText.caption(ds),
                ),
            ],
          ),
          const SizedBox(height: DsSpace.xs),
          ...List.generate(visible.length, (i) {
            return Container(
              decoration: BoxDecoration(
                border: i == 0 ? null : Border(top: BorderSide(color: ds.divider)),
              ),
              child: OrderItemsRow(
                item: visible[i],
                onTap: () => showOrderItemsBottomSheet(
                  context: context,
                  items: items,
                ),
              ),
            );
          }),
          if (showCap)
            _ViewMoreRow(
              hiddenCount: hidden,
              hiddenItems: items.skip(_kVisibleCount).toList(),
              onTap: () => showOrderItemsBottomSheet(
                context: context,
                items: items,
              ),
            ),
        ],
      ),
    );
  }
}

class _ViewMoreRow extends StatelessWidget {
  final int hiddenCount;
  final List<OrderItems> hiddenItems;
  final VoidCallback onTap;

  const _ViewMoreRow({
    required this.hiddenCount,
    required this.hiddenItems,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ds = context.ds;
    final preview = hiddenItems.take(3).toList();
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: DsSize.tapTarget),
        decoration: BoxDecoration(border: Border(top: BorderSide(color: ds.divider))),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  _StackedThumbs(items: preview),
                  const SizedBox(width: DsSpace.sm),
                  Flexible(
                    child: Text(
                      l10n?.viewMoreItems(hiddenCount) ?? 'View $hiddenCount more items',
                      style: DsText.link(ds),
                    ),
                  ),
                ],
              ),
            ),
            Icon(TablerIcons.chevron_right, size: 18, color: ds.brandText),
          ],
        ),
      ),
    );
  }
}

class _StackedThumbs extends StatelessWidget {
  final List<OrderItems> items;
  const _StackedThumbs({required this.items});

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    if (items.isEmpty) return const SizedBox.shrink();

    const size = 28.0;
    const step = 18.0;
    final stack = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      final name = items[i].product?.name ?? items[i].title ?? '';
      stack.add(Padding(
        padding: EdgeInsetsDirectional.only(start: i * step),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: ds.surface, width: 2),
          ),
          child: DsNetImage(
            path: items[i].product?.image,
            fallbackText: name,
            width: size - 4,
            height: size - 4,
            borderRadius: BorderRadius.circular(6),
            memCacheWidth: 80,
          ),
        ),
      ));
    }
    return SizedBox(
      width: size + (stack.length - 1) * step,
      height: size,
      child: Stack(children: stack),
    );
  }
}
