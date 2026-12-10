import 'dart:math' as math;

import 'package:aasyou/config/design_tokens.dart';
import 'package:aasyou/widgets/ds/ds_breakpoints.dart';
import 'package:flutter/material.dart';

/// Page layout helpers (the tablet rule of the redesign): phones use the full width with 16dp side
/// padding; on wider screens the content is a centred [DsSize.maxContentWidth] (600dp) column, so cards,
/// forms and lists keep phone proportions instead of stretching. Use these instead of `UIUtils` sizes.
abstract final class DsLayout {
  /// Side padding that keeps content inside a centred column of at most [maxWidth] (never below
  /// [DsSpace.lg]). Good for scroll views, where wrapping the whole list would shrink its drag area:
  ///
  /// ```dart
  /// ListView(padding: DsLayout.pageInsets(context, top: DsSpace.md, bottom: DsSpace.xxl), children: ...)
  /// ```
  static double sidePadding(BuildContext context, {double maxWidth = DsSize.maxContentWidth}) {
    final width = MediaQuery.sizeOf(context).width;
    return math.max(DsSpace.lg, (width - maxWidth) / 2 + DsSpace.lg);
  }

  /// [sidePadding] left and right, plus [top] / [bottom].
  static EdgeInsets pageInsets(
    BuildContext context, {
    double top = 0,
    double bottom = 0,
    double maxWidth = DsSize.maxContentWidth,
  }) {
    final side = sidePadding(context, maxWidth: maxWidth);
    return EdgeInsets.fromLTRB(side, top, side, bottom);
  }

  /// True when the screen is wider than the content column (tablet / landscape).
  static bool isWide(BuildContext context) => MediaQuery.sizeOf(context).width > DsSize.maxContentWidth + 2 * DsSpace.lg;

  /// Adaptive grid columns. Phones (any orientation) always get [phone] - today's count. On a tablet the
  /// count follows the [width] the grid really has (pass `constraints.maxWidth` from a `LayoutBuilder`
  /// when the grid sits in a pane; defaults to the screen width): >= 840dp gets [wide], else [tablet].
  /// A missing value falls back to the next smaller one.
  ///
  /// ```dart
  /// final cols = DsLayout.columns(context, phone: 2, tablet: 3, wide: 4);          // products
  /// LayoutBuilder(builder: (context, c) =>
  ///     GridView.count(crossAxisCount: DsLayout.columns(context, phone: 2, tablet: 3, wide: 4, width: c.maxWidth), ...));
  /// ```
  static int columns(BuildContext context, {required int phone, int? tablet, int? wide, double? width}) {
    if (!context.isTablet) return phone;
    final w = width ?? MediaQuery.sizeOf(context).width;
    final t = tablet ?? phone;
    return w >= DsBreakpoint.expandedWidth ? (wide ?? t) : t;
  }

  /// How many tiles of at least [minTile] dp fit in [width] with [spacing] between them, clamped to
  /// [min]..[max]. Purely width-based (works in any pane); use it for tiles with a natural minimum size.
  ///
  /// ```dart
  /// LayoutBuilder(builder: (context, c) {
  ///   final cols = context.isTablet ? DsLayout.gridColumnsFor(c.maxWidth, 180, max: 6) : 2;
  ///   ...
  /// })
  /// ```
  static int gridColumnsFor(double width, double minTile, {double spacing = DsSpace.md, int min = 1, int? max}) {
    if (!width.isFinite || width <= 0 || minTile <= 0) return min;
    var n = ((width + spacing) / (minTile + spacing)).floor();
    if (n < min) n = min;
    if (max != null && n > max) n = max;
    return n;
  }

  /// Width cap for the current window: [compact] (default `double.infinity` = full width, today's phone
  /// layout) on phones, else [tablet]. Use with [DsContent] / [pageInsets]:
  /// `DsContent(maxWidth: DsLayout.capFor(context, tablet: DsSize.maxPageWidth), child: ...)`.
  static double capFor(BuildContext context, {required double tablet, double compact = double.infinity}) =>
      context.isTablet ? tablet : compact;
}

/// Caps [child] at [maxWidth] (default 600dp) and centres it; on a phone (not wider than the cap) it
/// changes nothing - the constraints pass straight through, so a body lays out exactly as before.
///
/// ```dart
/// body: DsContent(child: Form(child: Column(children: fields)))
/// ```
/// It only adds side space: heights pass through (a tight body stays tight, a bar keeps its own height),
/// and the widget tree is the same on phones and tablets (state survives a rotation). For a long
/// `ListView` you can instead use `padding: DsLayout.pageInsets(context)` so the side margins scroll too.
class DsContent extends StatelessWidget {
  const DsContent({
    super.key,
    required this.child,
    this.maxWidth = DsSize.maxContentWidth,
    this.padding = EdgeInsets.zero,
    this.alignment = Alignment.topCenter,
    this.shrinkHeight = false,
  });

  final Widget child;
  final double maxWidth;

  /// Extra padding inside the capped column.
  final EdgeInsetsGeometry padding;

  /// Only the horizontal part is used: centre (default), start or end of the wide screen.
  final AlignmentGeometry alignment;

  /// No effect any more (heights always pass through); kept so step-1 callers still compile.
  final bool shrinkHeight;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        var extra = 0.0;
        if (constraints.hasBoundedWidth && constraints.maxWidth > maxWidth) {
          extra = constraints.maxWidth - maxWidth;
        }
        final x = alignment.resolve(Directionality.of(context)).x; // -1 left .. 1 right
        final left = extra * (x + 1) / 2;
        return Padding(
          padding: EdgeInsets.only(left: left, right: extra - left).add(padding),
          child: child,
        );
      },
    );
  }
}

/// A redesigned sub-page: `ds.bg` background, an app bar (usually a `DsSubPageBar`), the body in a
/// centred [DsContent] column, an optional sticky bottom bar (`DsBottomBar`) and an optional floating
/// brand pill (`DsFloatingPillButton`, bottom centre).
///
/// ```dart
/// DsPage(
///   appBar: DsSubPageBar(title: l10n.brands),
///   body: ListView(padding: const EdgeInsets.symmetric(vertical: DsSpace.md), children: cards),
///   bottomBar: DsBottomBar(child: DsButton(label: l10n.save, onPressed: save)),
/// )
/// ```
class DsPage extends StatelessWidget {
  const DsPage({
    super.key,
    required this.body,
    this.appBar,
    this.bottomBar,
    this.floatingPill,
    this.backgroundColor,
    this.constrainBody = true,
    this.resizeToAvoidBottomInset,
  });

  final Widget body;
  final PreferredSizeWidget? appBar;

  /// Sticky bottom area (e.g. `DsBottomBar`); it is width-capped like the body.
  final Widget? bottomBar;

  /// Bottom-centre brand pill; give scroll content `DsFloatingPillButton.reservedHeight` bottom padding.
  final Widget? floatingPill;

  /// Defaults to [DsPalette.bg].
  final Color? backgroundColor;

  /// False lets the body use the full width (maps, full-bleed media); it then handles tablets itself.
  final bool constrainBody;
  final bool? resizeToAvoidBottomInset;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Scaffold(
      backgroundColor: backgroundColor ?? ds.bg,
      appBar: appBar,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      body: constrainBody ? DsContent(child: body) : body,
      bottomNavigationBar: bottomBar == null
          ? null
          : ColoredBox(color: ds.surface, child: DsContent(child: bottomBar!)),
      floatingActionButton: floatingPill,
      floatingActionButtonLocation: floatingPill == null ? null : FloatingActionButtonLocation.centerFloat,
    );
  }
}
