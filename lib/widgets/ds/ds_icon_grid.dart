import 'package:aasyou/config/design_tokens.dart';
import 'package:aasyou/widgets/ds/ds_card.dart';
import 'package:aasyou/widgets/ds/ds_section_header.dart';
import 'package:flutter/material.dart';

/// One entry of a [DsIconGrid].
@immutable
class DsGridItem {
  const DsGridItem({required this.icon, required this.label, required this.onTap, this.semanticLabel});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final String? semanticLabel;
}

/// A section of brand line icons with 2-line labels, 4 per row (Paytm "Recharge & Bills"), in a white
/// card with an optional title and "View All".
///
/// ```dart
/// DsIconGrid(
///   title: 'Money',
///   onViewAll: openMoneyMenu,
///   items: [DsGridItem(icon: TablerIcons.wallet, label: 'Wallet', onTap: openWallet), ...],
/// )
/// ```
class DsIconGrid extends StatelessWidget {
  const DsIconGrid({
    super.key,
    required this.items,
    this.title,
    this.onViewAll,
    this.viewAllLabel,
    this.columns = 4,
    this.inCard = true,
  });

  final List<DsGridItem> items;
  final String? title;
  final VoidCallback? onViewAll;
  final String? viewAllLabel;
  final int columns;

  /// Wrap in a [DsCard] (default). Set false to place the grid inside your own container.
  final bool inCard;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < items.length; i += columns) {
      final chunk = items.sublist(i, i + columns > items.length ? items.length : i + columns);
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final item in chunk) Expanded(child: _GridCell(item: item)),
            for (var k = chunk.length; k < columns; k++) const Expanded(child: SizedBox.shrink()),
          ],
        ),
      );
    }
    final grid = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title != null)
          DsSectionHeader(
            title: title!,
            onViewAll: onViewAll,
            viewAllLabel: viewAllLabel,
            padding: const EdgeInsets.only(bottom: DsSpace.sm),
          ),
        ...rows,
      ],
    );
    if (!inCard) return grid;
    return DsCard(padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.md, DsSpace.lg, DsSpace.sm), child: grid);
  }
}

class _GridCell extends StatelessWidget {
  const _GridCell({required this.item});

  final DsGridItem item;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Semantics(
      button: true,
      enabled: item.onTap != null,
      label: item.semanticLabel ?? item.label,
      onTap: item.onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: item.onTap,
        borderRadius: const BorderRadius.all(Radius.circular(DsSpace.md)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: DsSize.tapTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: DsSpace.sm, horizontal: DsSpace.xs / 2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(item.icon, size: 28, color: ds.brandText),
                const SizedBox(height: DsSpace.sm),
                Text(
                  item.label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: DsText.iconLabel(ds),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
