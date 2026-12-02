import 'package:aasyou/config/design_tokens.dart';
import 'package:flutter/material.dart';

/// Loading placeholder block: `ds.divider` grey with a calm sweep (static when the system asks for
/// reduced motion). Hidden from screen readers; announce loading once on the page instead.
///
/// ```dart
/// DsSkeleton(width: 160, height: 16)                 // a text line (radius 8)
/// DsSkeleton.circle(size: 44)                        // an avatar / icon tile
/// DsSkeleton(width: double.infinity, height: 48, borderRadius: DsRadius.pillAll)   // a button
/// ```
class DsSkeleton extends StatefulWidget {
  const DsSkeleton({super.key, required this.width, required this.height, this.borderRadius});

  /// A round placeholder of [size].
  const DsSkeleton.circle({super.key, required double size})
    : width = size,
      height = size,
      borderRadius = const BorderRadius.all(Radius.circular(999));

  final double width;
  final double height;

  /// Defaults to radius 8 (a text line).
  final BorderRadius? borderRadius;

  @override
  State<DsSkeleton> createState() => _DsSkeletonState();
}

class _DsSkeletonState extends State<DsSkeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final base = ds.divider;
    final highlight = ds.isDark ? ds.fieldBorder : ds.bg;
    final radius = widget.borderRadius ?? const BorderRadius.all(Radius.circular(DsSpace.sm));
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value * 3 - 1; // -1 .. 2: the band enters left and leaves right
          return Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              borderRadius: radius,
              color: base,
              gradient: _controller.isAnimating
                  ? LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [base, highlight, base],
                      stops: [(t - 0.3).clamp(0.0, 1.0), t.clamp(0.0, 1.0), (t + 0.3).clamp(0.0, 1.0)],
                    )
                  : null,
            ),
          );
        },
      ),
    );
  }
}
