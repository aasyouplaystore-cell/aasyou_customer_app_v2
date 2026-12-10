import 'package:aasyou/widgets/ds/ds_l10n.dart';
import 'package:aasyou/config/design_tokens.dart';
import 'package:aasyou/widgets/ds/ds_search_field.dart';
import 'package:flutter/material.dart';

/// Paytm-style home top bar: round avatar (left) · pill search (centre) · bell with unread badge (right).
/// No coloured app bar. Place it under a SafeArea (it does not add the status-bar inset itself).
///
/// ```dart
/// DsTopBar(
///   avatar: CustomNetworkImage(url: store.logo),
///   avatarSemanticLabel: 'Shop QR',
///   onAvatarTap: () => openStoreQrDrawer(context),
///   searchHint: 'Search orders, products',
///   onSearchTap: openSearch,
///   notificationCount: unread,
///   onNotificationsTap: () => context.push(AppRoutes.notifications),
/// )
/// ```
/// [middle] replaces the search pill (e.g. the shop name).
class DsTopBar extends StatelessWidget {
  const DsTopBar({
    super.key,
    this.avatar,
    this.onAvatarTap,
    required this.avatarSemanticLabel,
    this.searchHint,
    this.onSearchTap,
    this.middle,
    this.notificationCount = 0,
    this.onNotificationsTap,
    this.padding = const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.sm, DsSpace.sm, DsSpace.sm),
  });

  /// Content of the 40dp circle (an image); defaults to a shop icon on the soft brand fill.
  final Widget? avatar;
  final VoidCallback? onAvatarTap;
  final String avatarSemanticLabel;
  final String? searchHint;
  final VoidCallback? onSearchTap;
  final Widget? middle;

  /// Unread count on the bell; 0 hides the badge, above 99 shows "99+".
  final int notificationCount;

  /// Shows the bell when set.
  final VoidCallback? onNotificationsTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = context.l10n;
    final circle = ClipOval(
      child: SizedBox.square(
        dimension: DsSize.avatar,
        child: avatar ??
            ColoredBox(
              color: ds.brandSoft,
              child: Icon(Icons.storefront_outlined, color: ds.onBrandSoft, size: 22),
            ),
      ),
    );
    final bellLabel = notificationCount > 0
        ? '${l10n.notifications}, $notificationCount ${l10n.dsUnread}'
        : l10n.notifications;
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Semantics(
            button: onAvatarTap != null,
            label: avatarSemanticLabel,
            onTap: onAvatarTap,
            excludeSemantics: true,
            child: InkWell(
              onTap: onAvatarTap,
              customBorder: const CircleBorder(),
              child: SizedBox.square(dimension: DsSize.tapTarget, child: Center(child: circle)),
            ),
          ),
          const SizedBox(width: DsSpace.sm),
          Expanded(
            child: middle ?? DsSearchField(hint: searchHint, onTap: onSearchTap, readOnly: true),
          ),
          if (onNotificationsTap != null) ...[
            const SizedBox(width: DsSpace.xs),
            Semantics(
              button: true,
              label: bellLabel,
              onTap: onNotificationsTap,
              excludeSemantics: true,
              child: IconButton(
                onPressed: onNotificationsTap,
                iconSize: DsSize.icon,
                color: ds.textStrong,
                constraints: const BoxConstraints(minWidth: DsSize.tapTarget, minHeight: DsSize.tapTarget),
                icon: Badge(
                  isLabelVisible: notificationCount > 0,
                  backgroundColor: ds.brand,
                  textColor: ds.onBrand,
                  label: Text(notificationCount > 99 ? '99+' : '$notificationCount'),
                  child: const Icon(Icons.notifications_none_rounded),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
