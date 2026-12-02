import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/my_orders/model/order_status.dart';
import 'package:aasyou/widgets/ds/ds.dart';

class OrderCancelTile extends StatelessWidget {
  final OrderStatus status;
  final VoidCallback onCancelTap;
  final bool allowCancelInTransit;

  /// False when no item of the order can be cancelled by the customer (product not cancellable, or its
  /// cancel window has closed): the row then says so under its label. Tapping still opens the list, which
  /// gives the reason per item.
  final bool canCancelAnyItem;

  const OrderCancelTile({
    super.key,
    required this.status,
    required this.onCancelTap,
    this.allowCancelInTransit = false,
    this.canCancelAnyItem = true,
  });

  bool get _isVisible {
    if (status.allowsCancel) return true;
    if (allowCancelInTransit && status.isInTransit) return true;
    return false;
  }

  @override
  Widget build(BuildContext context) {
    if (!_isVisible) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    final ds = context.ds;
    final isLtr = Directionality.of(context) == TextDirection.ltr;

    return DsCard(
      padding: EdgeInsets.zero,
      onTap: onCancelTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: DsSize.tapTarget + DsSpace.sm),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: DsSpace.lg),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: ds.errorSoft, shape: BoxShape.circle),
                child: Icon(TablerIcons.circle_x, size: 20, color: ds.error),
              ),
              const SizedBox(width: DsSpace.md),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: DsSpace.sm),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n?.actionCancelOrder ?? 'Cancel order',
                        style: DsText.label(ds).copyWith(color: ds.error),
                      ),
                      if (!canCancelAnyItem) ...[
                        const SizedBox(height: 2),
                        Text(
                          l10n?.ordCancelNotAllowedNote ?? "Items in this order can't be cancelled now",
                          style: DsText.caption(ds),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Icon(
                isLtr ? TablerIcons.chevron_right : TablerIcons.chevron_left,
                size: 20,
                color: ds.error,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
