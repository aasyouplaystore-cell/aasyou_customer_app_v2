import 'package:aasyou/config/design_tokens.dart';
import 'package:aasyou/widgets/ds/ds_card.dart';
import 'package:aasyou/widgets/ds/ds_status_card.dart';
import 'package:flutter/material.dart';

/// Compact stat card: label · big value · optional coloured caption, with an optional icon tile
/// (today's sales, orders, pending payouts).
///
/// ```dart
/// DsStatTile(label: "Today's sales", value: '₹4,820', caption: '+12% vs yesterday',
///     captionTone: DsTone.success, icon: TablerIcons.chart_line)
/// ```
/// Read as one item: "Today's sales, ₹4,820, +12% vs yesterday".
class DsStatTile extends StatelessWidget {
  const DsStatTile({
    super.key,
    required this.label,
    required this.value,
    this.caption,
    this.captionTone = DsTone.neutral,
    this.icon,
    this.onTap,
  });

  final String label;
  final String value;
  final String? caption;
  final DsTone captionTone;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return MergeSemantics(
      child: DsCard(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Text(label, style: DsText.subtitle(ds), maxLines: 2)),
                if (icon != null)
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(color: ds.brandSoft, borderRadius: BorderRadius.circular(10)),
                    child: Icon(icon, size: 20, color: ds.onBrandSoft),
                  ),
              ],
            ),
            const SizedBox(height: DsSpace.xs),
            Text(value, style: DsText.stat(ds), maxLines: 1, overflow: TextOverflow.ellipsis),
            if (caption != null) ...[
              const SizedBox(height: DsSpace.xs),
              Text(
                caption!,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: dsToneColors(ds, captionTone).foreground,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
