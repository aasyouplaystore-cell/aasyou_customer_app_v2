import 'package:flutter/material.dart';

/// Window classes of the tablet layouts (docs/CUSTOMER-TABLET-2026-12.md). One source of truth:
///
/// * [compact]  - shortest side < 600dp: every phone in any orientation. Today's layout, unchanged.
/// * [medium]   - a tablet (shortest side >= 600) narrower than 840dp, e.g. 800x1280 portrait.
///                Keeps the bottom nav; content capped and centred, grids get more columns.
/// * [expanded] - a tablet at least 840dp wide, e.g. 1280x800 landscape. NavigationRail, two-pane screens.
///
/// ```dart
/// switch (context.dsBreakpoint) { DsBreakpoint.compact => phone(), DsBreakpoint.medium => ..., ... }
/// if (context.isTablet) ...        // medium or expanded
/// if (context.isExpanded) ...      // two-pane / rail
/// ```
enum DsBreakpoint {
  compact,
  medium,
  expanded;

  /// Shortest side at or above which the device is a tablet.
  static const double tabletShortestSide = 600;

  /// Tablet width at or above which the layout is [expanded].
  static const double expandedWidth = 840;

  /// The class of a window of logical [size].
  static DsBreakpoint of(Size size) {
    if (size.shortestSide < tabletShortestSide) return DsBreakpoint.compact;
    return size.width >= expandedWidth ? DsBreakpoint.expanded : DsBreakpoint.medium;
  }

  bool get isTablet => this != DsBreakpoint.compact;
}

extension DsBreakpointContext on BuildContext {
  /// The window class of the whole screen (MediaQuery size; rebuilds on rotation only).
  DsBreakpoint get dsBreakpoint => DsBreakpoint.of(MediaQuery.sizeOf(this));

  /// Medium or expanded (shortest side >= 600). Phones are never tablets, even in landscape.
  bool get isTablet => dsBreakpoint.isTablet;

  /// A tablet at least 840dp wide: rail navigation and two-pane screens.
  bool get isExpanded => dsBreakpoint == DsBreakpoint.expanded;
}

