import 'package:flutter/material.dart';
import 'package:aasyou/widgets/ds/ds.dart';

import '../../../l10n/app_localizations.dart';

/// "Self pickup only" chip for a shop that does not deliver (#94).
class PickupOnlyTag extends StatelessWidget {
  const PickupOnlyTag({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ds = context.ds;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: ds.brandSoft,
        borderRadius: DsRadius.pillAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.storefront_outlined, size: 13, color: ds.onBrandSoft),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              l10n?.selfPickupOnlyTag ?? 'Self pickup only',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: ds.onBrandSoft,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
