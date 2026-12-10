import 'package:aasyou/config/design_tokens.dart';
import 'package:flutter/material.dart';

/// Colour family of a status / promo element.
enum DsTone { brand, success, warning, error, neutral }

/// Background and foreground of a [DsTone] in [ds].
({Color background, Color foreground}) dsToneColors(DsPalette ds, DsTone tone) => switch (tone) {
  DsTone.brand => (background: ds.surfaceTint, foreground: ds.brandText),
  DsTone.success => (background: ds.successSoft, foreground: ds.success),
  DsTone.warning => (background: ds.warningSoft, foreground: ds.warning),
  DsTone.error => (background: ds.errorSoft, foreground: ds.error),
  DsTone.neutral => (background: ds.surface, foreground: ds.textMuted),
};

/// Tinted promo / status card: icon (or a small illustration) · title + subtitle · chevron
/// (Paytm "Exclusive offer for You!"). For pending setup steps (KYC, delivery zone), offers, alerts.
///
/// ```dart
/// DsStatusCard(
///   icon: TablerIcons.id_badge_2,
///   title: 'Finish KYC',
///   subtitle: 'Upload PAN to get payouts',
///   tone: DsTone.warning,
///   onTap: openKyc,
/// )
/// ```
class DsStatusCard extends StatelessWidget {
  const DsStatusCard({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.leading,
    this.tone = DsTone.brand,
    this.onTap,
    this.margin,
  });

  final String title;
  final String? subtitle;

  /// Shown in a white circle in the tone colour; ignored when [leading] is given.
  final IconData? icon;

  /// A custom leading widget (illustration, image) instead of [icon].
  final Widget? leading;
  final DsTone tone;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final colors = dsToneColors(ds, tone);
    final lead = leading ??
        (icon == null
            ? null
            : Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: ds.surface, shape: BoxShape.circle),
                child: Icon(icon, color: colors.foreground, size: DsSize.icon),
              ));
    return Padding(
      padding: margin ?? EdgeInsets.zero,
      child: MergeSemantics(
        child: Semantics(
          button: onTap != null,
          child: Material(
            color: colors.background,
            borderRadius: DsRadius.cardAll,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 64),
                child: Padding(
                  padding: DsSpace.card,
                  child: Row(
                    children: [
                      if (lead != null) ...[lead, const SizedBox(width: DsSpace.md)],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(title, style: DsText.cardTitle(ds)),
                            if (subtitle != null) ...[
                              const SizedBox(height: 2),
                              Text(subtitle!, style: DsText.body(ds)),
                            ],
                          ],
                        ),
                      ),
                      if (onTap != null) ...[
                        const SizedBox(width: DsSpace.sm),
                        Icon(Icons.chevron_right_rounded, color: ds.textStrong),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
