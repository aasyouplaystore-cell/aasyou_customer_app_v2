import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/my_orders/model/order_status.dart';
import 'package:aasyou/screens/my_orders/model/order_status_tone.dart';
import 'package:aasyou/utils/store_name_display.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// One order in My Orders: shops (CAPS), status pill, picture strip, what is in it, total and the one
/// action that fits ("Rate order" once delivered, "Track your order" while a rider is on it).
class OrderDeliveryCard extends StatelessWidget {
  final String status;

  /// Localised text for [status]; [status] itself stays the raw English
  /// label because the pill colour is picked from it.
  final String? statusLabel;
  final String dateTime;
  final List<String> productImages;
  final VoidCallback onRateOrder;
  final VoidCallback onTrackOrder;
  final bool isDelivered;
  final bool isDeliveryBoyAssigned;
  final String orderSlug;
  final String orderId;

  /// Names of the shops the order is from (shown in CAPS).
  final List<String> shops;

  /// Item names, in order, for the "Milk + 2 more" line.
  final List<String> itemTitles;

  /// Amount to pay with the currency symbol ("₹284.00"); hidden when null.
  final String? total;

  /// Opens the order (the whole card is one button).
  final VoidCallback? onTap;

  /// The order shown in the detail pane (landscape tablet): tinted with the brand's soft colour.
  final bool selected;

  const OrderDeliveryCard({
    super.key,
    required this.status,
    this.statusLabel,
    required this.dateTime,
    required this.productImages,
    required this.onRateOrder,
    required this.onTrackOrder,
    required this.isDelivered,
    required this.isDeliveryBoyAssigned,
    required this.orderSlug,
    required this.orderId,
    this.shops = const [],
    this.itemTitles = const [],
    this.total,
    this.onTap,
    this.selected = false,
  });

  static const int _maxThumbs = 4;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ds = context.ds;
    // [status] is the humanised label ("Out for delivery"); the enum parses the code form.
    final orderStatus = OrderStatusX.fromString(status.trim().toLowerCase().replaceAll(' ', '_'));
    final pillLabel = statusLabel ?? status;
    final shopLine = _shopLine();
    final itemsLine = _itemsLine(l10n);
    final hasAction = isDelivered || isDeliveryBoyAssigned;

    return DsCard(
      margin: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.xs, DsSpace.lg, DsSpace.sm),
      onTap: onTap,
      color: selected ? ds.brandSoft : null,
      semanticLabel: '${l10n?.ordRdOrderNo(orderId) ?? 'Order #$orderId'}, $pillLabel',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (shopLine.isNotEmpty) ...[
            Text(shopLine, maxLines: 1, overflow: TextOverflow.ellipsis, style: DsText.cardTitle(ds)),
            const SizedBox(height: DsSpace.xs),
          ],
          Row(
            children: [
              Expanded(
                child: Text(
                  '${l10n?.ordRdOrderNo(orderId) ?? 'Order #$orderId'} · $dateTime',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DsText.caption(ds),
                ),
              ),
              const SizedBox(width: DsSpace.sm),
              DsStatusPill(label: pillLabel, tone: orderStatus.tone, icon: orderStatus.icon),
            ],
          ),
          if (productImages.isNotEmpty) ...[
            const SizedBox(height: DsSpace.md),
            _ThumbStrip(images: productImages, titles: itemTitles, max: _maxThumbs),
          ],
          if (itemsLine.isNotEmpty) ...[
            const SizedBox(height: DsSpace.sm),
            Text(itemsLine, maxLines: 2, overflow: TextOverflow.ellipsis, style: DsText.body(ds)),
          ],
          if (total != null || hasAction) ...[
            const SizedBox(height: DsSpace.md),
            Divider(height: 1, color: ds.divider),
            const SizedBox(height: DsSpace.md),
            Row(
              children: [
                if (total != null)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n?.ordRdTotalLabel ?? 'Total', style: DsText.caption(ds)),
                        Text(total!, style: DsText.amount(ds)),
                      ],
                    ),
                  )
                else
                  const Spacer(),
                if (isDelivered)
                  DsButton(
                    label: l10n?.rateOrder ?? 'Rate Order',
                    icon: TablerIcons.star,
                    expand: false,
                    onPressed: onRateOrder,
                  )
                else if (isDeliveryBoyAssigned)
                  DsButton(
                    label: l10n?.ordTrackYourOrder ?? 'Track your order',
                    icon: TablerIcons.map_pin,
                    expand: false,
                    onPressed: onTrackOrder,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _shopLine() {
    final names = shops.map((s) => s.trim()).where((s) => s.isNotEmpty).toSet().toList();
    if (names.isEmpty) return '';
    final first = names.first.toStoreDisplayName();
    return names.length > 1 ? '$first +${names.length - 1}' : first;
  }

  String _itemsLine(AppLocalizations? l10n) {
    final titles = itemTitles.map((t) => t.trim()).where((t) => t.isNotEmpty).toList();
    if (titles.isEmpty) return '';
    if (titles.length == 1) return titles.first;
    return l10n?.ordRdAndMore(titles.first, titles.length - 1) ?? '${titles.first} + ${titles.length - 1}';
  }
}

class _ThumbStrip extends StatelessWidget {
  const _ThumbStrip({required this.images, required this.titles, required this.max});

  final List<String> images;
  final List<String> titles;
  final int max;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final shown = images.length > max ? max - 1 : images.length;
    final extra = images.length - shown;
    return Row(
      children: [
        for (var i = 0; i < shown; i++) ...[
          if (i > 0) const SizedBox(width: DsSpace.sm),
          DsNetImage(
            path: images[i],
            fallbackText: i < titles.length ? titles[i] : '?',
            width: 56,
            height: 56,
            padding: const EdgeInsets.all(4),
            memCacheWidth: 160,
          ),
        ],
        if (extra > 0) ...[
          const SizedBox(width: DsSpace.sm),
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: ds.brandSoft, borderRadius: DsRadius.tileAll),
            child: Text('+$extra', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: ds.onBrandSoft)),
          ),
        ],
      ],
    );
  }
}
