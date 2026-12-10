import 'package:flutter/material.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/my_orders/model/order_detail_model.dart';
import 'package:aasyou/screens/my_orders/widgets/order_items_card.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// Every item of an order in a draggable sheet ("View N more items").
Future<void> showOrderItemsBottomSheet({
  required BuildContext context,
  required List<OrderItems> items,
}) {
  return showDsSheet<void>(
    context,
    builder: (_) => _OrderItemsBottomSheetContent(items: items),
  );
}

class _OrderItemsBottomSheetContent extends StatelessWidget {
  final List<OrderItems> items;
  const _OrderItemsBottomSheetContent({required this.items});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return DsSheet(
          expand: true,
          showClose: true,
          title: l10n?.itemsCount(items.length) ?? '${items.length} items',
          padding: EdgeInsets.zero,
          child: Container(
            color: context.ds.bg,
            child: SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.md, DsSpace.lg, DsSpace.xxl),
              child: OrderItemsCard(
                items: items,
                totalItems: items.length.toString(),
              ),
            ),
          ),
        );
      },
    );
  }
}
