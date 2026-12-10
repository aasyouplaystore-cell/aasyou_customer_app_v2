// List building blocks of the redesign, promoted from the Products area (`Rd*` parts in
// products_page/widgets/rd_list_parts.dart): the "Total (n)" header with an Add pill and the entity
// card every catalog / team / campaign list uses.
import 'package:aasyou/widgets/ds/ds_l10n.dart';
import 'package:aasyou/config/design_tokens.dart';
import 'package:aasyou/widgets/ds/ds_card.dart';
import 'package:aasyou/widgets/ds/ds_skeleton.dart';
import 'package:aasyou/widgets/ds/ds_status_card.dart';
import 'package:aasyou/widgets/ds/ds_status_pill.dart';
import 'package:flutter/material.dart';

/// "Total brands (24)" section title with a brand "+ Add" pill on the right; skeletons while the first
/// page loads. Without [onAdd] only the title shows.
///
/// ```dart
/// DsListHeader(title: l10n.totalBrands(count), addLabel: l10n.addBrand, onAdd: openAdd, loading: state.isLoading)
/// ```
class DsListHeader extends StatelessWidget {
  const DsListHeader({
    super.key,
    required this.title,
    this.addLabel,
    this.onAdd,
    this.loading = false,
    this.padding = const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.md, DsSpace.lg, DsSpace.xs),
  });

  final String title;
  final String? addLabel;
  final VoidCallback? onAdd;
  final bool loading;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final showAdd = onAdd != null && addLabel != null;
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(
            child: loading
                ? const Align(alignment: AlignmentDirectional.centerStart, child: DsSkeleton(width: 150, height: 20))
                : Semantics(
                    header: true,
                    child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: DsText.sectionTitle(ds)),
                  ),
          ),
          if (showAdd) ...[
            const SizedBox(width: DsSpace.sm),
            if (loading)
              const DsSkeleton(width: 96, height: DsSize.buttonHeight, borderRadius: DsRadius.pillAll)
            else
              FilledButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add_rounded, size: 20),
                label: Text(addLabel!, maxLines: 1, overflow: TextOverflow.ellipsis),
                style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: DsSpace.lg)),
              ),
          ],
        ],
      ),
    );
  }
}

/// One labelled pill of a [DsEntityCard]: "label: value" (or just the value) in a tone.
class DsInfoPill {
  const DsInfoPill(this.text, {this.tone = DsTone.neutral, this.icon});

  final String text;
  final DsTone tone;
  final IconData? icon;
}

/// White card for one record: soft brand icon circle (or your [leading] image), title + subtitle, a row
/// of [DsInfoPill]s, an optional footer line and a 48dp more menu (Edit / Delete). Tapping the card runs
/// [onTap] (e.g. open details).
///
/// ```dart
/// DsEntityCard(
///   icon: TablerIcons.tag,
///   title: brand.title,
///   subtitle: brand.description,
///   pills: [DsInfoPill(l10n.active, tone: DsTone.success), DsInfoPill('${brand.products} products')],
///   footer: l10n.updatedOn(date),
///   onEdit: () => edit(brand),
///   onDelete: () => confirmDelete(brand),
/// )
/// ```
class DsEntityCard extends StatelessWidget {
  const DsEntityCard({
    super.key,
    required this.title,
    this.icon = Icons.label_outline_rounded,
    this.leading,
    this.subtitle,
    this.pills = const [],
    this.footer,
    this.footerTrailing,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.menuItems = const [],
    this.margin,
  });

  final String title;
  final IconData icon;

  /// Replaces the icon circle (a 44dp image / logo).
  final Widget? leading;
  final String? subtitle;
  final List<DsInfoPill> pills;
  final String? footer;
  final String? footerTrailing;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  /// Extra menu entries (label, icon, action) shown before Edit / Delete.
  final List<(String, IconData, VoidCallback)> menuItems;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = context.l10n;
    final hasMenu = onEdit != null || onDelete != null || menuItems.isNotEmpty;
    return DsCard(
      margin: margin,
      onTap: onTap,
      padding: const EdgeInsetsDirectional.fromSTEB(DsSpace.lg, DsSpace.md, 0, DsSpace.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: leading ??
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: ds.brandSoft, shape: BoxShape.circle),
                  child: Icon(icon, size: 22, color: ds.onBrandSoft),
                ),
          ),
          const SizedBox(width: DsSpace.md),
          Expanded(
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: DsSpace.xs),
                    child: Text(title, style: DsText.cardTitle(ds)),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(subtitle!, style: DsText.subtitle(ds)),
                  ],
                  if (pills.isNotEmpty) ...[
                    const SizedBox(height: DsSpace.sm + 2),
                    Wrap(
                      spacing: DsSpace.sm,
                      runSpacing: DsSpace.sm,
                      children: [for (final p in pills) DsStatusPill(label: p.text, tone: p.tone, icon: p.icon)],
                    ),
                  ],
                  if (footer != null || footerTrailing != null) ...[
                    const SizedBox(height: DsSpace.md),
                    Row(
                      children: [
                        Expanded(child: Text(footer ?? '', style: DsText.caption(ds))),
                        if (footerTrailing != null)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: DsSpace.lg),
                            child: Text(footerTrailing!, style: DsText.caption(ds)),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (hasMenu)
            PopupMenuButton<int>(
              tooltip: l10n.dsMoreOptions,
              icon: Icon(Icons.more_vert, color: ds.textMuted),
              onSelected: (index) {
                if (index < menuItems.length) {
                  menuItems[index].$3();
                } else if (index == menuItems.length) {
                  onEdit?.call();
                } else {
                  onDelete?.call();
                }
              },
              itemBuilder: (_) => [
                for (var i = 0; i < menuItems.length; i++)
                  PopupMenuItem(value: i, child: _MenuRow(icon: menuItems[i].$2, label: menuItems[i].$1)),
                if (onEdit != null)
                  PopupMenuItem(value: menuItems.length, child: _MenuRow(icon: Icons.edit_outlined, label: l10n.edit)),
                if (onDelete != null)
                  PopupMenuItem(
                    value: menuItems.length + 1,
                    child: _MenuRow(icon: Icons.delete_outline, label: l10n.delete, color: ds.error),
                  ),
              ],
            )
          else
            const SizedBox(width: DsSpace.lg),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.label, this.color});

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Row(
      children: [
        Icon(icon, size: 20, color: color ?? ds.text),
        const SizedBox(width: DsSpace.md),
        Text(label, style: DsText.body(ds).copyWith(color: color ?? ds.textStrong)),
      ],
    );
  }
}

/// Loading placeholder shaped like a [DsEntityCard].
class DsEntitySkeleton extends StatelessWidget {
  const DsEntitySkeleton({super.key, this.margin});

  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: DsCard(
        margin: margin,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const DsSkeleton.circle(size: 44),
            const SizedBox(width: DsSpace.md),
            Expanded(
              child: LayoutBuilder(
                builder: (context, c) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DsSkeleton(width: c.maxWidth * 0.7, height: 16),
                    const SizedBox(height: DsSpace.sm),
                    DsSkeleton(width: c.maxWidth * 0.45, height: 12),
                    const SizedBox(height: DsSpace.md),
                    const Row(
                      children: [
                        DsSkeleton(width: 72, height: 20, borderRadius: DsRadius.pillAll),
                        SizedBox(width: DsSpace.sm),
                        DsSkeleton(width: 64, height: 20, borderRadius: DsRadius.pillAll),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
