import 'package:aasyou/widgets/ds/ds_l10n.dart';
import 'package:aasyou/config/design_tokens.dart';
import 'package:flutter/material.dart';

/// White top bar of a sub-page (Paytm style): 48dp back button, bold 18 title (optional muted subtitle),
/// actions on the right and an optional row under it - usually the pill search:
///
/// ```dart
/// appBar: DsSubPageBar(
///   title: l10n.brands,
///   actions: [IconButton(tooltip: l10n.filters, icon: const Icon(TablerIcons.filter), onPressed: openFilters)],
///   bottom: DsSearchField(controller: search, hint: l10n.searchBrands, fillColor: context.ds.bg, onChanged: find),
/// )
/// ```
/// The back button appears when the route can pop (or when [onBack] is set) and has the localised
/// "Back" tooltip. `DsTopBar` stays the Home-only bar.
class DsSubPageBar extends StatelessWidget implements PreferredSizeWidget {
  const DsSubPageBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions,
    this.onBack,
    this.showBack,
    this.bottom,
    this.bottomHeight = DsSize.tapTarget,
    this.centerTitle = false,
    this.backgroundColor,
    this.divider = false,
  });

  final String title;

  /// Muted second line under the title (e.g. the store name).
  final String? subtitle;
  final List<Widget>? actions;

  /// Replaces the default `Navigator.maybePop`.
  final VoidCallback? onBack;

  /// Forces the back button on / off; null = when the route can pop or [onBack] is set.
  final bool? showBack;

  /// A row under the title (search pill, chips). It gets 16dp side and 12dp bottom padding.
  final Widget? bottom;

  /// Height of [bottom] without its padding (48 for `DsSearchField`).
  final double bottomHeight;
  final bool centerTitle;

  /// Defaults to [DsPalette.surface].
  final Color? backgroundColor;

  /// A hairline under the bar (for pages whose body is also white).
  final bool divider;

  static const double _toolbarHeight = 56;

  double get _bottomExtent => bottom == null ? 0 : bottomHeight + DsSpace.xs + DsSpace.md;

  @override
  Size get preferredSize => Size.fromHeight(_toolbarHeight + _bottomExtent + (divider ? 1 : 0));

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final canPop = ModalRoute.of(context)?.impliesAppBarDismissal ?? Navigator.canPop(context);
    final back = showBack ?? (onBack != null || canPop);
    final titleWidget = subtitle == null
        ? Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: DsText.sectionTitle(ds))
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: centerTitle ? CrossAxisAlignment.center : CrossAxisAlignment.start,
            children: [
              Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: DsText.sectionTitle(ds)),
              Text(subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis, style: DsText.caption(ds)),
            ],
          );
    PreferredSizeWidget? bottomWidget;
    if (bottom != null || divider) {
      bottomWidget = PreferredSize(
        preferredSize: Size.fromHeight(_bottomExtent + (divider ? 1 : 0)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (bottom != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.xs, DsSpace.lg, DsSpace.md),
                child: SizedBox(height: bottomHeight, child: bottom),
              ),
            if (divider) Divider(height: 1, thickness: 1, color: ds.divider),
          ],
        ),
      );
    }
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: backgroundColor ?? ds.surface,
      foregroundColor: ds.textStrong,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      toolbarHeight: _toolbarHeight,
      titleSpacing: back ? 0 : DsSpace.lg,
      centerTitle: centerTitle,
      leading: back
          ? IconButton(
              tooltip: context.l10n.dsBack,
              icon: Icon(Icons.arrow_back_rounded, color: ds.textStrong),
              onPressed: onBack ?? () => Navigator.maybePop(context),
            )
          : null,
      title: Semantics(header: true, child: titleWidget),
      actions: actions,
      actionsPadding: const EdgeInsetsDirectional.only(end: DsSpace.xs),
      bottom: bottomWidget,
    );
  }
}
