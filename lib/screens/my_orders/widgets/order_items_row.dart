import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:aasyou/config/helper.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/my_orders/model/order_detail_model.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// One item of an order: picture, name, "variant · Qty", extras (OTP chip, return status) and the price.
class OrderItemsRow extends StatelessWidget {
  final OrderItems item;
  final VoidCallback? onTap;

  const OrderItemsRow({
    super.key,
    required this.item,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ds = context.ds;
    final hasOtp = item.product?.requiresOtp == 1;
    final hasAttachments = item.attachments.where((u) => u.trim().isNotEmpty).isNotEmpty;
    final status = getItemStatus(item);
    final hasStatus = status.message != null;
    final mrp = _mrpAmount();
    final subtotalAmount = _subtotalAmount();
    final showStrike = mrp > subtotalAmount && mrp > 0;
    final subline = _buildSubline(l10n);
    final name = item.product?.name ?? item.title ?? '';
    final showOtpChip = hasOtp &&
        item.status != 'delivered' &&
        item.status != 'returned' &&
        item.status != 'cancelled' &&
        item.status != 'refunded';

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: DsSpace.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DsNetImage(
              path: item.product?.image,
              fallbackText: name,
              width: 56,
              height: 56,
              padding: const EdgeInsets.all(4),
              memCacheWidth: 160,
            ),
            const SizedBox(width: DsSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Flexible(
                        child: Text(
                          name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            height: 1.3,
                            color: ds.textStrong,
                          ),
                        ),
                      ),
                      if (hasAttachments) ...[
                        const SizedBox(width: DsSpace.xs),
                        Icon(TablerIcons.paperclip, size: 14, color: ds.textMuted),
                      ],
                    ],
                  ),
                  if (subline.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(subline, maxLines: 2, overflow: TextOverflow.ellipsis, style: DsText.caption(ds)),
                  ],
                  if (showOtpChip) ...[
                    const SizedBox(height: DsSpace.xs + 2),
                    DsStatusPill(label: l10n?.otpChip ?? 'OTP', tone: DsTone.warning),
                  ],
                  if (hasStatus) ...[
                    const SizedBox(height: DsSpace.xs + 2),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(status.icon, size: 16, color: status.color),
                        const SizedBox(width: DsSpace.xs + 2),
                        Expanded(
                          child: Text(
                            status.message!,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              height: 1.3,
                              color: ds.text,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: DsSpace.sm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (showStrike)
                  Text(
                    '${AppHelpers.currency}${mrp.toStringAsFixed(0)}',
                    style: DsText.caption(ds).copyWith(decoration: TextDecoration.lineThrough),
                  ),
                Text(
                  '${AppHelpers.currency}${subtotalAmount.toStringAsFixed(0)}',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: ds.textStrong),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _buildSubline(AppLocalizations? l10n) {
    final variant = item.variant?.title ?? item.variantTitle;
    final addons = item.addons
        .map((a) => a.item?.title ?? '')
        .where((t) => t.trim().isNotEmpty)
        .join(', ');
    final qty = item.quantity ?? 1;
    final qtyLabel = l10n?.qtyShort(qty) ?? 'Qty $qty';

    final parts = <String>[];
    if (variant != null && variant.trim().isNotEmpty) parts.add(variant);
    if (addons.isNotEmpty) parts.add(addons);
    parts.add(qtyLabel);
    return parts.join(' · ');
  }

  double _subtotalAmount() {
    final raw = item.subtotal;
    if (raw == null) return 0;
    return double.tryParse(raw) ?? 0;
  }

  double _mrpAmount() {
    final priceRaw = item.price;
    final qty = item.quantity ?? 1;
    if (priceRaw == null) return 0;
    final unit = double.tryParse(priceRaw) ?? 0;
    return unit * qty;
  }
}
