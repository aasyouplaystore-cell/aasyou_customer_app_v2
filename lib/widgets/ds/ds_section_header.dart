import 'package:aasyou/widgets/ds/ds_l10n.dart';
import 'package:aasyou/config/design_tokens.dart';
import 'package:flutter/material.dart';

/// Section title (18 w700) with an optional brand "View All →" link on the right.
///
/// ```dart
/// DsSectionHeader(title: 'Money', onViewAll: () => context.push(AppRoutes.wallet))
/// ```
/// The title is a semantic header; the link is announced as "View All, Money" and is at least 48dp.
class DsSectionHeader extends StatelessWidget {
  const DsSectionHeader({
    super.key,
    required this.title,
    this.onViewAll,
    this.viewAllLabel,
    this.padding = EdgeInsets.zero,
    this.subtitle,
  });

  final String title;

  /// Optional muted line under the title (customer home: "Browse markets near you").
  final String? subtitle;

  /// Shows the "View All" link when set.
  final VoidCallback? onViewAll;

  /// Link text; defaults to the localised "View All".
  final String? viewAllLabel;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final label = viewAllLabel ?? context.l10n.dsViewAll;
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(
            child: subtitle == null
                ? Semantics(
                    header: true,
                    child: Text(title, style: DsText.sectionTitle(ds), maxLines: 2, overflow: TextOverflow.ellipsis),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(title, style: DsText.sectionTitle(ds), maxLines: 2, overflow: TextOverflow.ellipsis),
                      ),
                      const SizedBox(height: 2),
                      Text(subtitle!, style: DsText.caption(ds), maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ),
          ),
          if (onViewAll != null)
            Semantics(
              button: true,
              label: '$label, $title',
              onTap: onViewAll,
              excludeSemantics: true,
              child: InkWell(
                onTap: onViewAll,
                borderRadius: DsRadius.pillAll,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: DsSize.tapTarget, minWidth: DsSize.tapTarget),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(start: DsSpace.sm),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(label, style: DsText.link(ds)),
                        const SizedBox(width: DsSpace.xs),
                        Icon(Icons.arrow_forward, size: 18, color: ds.brandText),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
