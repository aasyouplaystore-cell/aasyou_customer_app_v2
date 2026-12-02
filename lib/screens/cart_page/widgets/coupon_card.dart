import 'package:flutter/material.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/widgets/ds/ds_l10n.dart';

/// One coupon as a ticket: a soft offer tile, the saving in green, the description, a dashed cut line and
/// the code with an Apply pill (a green "Applied" mark once collected). [onTap] is the Apply action.
class CouponCard extends StatelessWidget {
  /// The headline: what the coupon saves ("Save ₹50"); the description when the saving is unknown.
  final String title;

  /// The description under the headline (hidden when it repeats [title]).
  final String subtitle;
  final String couponCode;
  final bool isCollected;
  final bool isLoading;
  final VoidCallback? onTap;

  /// Small print under the code ("Min. order ₹499 · Valid till 31 Dec 2026").
  final String? footnote;

  const CouponCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.couponCode,
    this.isCollected = false,
    this.isLoading = false,
    this.onTap,
    this.footnote,
  });

  void _handleTap() {
    if (isLoading) return;
    if (onTap != null) onTap!();
  }

  static const double _notch = 20;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final showDescription = subtitle.isNotEmpty && subtitle != title;
    final hasFootnote = footnote != null && footnote!.isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: DsSpace.md),
      decoration: BoxDecoration(
        borderRadius: DsRadius.cardAll,
        boxShadow: DsShadow.card(ds),
      ),
      child: Material(
        color: ds.surface,
        borderRadius: DsRadius.cardAll,
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  DsSpace.lg, DsSpace.lg, DsSpace.lg, DsSpace.lg),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: ds.brandSoft,
                        borderRadius: DsRadius.tileAll,
                      ),
                      child: Icon(Icons.local_offer_outlined,
                          size: 24, color: ds.onBrandSoft),
                    ),
                  ),
                  const SizedBox(width: DsSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: DsText.cardTitle(ds).copyWith(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: showDescription ? ds.success : ds.textStrong,
                          ),
                        ),
                        if (showDescription) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: DsText.subtitle(ds),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // The ticket's cut line with a notch on each side.
            SizedBox(
              height: _notch,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: _notch / 2 + DsSpace.sm),
                    child: CustomPaint(
                      size: const Size(double.infinity, 1),
                      painter: _DashedLinePainter(color: ds.fieldBorder),
                    ),
                  ),
                  Positioned(
                    left: -_notch / 2,
                    child: _Notch(color: ds.bg),
                  ),
                  Positioned(
                    right: -_notch / 2,
                    child: _Notch(color: ds.bg),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  DsSpace.lg, DsSpace.sm, DsSpace.lg, DsSpace.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Semantics(
                            label: couponCode,
                            child: CustomPaint(
                              painter:
                                  _DashedBorderPainter(color: ds.brandText),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: DsSpace.md + 2,
                                    vertical: DsSpace.sm),
                                decoration: BoxDecoration(
                                  color: ds.brandSoft,
                                  borderRadius: DsRadius.tileAll,
                                ),
                                child: Text(
                                  couponCode,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.2,
                                    color: ds.onBrandSoft,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: DsSpace.md),
                      _buildAction(context),
                    ],
                  ),
                  if (hasFootnote) ...[
                    const SizedBox(height: DsSpace.md),
                    Text(footnote!, style: DsText.caption(ds)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAction(BuildContext context) {
    final ds = context.ds;
    final l10n = context.l10n;
    if (isCollected) {
      // Collected: a green "Applied" mark, not tappable.
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle_rounded, size: 20, color: ds.success),
          const SizedBox(width: DsSpace.xs + 2),
          Text(
            l10n.shopApplied,
            style: TextStyle(
                fontSize: 14, fontWeight: FontWeight.w700, color: ds.success),
          ),
        ],
      );
    }
    return DsButton(
      label: l10n.apply,
      expand: false,
      height: 44,
      loading: isLoading,
      onPressed: isLoading ? null : _handleTap,
    );
  }
}

class _Notch extends StatelessWidget {
  const _Notch({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: CouponCard._notch,
      height: CouponCard._notch,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  _DashedLinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    const dash = 6.0;
    const gap = 5.0;
    var x = 0.0;
    while (x < size.width) {
      canvas.drawLine(
          Offset(x, 0), Offset((x + dash).clamp(0, size.width), 0), paint);
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) =>
      oldDelegate.color != color;
}

/// A dashed rounded outline around the code chip.
class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    const dash = 4.0;
    const gap = 3.0;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Offset.zero & size,
        const Radius.circular(DsRadius.tile),
      ));
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + dash).clamp(0, metric.length).toDouble();
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance = end + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color;
}
