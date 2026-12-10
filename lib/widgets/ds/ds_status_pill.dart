import 'package:aasyou/config/design_tokens.dart';
import 'package:aasyou/widgets/ds/ds_status_card.dart';
import 'package:flutter/material.dart';

/// Small rounded status label ("Active", "Pending", "Expired"): soft tone fill, AA text, optional icon
/// so the meaning never rests on colour alone. Tones: success / warning / error, brand (= info,
/// in progress) and neutral (grey fill, for plain facts like "12 items").
///
/// ```dart
/// DsStatusPill(label: l10n.active, tone: DsTone.success, icon: Icons.check_circle_outline)
/// ```
/// Same look as `OrderPill` (orders) and `ProductStatusPill` (products).
class DsStatusPill extends StatelessWidget {
  const DsStatusPill({
    super.key,
    required this.label,
    this.tone = DsTone.neutral,
    this.icon,
    this.emphasis = false,
  });

  final String label;
  final DsTone tone;
  final IconData? icon;

  /// Bold label (something the seller must notice).
  final bool emphasis;

  /// Fill and text colour of a pill in [tone]; neutral pills get the page grey so they still read as a
  /// pill on a white card.
  static ({Color background, Color foreground}) colors(DsPalette ds, DsTone tone) => switch (tone) {
    DsTone.neutral => (background: ds.bg, foreground: ds.text),
    _ => dsToneColors(ds, tone),
  };

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final c = colors(ds, tone);
    final style = DsText.pill(c.foreground);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: DsSpace.sm + 2, vertical: DsSpace.xs - 1),
      decoration: BoxDecoration(color: c.background, borderRadius: DsRadius.pillAll),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: c.foreground),
            const SizedBox(width: DsSpace.xs),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: emphasis ? style.copyWith(fontWeight: FontWeight.w700) : style,
            ),
          ),
        ],
      ),
    );
  }
}
