import 'package:flutter/material.dart';

import 'package:aasyou/widgets/ds/ds.dart';

/// Space above every home section (customer redesign, Dec 2026). Each section brings its own top gap and a
/// hidden section draws nothing, so gaps never stack up into dead white bands.
const double kHomeSectionGap = DsSpace.lg;

/// Side margin of the home page.
const double kHomeGutter = DsSpace.lg;

/// A home section heading: 18/w700 title on the page gutter with an optional "View all →" link (48dp).
/// Always 48dp tall, so every section's title sits at the same distance from its content.
class HomeSectionHeader extends StatelessWidget {
  const HomeSectionHeader({super.key, required this.title, this.onViewAll});

  final String title;
  final VoidCallback? onViewAll;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: DsSize.tapTarget),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: DsSectionHeader(
          title: title,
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
  const HomeSection({super.key, required this.title, required this.child, this.onViewAll});

  final String title;
  final VoidCallback? onViewAll;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: kHomeSectionGap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          HomeSectionHeader(title: title, onViewAll: onViewAll),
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
