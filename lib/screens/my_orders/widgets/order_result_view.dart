import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/my_orders/model/order_labels.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// Body of the "Order placed" and "Order delivered" pages: a big green tick, the title, the order number,
/// the delivery address card and the optional actions (Track order / Continue shopping).
class OrderResultView extends StatelessWidget {
  const OrderResultView({
    super.key,
    required this.title,
    required this.address,
    required this.addressType,
    this.orderNumber,
    this.primaryLabel,
    this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
  });

  final String title;
  final String address;
  final String addressType;

  /// "Order #30512"; hidden when null.
  final String? orderNumber;
  final String? primaryLabel;
  final VoidCallback? onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ds = context.ds;

    return Column(
      children: [
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(DsSpace.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(color: ds.successSoft, shape: BoxShape.circle),
                      alignment: Alignment.center,
                      child: Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(color: ds.successFill, shape: BoxShape.circle),
                        child: const Icon(Icons.check_rounded, size: 52, color: Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(height: DsSpace.xl),
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: ds.textStrong),
                    ),
                  ),
                  if (orderNumber != null) ...[
                    const SizedBox(height: DsSpace.xs),
                    Text(orderNumber!, style: DsText.subtitle(ds).copyWith(fontSize: 14)),
                  ],
                  const SizedBox(height: DsSpace.xl),
                  DsCard(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(color: ds.brandSoft, shape: BoxShape.circle),
                          child: Icon(TablerIcons.map_pin, size: 20, color: ds.brandText),
                        ),
                        const SizedBox(width: DsSpace.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.ordDeliveryToType(orderAddressTypeLabel(l10n, addressType)),
                                style: DsText.label(ds),
                              ),
                              const SizedBox(height: DsSpace.xs),
                              Text(address, style: DsText.body(ds)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (primaryLabel != null || secondaryLabel != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.sm, DsSpace.lg, DsSpace.lg),
            child: Column(
              children: [
                if (primaryLabel != null) DsButton(label: primaryLabel!, onPressed: onPrimary),
                if (primaryLabel != null && secondaryLabel != null) const SizedBox(height: DsSpace.sm),
                if (secondaryLabel != null)
                  DsButton(label: secondaryLabel!, variant: DsButtonVariant.outline, onPressed: onSecondary),
              ],
            ),
          ),
      ],
    );
  }
}
