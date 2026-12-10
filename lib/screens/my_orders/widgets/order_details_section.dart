import 'package:flutter/material.dart';
import 'package:aasyou/config/helper.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// Order id, payment and placed-on rows of the tracking page.
class OrderDetailsSection extends StatelessWidget {
  final String orderId;
  final String payment;
  final String orderPlaced;
  final String placedAt;

  const OrderDetailsSection({
    super.key,
    required this.orderId,
    required this.payment,
    required this.orderPlaced,
    required this.placedAt,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ds = context.ds;
    final parsed = DateTime.tryParse(placedAt);
    final placedText = parsed == null ? placedAt : formatDateTime(parsed);

    return DsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(header: true, child: Text(l10n.orderDetails, style: DsText.cardTitle(ds))),
          const SizedBox(height: DsSpace.xs),
          _row(context, l10n.orderId, orderId),
          _row(context, l10n.payment, payment),
          _row(context, l10n.orderPlaced, placedText),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, String label, String value) {
    final ds = context.ds;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: DsSpace.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: DsText.subtitle(ds)),
          const SizedBox(width: DsSpace.md),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: ds.textStrong),
            ),
          ),
        ],
      ),
    );
  }
}
