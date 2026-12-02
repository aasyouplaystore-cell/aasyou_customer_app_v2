import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/widgets/ds/ds.dart';

import '../model/delivery_tracking_model.dart';

/// Order summary of the tracking page: order id, a picture strip of the items and a link to the order
/// detail.
class OrderSummaryWidget extends StatelessWidget {
  final TrackedOrder orderData;
  const OrderSummaryWidget({
    super.key,
    required this.orderData,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ds = context.ds;
    const maxVisibleImages = 4;
    final products = orderData.items;
    final totalItems = products.length;
    final showMoreCard = totalItems > maxVisibleImages;
    final visibleCount = showMoreCard ? maxVisibleImages - 1 : totalItems;

    return DsCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.lg, DsSpace.lg, DsSpace.md),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(header: true, child: Text(l10n.orderSummary, style: DsText.cardTitle(ds))),
                      const SizedBox(height: 2),
                      Text('${l10n.orderId}: ${orderData.id}', style: DsText.subtitle(ds)),
                    ],
                  ),
                ),
                if (totalItems > 0) Text(l10n.itemsCount(totalItems), style: DsText.caption(ds)),
              ],
            ),
          ),
          if (totalItems > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(DsSpace.lg, 0, DsSpace.lg, DsSpace.lg),
              child: Row(
                children: [
                  for (var i = 0; i < visibleCount; i++) ...[
                    if (i > 0) const SizedBox(width: DsSpace.sm),
                    DsNetImage(
                      path: products[i].product?.image,
                      fallbackText: products[i].product?.name ?? products[i].title ?? '?',
                      width: 64,
                      height: 64,
                      padding: const EdgeInsets.all(6),
                      memCacheWidth: 180,
                    ),
                  ],
                  if (showMoreCard) ...[
                    const SizedBox(width: DsSpace.sm),
                    Container(
                      width: 64,
                      height: 64,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: ds.brandSoft, borderRadius: DsRadius.tileAll),
                      child: Text(
                        '+${totalItems - visibleCount}',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: ds.onBrandSoft),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          Divider(height: 1, color: ds.divider),
          InkWell(
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(DsRadius.card)),
            onTap: () {
              GoRouter.of(context).push(
                AppRoutes.orderDetail,
                extra: {'order-slug': orderData.slug},
              );
            },
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: DsSize.tapTarget),
              alignment: Alignment.center,
              child: Text(l10n.viewOrderDetails, textAlign: TextAlign.center, style: DsText.link(ds)),
            ),
          ),
        ],
      ),
    );
  }
}
