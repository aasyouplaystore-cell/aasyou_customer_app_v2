import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// Shown on the tracking page until a delivery partner has been assigned.
class DeliveryPartnerNotAssigned extends StatelessWidget {
  const DeliveryPartnerNotAssigned({super.key});

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return DsCard(
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: ds.surfaceMuted, shape: BoxShape.circle),
            child: Icon(TablerIcons.user, size: 26, color: ds.textMuted),
          ),
          const SizedBox(width: DsSpace.md),
          Expanded(
            child: Text(
              AppLocalizations.of(context)!.ordDeliveryPartnerWillBeAssigned,
              style: DsText.label(ds),
            ),
          ),
        ],
      ),
    );
  }
}
