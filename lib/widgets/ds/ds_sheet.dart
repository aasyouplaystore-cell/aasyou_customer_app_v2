import 'package:aasyou/widgets/ds/ds_l10n.dart';
import 'package:aasyou/config/design_tokens.dart';
import 'package:flutter/material.dart';

/// Bottom-sheet frame of the redesign: white, radius 24 on top, drag handle, bold title (a header for
/// screen readers) with an optional 48dp close button, the [child], and an optional sticky [footer]
/// (usually one or two `DsButton`s). Safe-area aware; content keeps a 600dp column on tablets.
///
/// ```dart
/// showDsSheet<void>(
///   context,
///   builder: (context) => DsSheet(
///     title: l10n.filters,
///     showClose: true,
///     footer: Row(children: [Expanded(child: clearButton), SizedBox(width: DsSpace.md), Expanded(child: applyButton)]),
///     child: chips,
///   ),
/// );
/// ```
/// For long lists put a `ListView(shrinkWrap: true)` (or a `Flexible` scroll view) in [child]; set
/// [expand] to fill a `DraggableScrollableSheet`.
class DsSheet extends StatelessWidget {
  const DsSheet({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.trailing,
    this.showClose = false,
    this.showHandle = true,
    this.footer,
    this.padding = const EdgeInsets.symmetric(horizontal: DsSpace.lg),
    this.expand = false,
    this.dividerUnderTitle = false,
  });

  final Widget child;
  final String? title;
  final String? subtitle;

  /// Right of the title (e.g. a "Done" text button); replaces the close button.
  final Widget? trailing;
  final bool showClose;
  final bool showHandle;

  /// Sticky area under the content (buttons).
  final Widget? footer;

  /// Padding around [child].
  final EdgeInsetsGeometry padding;

  /// Fill the available height (inside a `DraggableScrollableSheet`) instead of hugging the content.
  final bool expand;
  final bool dividerUnderTitle;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final hasHeader = title != null || trailing != null || showClose;
    final body = Padding(padding: padding, child: child);
    return Material(
      color: ds.surface,
      borderRadius: DsRadius.sheetTop,
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          heightFactor: expand ? null : 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: DsSize.maxContentWidth + 2 * DsSpace.lg),
            child: Column(
              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (showHandle)
                  Center(
                    child: Container(
                      margin: const EdgeInsets.only(top: DsSpace.md),
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(color: ds.fieldBorder, borderRadius: DsRadius.pillAll),
                    ),
                  ),
                if (hasHeader)
                  Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      DsSpace.lg,
                      showHandle ? DsSpace.sm : DsSpace.lg,
                      (showClose || trailing != null) ? DsSpace.xs : DsSpace.lg,
                      subtitle == null ? DsSpace.xs : DsSpace.sm,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: DsSpace.sm),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (title != null)
                                  Semantics(header: true, child: Text(title!, style: DsText.sectionTitle(ds))),
                                if (subtitle != null) ...[
                                  const SizedBox(height: 2),
                                  Text(subtitle!, style: DsText.subtitle(ds)),
                                ],
                              ],
                            ),
                          ),
                        ),
                        if (trailing != null)
                          trailing!
                        else if (showClose)
                          IconButton(
                            tooltip: context.l10n.close,
                            icon: Icon(Icons.close_rounded, color: ds.textStrong),
                            onPressed: () => Navigator.maybePop(context),
                          ),
                      ],
                    ),
                  )
                else if (showHandle)
                  const SizedBox(height: DsSpace.md),
                if (dividerUnderTitle) Divider(height: 1, thickness: 1, color: ds.divider),
                if (expand) Expanded(child: body) else Flexible(child: body),
                if (footer != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.md, DsSpace.lg, DsSpace.lg),
                    child: footer,
                  )
                else
                  const SizedBox(height: DsSpace.lg),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens a modal bottom sheet ready for a [DsSheet] (transparent route background so the sheet's own
/// rounded white frame shows, scroll-controlled so it can grow to 90% of the screen, keyboard-aware).
Future<T?> showDsSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool isDismissible = true,
  bool enableDrag = true,
  bool useRootNavigator = false,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    useRootNavigator: useRootNavigator,
    backgroundColor: Colors.transparent,
    elevation: 0,
    constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.9),
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheetContext).bottom),
      child: builder(sheetContext),
    ),
  );
}

/// One choosable row of a selection sheet or list: optional leading (icon / image / initials), title +
/// subtitle, and a radio-style (single) or check-box-style (multi) mark on the right. Selected rows get
/// the soft brand fill and the `selected` semantics; disabled rows are dimmed but still tappable (so a
/// "why not" message can show) unless [onTap] is null.
///
/// ```dart
/// DsChoiceRow(title: store.name, subtitle: store.address, selected: store == current, onTap: () => pick(store))
/// DsChoiceRow(title: p.title, multi: true, selected: chosen.contains(p), onTap: () => toggle(p))
/// ```
class DsChoiceRow extends StatelessWidget {
  const DsChoiceRow({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.leading,
    this.multi = false,
    this.enabled = true,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final bool selected;

  /// Check-box mark (several can be selected) instead of a radio mark.
  final bool multi;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final mark = multi
        ? (selected ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded)
        : (selected ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded);
    final row = Material(
      color: selected ? ds.brandSoft : Colors.transparent,
      borderRadius: DsRadius.tileAll,
      child: InkWell(
        onTap: onTap,
        borderRadius: DsRadius.tileAll,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: DsSpace.md, vertical: DsSpace.sm),
            child: Row(
              children: [
                if (leading != null) ...[leading!, const SizedBox(width: DsSpace.md)],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: DsText.input(ds).copyWith(
                          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                          color: enabled ? ds.textStrong : ds.textMuted,
                        ),
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(subtitle!, style: DsText.subtitle(ds)),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: DsSpace.sm),
                Icon(mark, size: DsSize.icon, color: selected ? ds.onBrandSoft : (enabled ? ds.textMuted : ds.divider)),
              ],
            ),
          ),
        ),
      ),
    );
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        enabled: enabled,
        inMutuallyExclusiveGroup: !multi,
        child: row,
      ),
    );
  }
}
