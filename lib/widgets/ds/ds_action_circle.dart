import 'package:aasyou/config/design_tokens.dart';
import 'package:flutter/material.dart';

/// Primary action: a filled brand circle (56dp) with a white line icon and a 2-line label underneath
/// (Paytm's "Scan any QR / Pay Anyone ..."). Use four of them in a [DsActionRow].
///
/// ```dart
/// DsActionCircle(icon: TablerIcons.receipt, label: 'New Bill', onTap: openPos)
/// ```
class DsActionCircle extends StatelessWidget {
  const DsActionCircle({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.semanticLabel,
  });

  final IconData icon;

  /// Up to two lines; longer text is ellipsised.
  final String label;
  final VoidCallback? onTap;

  /// Read instead of [label] (e.g. when the label is abbreviated).
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: semanticLabel ?? label,
      // excludeSemantics drops the InkWell's own tap action, so the node carries it.
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(DsSpace.lg)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: DsSpace.xs, horizontal: DsSpace.xs / 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: DsSize.actionCircle,
                height: DsSize.actionCircle,
                decoration: BoxDecoration(color: ds.brand, shape: BoxShape.circle),
                child: Icon(icon, color: ds.onBrand, size: 26),
              ),
              const SizedBox(height: DsSpace.sm),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: DsText.iconLabel(ds),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lays out [DsActionCircle]s evenly across the width (designed for 4).
class DsActionRow extends StatelessWidget {
  const DsActionRow({super.key, required this.actions, this.padding = EdgeInsets.zero});

  final List<Widget> actions;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [for (final a in actions) Expanded(child: a)],
      ),
    );
  }
}
