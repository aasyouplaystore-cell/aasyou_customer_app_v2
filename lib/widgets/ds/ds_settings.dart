import 'package:aasyou/config/design_tokens.dart';
import 'package:aasyou/widgets/ds/ds_card.dart';
import 'package:flutter/material.dart';

/// One settings row (Paytm settings list): outline icon · title (16 w600) + muted subtitle · chevron.
///
/// ```dart
/// DsSettingsTile(icon: TablerIcons.wallet, title: 'Wallet', subtitle: 'Balance & withdrawals', onTap: ...)
/// ```
/// Put tiles in a [DsSettingsGroup]. Title and subtitle are read as one button; [tag] is a small pill
/// after the title (e.g. "New").
class DsSettingsTile extends StatelessWidget {
  const DsSettingsTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
    this.tag,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  /// Replaces the chevron (e.g. a Switch or a value text).
  final Widget? trailing;
  final String? tag;

  /// Error colour for icon and title (Logout, Delete account).
  final bool destructive;

  /// Start of the text column, for the inset dividers of [DsSettingsGroup].
  static const double textInset = DsSpace.lg + DsSize.icon + DsSpace.lg;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final titleColor = destructive ? ds.error : ds.textStrong;
    final trailingWidget = trailing ??
        (onTap != null ? Icon(Icons.chevron_right_rounded, color: ds.textMuted, size: DsSize.icon) : null);
    return MergeSemantics(
      child: Semantics(
        button: onTap != null,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: DsSpace.lg, vertical: DsSpace.md),
              child: Row(
                children: [
                  Icon(icon, size: DsSize.icon, color: destructive ? ds.error : ds.text),
                  const SizedBox(width: DsSpace.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                title,
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: titleColor),
                              ),
                            ),
                            if (tag != null) ...[
                              const SizedBox(width: DsSpace.sm),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: DsSpace.sm, vertical: 2),
                                decoration: BoxDecoration(color: ds.brandSoft, borderRadius: DsRadius.pillAll),
                                child: Text(
                                  tag!,
                                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: ds.onBrandSoft),
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(subtitle!, style: DsText.subtitle(ds)),
                        ],
                      ],
                    ),
                  ),
                  if (trailingWidget != null) ...[const SizedBox(width: DsSpace.sm), trailingWidget],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A white card of [DsSettingsTile]s with thin inset dividers and an optional title inside the card.
///
/// ```dart
/// DsSettingsGroup(title: 'Store management', children: [DsSettingsTile(...), DsSettingsTile(...)])
/// ```
class DsSettingsGroup extends StatelessWidget {
  const DsSettingsGroup({super.key, this.title, required this.children, this.margin});

  final String? title;
  final List<Widget> children;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return DsCard(
      margin: margin,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.lg, DsSpace.lg, DsSpace.xs),
              child: Semantics(header: true, child: Text(title!, style: DsText.sectionTitle(ds))),
            ),
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, indent: DsSettingsTile.textInset, color: ds.divider),
            children[i],
          ],
        ],
      ),
    );
  }
}
