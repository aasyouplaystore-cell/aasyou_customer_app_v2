import 'package:flutter/material.dart';

import 'package:aasyou/widgets/ds/ds.dart';

/// Cards in rows of [columns], the cards of a row equally tall (the tallest one's height, measured), a
/// short last row keeps its column width (no stretched lone card). Group A's tablet grids for cards of
/// unknown height (store banners, featured stores); fixed-ratio tiles use a `GridView` with
/// `DsLayout.columns` instead. Phones never get here: callers keep their phone tree and switch to this
/// only when `context.isTablet`.
class TabletRows extends StatelessWidget {
  const TabletRows({
    super.key,
    required this.columns,
    required this.children,
    this.gap = DsSpace.md,
    this.runGap,
  });

  final int columns;
  final List<Widget> children;

  /// Space between the cards of a row.
  final double gap;

  /// Space between rows; defaults to [gap].
  final double? runGap;

  /// The cards of row [row] out of [children] split into rows of [columns].
  static List<T> rowOf<T>(List<T> items, int row, int columns) {
    final start = row * columns;
    return items.sublist(start, (start + columns).clamp(0, items.length));
  }

  /// Number of rows [count] items take in rows of [columns].
  static int rowCount(int count, int columns) => columns <= 0 ? 0 : (count + columns - 1) ~/ columns;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    final rows = rowCount(children.length, columns);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var r = 0; r < rows; r++) ...[
          if (r > 0) SizedBox(height: runGap ?? gap),
          TabletRow(columns: columns, gap: gap, children: rowOf(children, r, columns)),
        ],
      ],
    );
  }
}

/// One row of [TabletRows]: [columns] equal slots, [children] fill the first ones, all as tall as the
/// tallest child.
class TabletRow extends StatelessWidget {
  const TabletRow({
    super.key,
    required this.columns,
    required this.children,
    this.gap = DsSpace.md,
    this.equalHeight = true,
  });

  final int columns;
  final List<Widget> children;
  final double gap;

  /// Stretch the cards to the tallest one (measured with intrinsics). Pass false for cards that contain a
  /// `LayoutBuilder` (product tiles), which cannot report intrinsic sizes; they then align at the top.
  final bool equalHeight;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      crossAxisAlignment: equalHeight ? CrossAxisAlignment.stretch : CrossAxisAlignment.start,
      children: [
        for (var c = 0; c < columns; c++) ...[
          if (c > 0) SizedBox(width: gap),
          Expanded(child: c < children.length ? children[c] : const SizedBox.shrink()),
        ],
      ],
    );
    return equalHeight ? IntrinsicHeight(child: row) : row;
  }
}

/// [DsLayout.pageInsets] for the width a widget really has (pass `constraints.maxWidth` from a
/// `LayoutBuilder`; a tab page beside the NavigationRail is narrower than the screen): [side] padding,
/// grown so the content stays a centred column of at most [maxWidth].
EdgeInsets tabletPageInsets(
  double width, {
  double maxWidth = DsSize.maxPageWidth,
  double side = DsSpace.lg,
  double top = 0,
  double bottom = 0,
}) {
  final s = width.isFinite && width > maxWidth ? (width - maxWidth) / 2 + side : side;
  return EdgeInsets.fromLTRB(s, top, s, bottom);
}
