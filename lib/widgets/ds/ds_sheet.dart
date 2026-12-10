import 'package:aasyou/widgets/ds/ds_l10n.dart';
import 'package:aasyou/config/design_tokens.dart';
import 'package:aasyou/widgets/ds/ds_breakpoints.dart';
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
    // Inside the tablet dialog frame (showDsSheet on a tablet) there is no drag handle and the frame
    // rounds all four corners.
    final inDialog = DsSheetScope.inDialogOf(context);
    final showHandle = this.showHandle && !inDialog;
    final hasHeader = title != null || trailing != null || showClose;
    final body = Padding(padding: padding, child: child);
    return Material(
      color: ds.surface,
      borderRadius: inDialog ? null : DsRadius.sheetTop,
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
/// On a tablet (see [dsSheetAsDialog]) the same content opens in a centred dialog instead
/// ([showDsDialogSheet]: max 560 wide, 85% high); phones are unchanged.
Future<T?> showDsSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool isDismissible = true,
  bool enableDrag = true,
  bool useRootNavigator = false,
}) {
  if (dsSheetAsDialog(context)) {
    return showDsDialogSheet<T>(
      context,
      builder: builder,
      barrierDismissible: isDismissible,
      useRootNavigator: useRootNavigator,
    );
  }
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

/// True when a bottom sheet opened from [context] should be a dialog: on tablets (shortest side >= 600),
/// and inside a dialog sheet (whose content sees a phone-sized MediaQuery, see [showDsDialogSheet]).
///
/// Call sites that open their own `showModalBottomSheet` use it to branch, keeping the phone path as is:
/// ```dart
/// if (dsSheetAsDialog(context)) return showDsDialogSheet<void>(context, builder: (_) => body);
/// return showModalBottomSheet<void>(...);   // unchanged phone sheet
/// ```
bool dsSheetAsDialog(BuildContext context) => context.isTablet || DsSheetScope.inDialogOf(context);

/// Where [showDsDialogSheet] puts its frame.
enum DsSheetPlacement {
  /// Centred dialog (max [DsSheetDialog.maxWidth] wide, 85% of the height).
  center,

  /// Full-height side panel at the end edge (filters): [DsSheetDialog.sideWidth] wide.
  side,
}

/// Tablet frame of the redesign's bottom sheets: a [DsRadius]-rounded `ds.surface` dialog, centred
/// (or a side panel), with an optional close button row on top. Content written for a bottom sheet works
/// unchanged: it sees a [DsSheetScope] (so `DsSheet` drops its drag handle) and a MediaQuery whose size is
/// the frame's size (so `MediaQuery.size.width/height` maths and phone-only layouts stay phone-sized).
/// The sheet's own top-rounded `Material` is clipped by the frame.
Future<T?> showDsDialogSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  bool useRootNavigator = false,
  DsSheetPlacement placement = DsSheetPlacement.center,
  bool showClose = false,
  Color? barrierColor,
  double? maxWidth,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    useRootNavigator: useRootNavigator,
    barrierColor: barrierColor,
    builder: (dialogContext) => DsSheetDialog(
      placement: placement,
      showClose: showClose,
      maxWidth: maxWidth,
      child: Builder(builder: builder),
    ),
  );
}

/// The dialog frame of [showDsDialogSheet]; use directly inside a custom `showDialog` if needed.
class DsSheetDialog extends StatelessWidget {
  const DsSheetDialog({
    super.key,
    required this.child,
    this.placement = DsSheetPlacement.center,
    this.showClose = false,
    this.maxWidth,
  });

  /// Max width of the centred frame.
  static const double centerMaxWidth = 560;

  /// Width of the side panel.
  static const double sideWidth = 420;

  /// Share of the screen height the centred frame may take.
  static const double heightFactor = 0.85;

  final Widget child;
  final DsSheetPlacement placement;

  /// A close button row above the content (for sheets that relied on a floating close button).
  final bool showClose;
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final screen = MediaQuery.sizeOf(context);
    final side = placement == DsSheetPlacement.side;
    final width = maxWidth ?? (side ? sideWidth : centerMaxWidth);
    final maxHeight = side ? double.infinity : screen.height * heightFactor;
    final content = LayoutBuilder(
      builder: (context, constraints) {
        final mq = MediaQuery.of(context);
        final frame = Size(
          constraints.hasBoundedWidth ? constraints.maxWidth : width,
          constraints.hasBoundedHeight ? constraints.maxHeight : screen.height * heightFactor,
        );
        return MediaQuery(
          data: mq.copyWith(size: frame, padding: EdgeInsets.zero, viewPadding: EdgeInsets.zero),
          child: DsSheetScope(
            inDialog: true,
            child: Column(
              mainAxisSize: side ? MainAxisSize.max : MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (showClose)
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: IconButton(
                      tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                      icon: Icon(Icons.close_rounded, color: ds.textStrong),
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                  ),
                if (side) Expanded(child: child) else Flexible(child: child),
              ],
            ),
          ),
        );
      },
    );
    return Dialog(
      key: const ValueKey('ds-sheet-dialog'),
      backgroundColor: ds.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      alignment: side ? AlignmentDirectional.centerEnd : Alignment.center,
      insetPadding: side
          ? const EdgeInsets.fromLTRB(DsSpace.xxl, DsSpace.lg, DsSpace.lg, DsSpace.lg)
          : const EdgeInsets.symmetric(horizontal: DsSpace.xxl, vertical: DsSpace.xxl),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(DsRadius.sheet))),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: width, minWidth: side ? width : 0, maxHeight: maxHeight),
        child: SizedBox(height: side ? double.infinity : null, child: content),
      ),
    );
  }
}

/// Marks content shown inside a [DsSheetDialog] (tablet). `DsSheet` hides its drag handle there and
/// [dsSheetAsDialog] keeps nested sheets as dialogs.
class DsSheetScope extends InheritedWidget {
  const DsSheetScope({super.key, required this.inDialog, required super.child});

  final bool inDialog;

  static bool inDialogOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DsSheetScope>()?.inDialog ?? false;

  @override
  bool updateShouldNotify(DsSheetScope oldWidget) => oldWidget.inDialog != inDialog;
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
