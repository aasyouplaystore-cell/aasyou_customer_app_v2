import 'package:aasyou/config/design_tokens.dart';
import 'package:flutter/material.dart';

/// Big bottom-centre brand pill (Paytm "Scan QR"), e.g. "New Bill" on Home. Always above content in the
/// thumb zone.
///
/// ```dart
/// Scaffold(
///   floatingActionButton: DsFloatingPillButton(icon: TablerIcons.scan, label: 'New Bill', onPressed: openPos),
///   floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
///   body: ListView(padding: const EdgeInsets.only(bottom: DsFloatingPillButton.reservedHeight), ...),
/// )
/// ```
/// Give the scrolling content [reservedHeight] of bottom padding so the pill never covers the last item.
class DsFloatingPillButton extends StatelessWidget {
  const DsFloatingPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final String? semanticLabel;

  /// Bottom padding a list needs under a centre-floating pill (56 pill + 16 margin + 16 breathing room).
  static const double reservedHeight = 88;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    const shape = StadiumBorder();
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: semanticLabel ?? label,
      onTap: onPressed,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: ShapeDecoration(shape: shape, shadows: DsShadow.floating(ds)),
        child: Material(
          color: onPressed == null ? ds.brand.withValues(alpha: 0.4) : ds.brand,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: DsSize.floatingPillHeight, minWidth: 140),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: DsSpace.xxl),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, color: ds.onBrand, size: DsSize.icon),
                      const SizedBox(width: DsSpace.md - 2),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: ds.onBrand),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
