import 'package:aasyou/config/design_tokens.dart';
import 'package:flutter/material.dart';

/// White rounded card (radius 16, 16 padding, token shadow) - the basic container of the redesign.
///
/// ```dart
/// DsCard(onTap: openOrder, child: Text('Order #3021'))
/// ```
/// With [onTap] the whole card ripples and is announced as a button ([semanticLabel] names it when the
/// child's text is not enough).
class DsCard extends StatelessWidget {
  const DsCard({
    super.key,
    required this.child,
    this.padding = DsSpace.card,
    this.margin,
    this.onTap,
    this.color,
    this.semanticLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;

  /// Background; defaults to [DsPalette.surface].
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    Widget content = Padding(padding: padding, child: child);
    if (onTap != null) {
      content = InkWell(onTap: onTap, borderRadius: DsRadius.cardAll, child: content);
    }
    Widget card = Container(
      margin: margin,
      decoration: BoxDecoration(borderRadius: DsRadius.cardAll, boxShadow: DsShadow.card(ds)),
      child: Material(
        color: color ?? ds.surface,
        borderRadius: DsRadius.cardAll,
        clipBehavior: Clip.antiAlias,
        child: content,
      ),
    );
    if (semanticLabel != null || onTap != null) {
      card = Semantics(container: true, button: onTap != null, label: semanticLabel, child: card);
    }
    return card;
  }
}
