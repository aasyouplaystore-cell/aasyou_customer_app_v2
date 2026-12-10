import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/screens/delivery_zone_list/model/delivery_zone_model.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import '../../../config/helper.dart';
import '../../../l10n/app_localizations.dart';

class DeliveryZoneCard extends StatelessWidget {
  final DeliveryZoneData zone;

  /// Replaces the default "push the detail route" (landscape tablet: select in the two-pane page).
  final VoidCallback? onTap;

  /// The zone shown in the right pane: a brand outline.
  final bool selected;

  const DeliveryZoneCard({super.key, required this.zone, this.onTap, this.selected = false});

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context);
    final status = zone.status ?? '';
    final isActive = status.toLowerCase() == 'active';

    final card = DsCard(
      margin: const EdgeInsets.only(bottom: DsSpace.md + 2),
      padding: const EdgeInsets.all(DsSpace.lg),
      onTap: onTap ??
          () {
            GoRouter.of(context).push(AppRoutes.deliveryZoneDetail, extra: {'zoneId': zone.id});
          },
      semanticLabel: zone.name,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: pin, name, chevron
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: ds.brandSoft, shape: BoxShape.circle),
                child: Icon(TablerIcons.map_pin_filled, color: ds.onBrandSoft, size: 20),
              ),
              const SizedBox(width: DsSpace.md),
              Expanded(
                child: Text(
                  zone.name ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: DsText.sectionTitle(ds),
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: ds.textMuted),
            ],
          ),
          const SizedBox(height: DsSpace.md),
          Wrap(
            spacing: DsSpace.sm,
            runSpacing: DsSpace.xs,
            children: [
              if (status.isNotEmpty)
                DsStatusPill(
                  label: localizedActiveStatus(status),
                  tone: isActive ? DsTone.success : DsTone.neutral,
                  icon: Icons.circle,
                ),
              if (zone.rushDeliveryEnabled ?? false)
                DsStatusPill(
                  label: l10n?.rush ?? 'Rush',
                  tone: DsTone.warning,
                  icon: Icons.bolt_rounded,
                ),
            ],
          ),
          const SizedBox(height: DsSpace.lg),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _InfoTile(
                    icon: TablerIcons.truck_delivery,
                    label: l10n?.deliveryFee ?? 'Delivery Fee',
                    value: zone.regularDeliveryCharges != null
                        ? '${AppHelpers.currency}${zone.regularDeliveryCharges}'
                        : 'N/A',
                  ),
                ),
                const SizedBox(width: DsSpace.md),
                Expanded(
                  child: _InfoTile(
                    icon: Icons.card_giftcard_rounded,
                    label: l10n?.freeDeliveryAbove ?? 'Free Delivery Above',
                    value: zone.freeDeliveryAmount != null ? '${AppHelpers.currency}${zone.freeDeliveryAmount}' : 'N/A',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: DsSpace.md),
          // Radius info
          Container(
            padding: const EdgeInsets.all(DsSpace.md),
            decoration: BoxDecoration(color: ds.surfaceMuted, borderRadius: DsRadius.tileAll),
            child: Row(
              children: [
                Icon(Icons.radar_rounded, color: ds.textMuted, size: 20),
                const SizedBox(width: DsSpace.md),
                Expanded(
                  child: Text(
                    l10n?.coverageRadius ?? 'Coverage Radius',
                    style: DsText.body(ds),
                  ),
                ),
                Text(
                  '${zone.radiusKm} km',
                  style: DsText.amount(ds),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    if (!selected) return card;
    // The outline sits on the card itself (inside its bottom margin).
    return Semantics(
      selected: true,
      child: Stack(
        children: [
          card,
          Positioned.fill(
            bottom: DsSpace.md + 2,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: DsRadius.cardAll,
                  border: Border.all(color: ds.brand, width: 1.5),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A quiet stat inside the zone card: icon, label, value.
class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Container(
      padding: const EdgeInsets.all(DsSpace.md),
      decoration: BoxDecoration(color: ds.surfaceMuted, borderRadius: DsRadius.tileAll),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: ds.brandText, size: 22),
          const SizedBox(height: DsSpace.sm),
          Text(label, style: DsText.caption(ds)),
          const SizedBox(height: 2),
          Text(value, style: DsText.amount(ds)),
        ],
      ),
    );
  }
}
