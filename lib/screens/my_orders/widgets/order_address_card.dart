import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// "Delivery address" / "Delivered to" card: location tile, label, HOME / WORK chip and the address.
class OrderAddressCard extends StatelessWidget {
  final String label;
  final String address;
  final String? addressType;

  const OrderAddressCard({
    super.key,
    required this.label,
    required this.address,
    this.addressType,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ds = context.ds;
    final chip = _addressTypeLabel(l10n);

    return DsCard(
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
                Row(
                  children: [
                    Flexible(child: Text(label, style: DsText.label(ds))),
                    if (chip != null) ...[
                      const SizedBox(width: DsSpace.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: DsSpace.sm, vertical: 2),
                        decoration: BoxDecoration(color: ds.surfaceMuted, borderRadius: DsRadius.pillAll),
                        child: Text(
                          chip,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.3,
                            color: ds.text,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: DsSpace.xs),
                Text(address, style: DsText.body(ds)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String? _addressTypeLabel(AppLocalizations? l10n) {
    final type = addressType?.toLowerCase().trim();
    if (type == null || type.isEmpty) return null;
    switch (type) {
      case 'home':
        return l10n?.addressTypeHome ?? 'HOME';
      case 'work':
      case 'office':
        return l10n?.addressTypeWork ?? 'WORK';
      default:
        return l10n?.addressTypeOther ?? type.toUpperCase();
    }
  }
}
