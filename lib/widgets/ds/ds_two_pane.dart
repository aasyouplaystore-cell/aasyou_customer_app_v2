import 'package:aasyou/config/design_tokens.dart';
import 'package:aasyou/widgets/ds/ds_breakpoints.dart';
import 'package:flutter/material.dart';

/// List + detail layout for landscape tablets. On [DsBreakpoint.expanded] it shows [master] in a
/// fixed-width left pane ([DsSize.masterPaneWidth], 380dp), a 1dp `ds.divider` line, and [detail] filling
/// the rest ([placeholder] while nothing is selected). On phones and portrait tablets it shows only
/// [master], so the screen keeps pushing the detail route exactly as today.
///
/// ```dart
/// DsTwoPane(
///   master: OrdersList(onTap: (o) => context.isExpanded ? setState(() => _selected = o) : context.push(...)),
///   detail: _selected == null ? null : OrderDetailPage(orderSlug: _selected!.slug, key: ValueKey(_selected!.slug)),
///   placeholder: DsEmptyState(...),
/// )
/// ```
/// Use [DsTwoPane.isActive] to decide between "select in place" and "push a route".
class DsTwoPane extends StatefulWidget {
  const DsTwoPane({
    super.key,
    required this.master,
    this.detail,
    this.placeholder,
    this.masterWidth = DsSize.masterPaneWidth,
    this.detailBackground,
  });

  final Widget master;

  /// Right pane; null shows [placeholder].
  final Widget? detail;

  /// Right pane while nothing is selected (e.g. a `DsEmptyState`); defaults to an empty `ds.bg` area.
  final Widget? placeholder;
  final double masterWidth;

  /// Defaults to `ds.bg`.
  final Color? detailBackground;

  /// True when two panes are shown (landscape tablet).
  static bool isActive(BuildContext context) => context.isExpanded;

  @override
  State<DsTwoPane> createState() => _DsTwoPaneState();
}

class _DsTwoPaneState extends State<DsTwoPane> {
  // A global key moves the master (its scroll position, blocs) between the one- and two-pane layouts
  // when the tablet rotates.
  final GlobalKey _masterKey = GlobalKey(debugLabel: 'ds-two-pane-master');

  @override
  Widget build(BuildContext context) {
    final keyedMaster = KeyedSubtree(key: _masterKey, child: widget.master);
    if (!DsTwoPane.isActive(context)) return keyedMaster;
    final ds = context.ds;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(width: widget.masterWidth, child: keyedMaster),
        VerticalDivider(width: 1, thickness: 1, color: ds.divider),
        Expanded(
          child: ColoredBox(
            color: widget.detailBackground ?? ds.bg,
            child: widget.detail ?? widget.placeholder ?? const SizedBox.expand(),
          ),
        ),
      ],
    );
  }
}
