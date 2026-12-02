import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// "Order delivered - thank you" card shown on the tracking page once the order is done.
class DeliverySuccessCard extends StatelessWidget {
  const DeliverySuccessCard({super.key});

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return DsCard(
      color: ds.successSoft,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: ds.successFill, shape: BoxShape.circle),
            child: const Icon(TablerIcons.check, color: Colors.white, size: 26),
          ),
          const SizedBox(width: DsSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.orderDelivered,
                  style: DsText.cardTitle(ds).copyWith(color: ds.success),
                ),
                const SizedBox(height: 2),
                Text(
                  AppLocalizations.of(context)!.ordDeliveredThankYou,
                  style: DsText.subtitle(ds).copyWith(color: ds.text),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
