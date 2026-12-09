import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:aasyou/widgets/ds/ds.dart';

import '../tablet_rows.dart';

/// Space above every home section (customer redesign, Dec 2026). Each section brings its own top gap and a
/// hidden section draws nothing, so gaps never stack up into dead white bands.
const double kHomeSectionGap = DsSpace.lg;

/// Side margin of the home page.
const double kHomeGutter = DsSpace.lg;

/// A home section heading: 18/w700 title on the page gutter with an optional "View all →" link (48dp).
/// Always 48dp tall, so every section's title sits at the same distance from its content.
class HomeSectionHeader extends StatelessWidget {
  const HomeSectionHeader({super.key, required this.title, this.onViewAll, this.subtitle});

  final String title;
  final VoidCallback? onViewAll;

  /// Small muted line under the title.
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: DsSize.tapTarget),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: DsSectionHeader(
          title: title,
          subtitle: subtitle,
          onViewAll: onViewAll,
          padding: const EdgeInsetsDirectional.only(start: kHomeGutter, end: DsSpace.xs),
        ),
      ),
    );
  }
}

/// One home section: [kHomeSectionGap] above, the [HomeSectionHeader], then [child] (which brings its own
/// horizontal padding, so rails can scroll edge to edge).
class HomeSection extends StatelessWidget {
  const HomeSection({super.key, required this.title, required this.child, this.onViewAll, this.subtitle});

  final String title;
  final VoidCallback? onViewAll;
  final Widget child;

  /// Small muted line under the title.
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: kHomeSectionGap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          HomeSectionHeader(title: title, onViewAll: onViewAll, subtitle: subtitle),
          child,
        ],
      ),
    );
  }
}

/// A horizontal rail of fixed-width cards that all take the tallest card's height, measured (not guessed),
/// so a long name or a bigger system text size never overflows a card. For short rails (a dozen cards).
class HomeRail extends StatelessWidget {
  const HomeRail({super.key, required this.itemWidth, required this.children, this.gap = DsSpace.md});

  final double itemWidth;
  final double gap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      // 4dp below: room for the cards' shadow.
      padding: const EdgeInsets.fromLTRB(kHomeGutter, 0, kHomeGutter, DsSpace.xs),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) SizedBox(width: gap),
              SizedBox(width: itemWidth, child: children[i]),
            ],
          ],
        ),
      ),
    );
  }
}

/// Cards in rows of two on the page gutter (owner's home reference, 2 Dec 2026), the two cards of a row
/// equally tall (the taller one's height, measured); a lone last card keeps a half width, a single card
/// spans the row.
///
/// Tablets: rows of [tabletColumns] (portrait) / [wideColumns] (landscape) via [TabletRows]; a lone card
/// keeps its column width there.
class HomeTwoColumnGrid extends StatelessWidget {
  const HomeTwoColumnGrid({
    super.key,
    required this.children,
    this.gap = DsSpace.md,
    this.tabletColumns = 3,
    this.wideColumns = 4,
  });

  final List<Widget> children;
  final double gap;
  final int tabletColumns;
  final int wideColumns;

  /// Columns on this screen: 2 on phones, else [tablet] / [wide] by the screen width. Callers use it to
  /// decide how many cards to show (two rows).
  static int columnsFor(BuildContext context, {int tablet = 3, int wide = 4}) =>
      DsLayout.columns(context, phone: 2, tablet: tablet, wide: wide);

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    if (context.isTablet) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(kHomeGutter, 0, kHomeGutter, DsSpace.xs),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final columns = DsLayout.columns(
              context,
              phone: 2,
              tablet: tabletColumns,
              wide: wideColumns,
              width: constraints.maxWidth + 2 * kHomeGutter,
            );
            // Full rows only (no lone card under a full row); "View all" lists the rest.
            final shown = children.length > columns ? children.length - children.length % columns : children.length;
            return TabletRows(columns: columns, gap: gap, children: children.take(shown).toList());
          },
        ),
      );
    }
    return Padding(
      // 4dp below: room for the cards' shadow.
      padding: const EdgeInsets.fromLTRB(kHomeGutter, 0, kHomeGutter, DsSpace.xs),
      child: children.length == 1
          ? children.single
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < children.length; i += 2) ...[
                  if (i > 0) SizedBox(height: gap),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: children[i]),
                        SizedBox(width: gap),
                        Expanded(child: i + 1 < children.length ? children[i + 1] : const SizedBox.shrink()),
                      ],
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}

/// Tablet grids of product list tiles (picture, two-line name, price, Add pill on the right): the featured
/// and top-rated grids and the "Fresh arrivals" band. A list tile needs about a phone's width, so on
/// tablets the column count follows the width the grid really has, not the screen class: a 1024dp portrait
/// tablet keeps ~910dp beside the rail (two tiles, not three, which overflowed), a 7" 600dp tablet one.
/// A wide tile stops growing taller at a cap, so it gets no empty band under the price. Phones never use
/// this (their grids keep today's column count and aspect ratio).
abstract final class HomeListTileGrid {
  /// Narrowest list tile that fits the picture, name, price and Add pill without overflowing.
  static const double minTileWidth = 320;

  /// Columns for a grid [width] dp wide (the grid's own width, without its outer padding).
  static int columns(double width, {required double spacing, int max = 3}) =>
      DsLayout.gridColumnsFor(width, minTileWidth, spacing: spacing, min: 1, max: max);

  /// Height of one tile in a grid [width] dp wide with [columns] columns: the [aspect] (width / height)
  /// height, at most [maxExtent].
  static double extent(
    double width, {
    required int columns,
    required double spacing,
    required double aspect,
    required double maxExtent,
  }) {
    final tileWidth = (width - spacing * (columns - 1)) / columns;
    return math.min(tileWidth / aspect, maxExtent);
  }
}

/// Loading stand-in for a section heading (same 48dp row).
class HomeSectionHeaderSkeleton extends StatelessWidget {
  const HomeSectionHeaderSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: DsSize.tapTarget,
      child: Padding(
        padding: EdgeInsetsDirectional.only(start: kHomeGutter),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: DsSkeleton(width: 160, height: 18),
        ),
      ),
    );
  }
}
