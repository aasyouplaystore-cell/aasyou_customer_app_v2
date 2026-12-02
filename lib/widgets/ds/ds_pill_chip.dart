import 'package:aasyou/config/design_tokens.dart';
import 'package:flutter/material.dart';

/// Outlined pill chip with an optional small icon (Paytm "Refer & Win", filter rows). Selected chips get
/// the soft brand fill, a brand outline and a tick, so the state never depends on colour alone.
///
/// ```dart
/// DsPillChip(label: 'Pending', selected: status == 'pending', onTap: () => setStatus('pending'))
/// ```
/// The pill is 36dp tall; the tap area around it is 48dp.
class DsPillChip extends StatelessWidget {
  const DsPillChip({
    super.key,
    required this.label,
    this.icon,
    this.selected = false,
    this.onTap,
    this.semanticLabel,
  });

  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final fg = selected ? ds.onBrandSoft : ds.text;
    final leading = selected ? Icons.check : icon;
    final shape = StadiumBorder(side: BorderSide(color: selected ? ds.brandText : ds.divider));
    final pill = Material(
      color: selected ? ds.brandSoft : ds.surface,
      shape: shape,
      child: InkWell(
        onTap: onTap,
        customBorder: shape,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 36),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: DsSpace.md, vertical: DsSpace.xs + 2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (leading != null) ...[
                  Icon(leading, size: 18, color: selected ? ds.onBrandSoft : ds.brandText),
                  const SizedBox(width: DsSpace.xs + 2),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: fg,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return Semantics(
      button: true,
      selected: selected,
      enabled: onTap != null,
      label: semanticLabel ?? label,
      onTap: onTap,
      excludeSemantics: true,
      // The 6dp above and below the pill also take the tap, so the target is 48dp tall.
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: DsSize.tapTarget, minWidth: DsSize.tapTarget),
          child: Center(widthFactor: 1, child: pill),
        ),
      ),
    );
  }
}
