// The store page's category row (client mockup "dukan", Dec 2026: "All Products | Mobiles | Accessories |
// Cables ...", circled by the client) and the left / right swipe on the products that moves between those
// tabs ("Slide kar dete left right").
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// One horizontally scrollable row of category tabs; the selected one is brand text with a brand underline.
/// [labels] are shown as given (index 0 is "All products" on the store page). [selectedIndex] -1 underlines
/// none (several categories picked in the filter sheet). The selected tab scrolls into view when it changes.
class StoreCategoryTabs extends StatefulWidget {
  const StoreCategoryTabs({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// Row height (one 48dp tap target) plus its 1dp bottom divider.
  static const double height = DsSize.tapTarget + 1;

  @override
  State<StoreCategoryTabs> createState() => _StoreCategoryTabsState();
}

class _StoreCategoryTabsState extends State<StoreCategoryTabs> {
  final ScrollController _scroll = ScrollController();
  List<GlobalKey> _keys = const [];

  @override
  void initState() {
    super.initState();
    _syncKeys();
  }

  @override
  void didUpdateWidget(covariant StoreCategoryTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncKeys();
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _revealSelected());
    }
  }

  void _syncKeys() {
    if (_keys.length != widget.labels.length) {
      _keys = List.generate(widget.labels.length, (_) => GlobalKey());
    }
  }

  void _revealSelected() {
    final i = widget.selectedIndex;
    if (!mounted || i < 0 || i >= _keys.length) return;
    final tabContext = _keys[i].currentContext;
    if (tabContext == null) return;
    Scrollable.ensureVisible(
      tabContext,
      alignment: 0.5,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Semantics(
      container: true,
      label: AppLocalizations.of(context)?.storeCategoryTabsLabel,
      child: Container(
        height: StoreCategoryTabs.height,
        decoration: BoxDecoration(
          color: ds.surface,
          border: Border(bottom: BorderSide(color: ds.divider)),
        ),
        child: ListView.builder(
          controller: _scroll,
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: DsSpace.sm),
          itemCount: widget.labels.length,
          itemBuilder: (context, i) => _Tab(
            key: _keys[i],
            label: widget.labels[i],
            selected: i == widget.selectedIndex,
            onTap: () => widget.onSelected(i),
          ),
        ),
      ),
    );
  }
}

/// Landscape tablets: the same categories as a vertical list on the left of the products (one 48dp row per
/// category, the selected one brand text on brandSoft with a brand bar at its start edge).
class StoreCategoryPane extends StatelessWidget {
  const StoreCategoryPane({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// Width of the pane (without its 1dp divider).
  static const double width = 240;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Semantics(
      container: true,
      label: AppLocalizations.of(context)?.storeCategoryTabsLabel,
      child: ColoredBox(
        color: ds.surface,
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: DsSpace.sm),
          itemCount: labels.length,
          itemBuilder: (context, i) {
            final selected = i == selectedIndex;
            return Semantics(
              button: true,
              selected: selected,
              child: InkWell(
                onTap: () => onSelected(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  constraints: const BoxConstraints(minHeight: DsSize.tapTarget),
                  padding: const EdgeInsetsDirectional.fromSTEB(DsSpace.lg, DsSpace.sm, DsSpace.md, DsSpace.sm),
                  alignment: AlignmentDirectional.centerStart,
                  decoration: BoxDecoration(
                    color: selected ? ds.brandSoft : Colors.transparent,
                    border: BorderDirectional(
                      start: BorderSide(color: selected ? ds.brand : Colors.transparent, width: 3),
                    ),
                  ),
                  child: Text(
                    labels[i],
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.25,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? ds.brandText : ds.text,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: DsSpace.sm),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            constraints: const BoxConstraints(minHeight: DsSize.tapTarget, minWidth: DsSize.tapTarget),
            padding: const EdgeInsets.symmetric(horizontal: DsSpace.xs),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: selected ? ds.brand : Colors.transparent, width: 3),
              ),
            ),
            child: Text(
              label,
              maxLines: 1,
              style: TextStyle(
                fontSize: 14,
                height: 1.2,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? ds.brandText : ds.text,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Moves between category tabs with a left / right swipe on [child] (the products), while vertical drags keep
/// scrolling the page. A swipe right-to-left calls [onSwipe] with +1 (next tab), left-to-right with -1.
///
/// Only drags that start where [allowStart] says (e.g. below the tab row) count, and never within
/// [edgeWidth] of the screen's sides, where the iOS back swipe starts. When [enabled] is false nothing is
/// recognised at all (the detector stays in the tree, so turning it on keeps [child]'s state and scroll).
class StoreCategorySwipe extends StatelessWidget {
  const StoreCategorySwipe({
    super.key,
    required this.child,
    required this.onSwipe,
    this.allowStart,
    this.enabled = true,
  });

  final Widget child;
  final ValueChanged<int> onSwipe;
  final bool Function(Offset globalPosition)? allowStart;
  final bool enabled;

  /// A drag this long (logical px) or a fling this fast (px/s) switches the tab.
  static const double minDistance = 56;
  static const double minVelocity = 350;

  /// Left / right strips where a drag never switches tabs (the iOS back swipe is 20dp).
  static const double edgeWidth = 24;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    bool allowed(Offset p) =>
        enabled &&
        p.dx > edgeWidth && p.dx < width - edgeWidth && (allowStart?.call(p) ?? true);
    return RawGestureDetector(
      behavior: HitTestBehavior.translucent,
      gestures: {
        _SwipeRecognizer: GestureRecognizerFactoryWithHandlers<_SwipeRecognizer>(
          () => _SwipeRecognizer(debugOwner: this),
          (r) {
            r
              ..allowStart = allowed
              ..onStart = (_) {
                r.travelled = 0;
              }
              ..onUpdate = (d) {
                r.travelled += d.primaryDelta ?? 0;
              }
              ..onEnd = (d) {
                final velocity = d.primaryVelocity ?? 0;
                final travelled = r.travelled;
                if (travelled.abs() < minDistance && velocity.abs() < minVelocity) return;
                final direction = velocity.abs() >= minVelocity ? velocity.sign : travelled.sign;
                if (direction == 0) return;
                // Finger moving left (negative) = next tab, like turning a page.
                onSwipe(direction < 0 ? 1 : -1);
              };
          },
        ),
      },
      child: child,
    );
  }
}

class _SwipeRecognizer extends HorizontalDragGestureRecognizer {
  _SwipeRecognizer({super.debugOwner});

  bool Function(Offset globalPosition)? allowStart;

  /// Horizontal distance of the current drag (negative = leftwards).
  double travelled = 0;

  @override
  bool isPointerAllowed(PointerEvent event) =>
      super.isPointerAllowed(event) && (allowStart?.call(event.position) ?? true);
}
