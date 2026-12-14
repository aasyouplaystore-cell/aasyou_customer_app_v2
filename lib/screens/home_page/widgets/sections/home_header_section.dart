import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:heroicons_flutter/heroicons_flutter.dart';

import '../../../../bloc/user_cart_bloc/user_cart_bloc.dart';
import '../../../../bloc/user_cart_bloc/user_cart_state.dart';
import '../../../../config/helper.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../router/app_routes.dart';
import '../../../near_by_stores/view/nearyby_stores_page.dart';
import '../../../notification_page/bloc/notification_bloc.dart';
import 'home_section_frame.dart';
import 'home_top_address_section.dart';
import '../voice_search_sheet.dart';

import 'package:aasyou/widgets/ds/ds.dart';

/// Page background of the home (owner's home design, 15 Dec 2026): a very light lavender in light mode,
/// the normal page colour in dark mode.
Color homePageBackground(DsPalette ds) => ds.isDark ? ds.bg : const Color(0xFFF7F5FC);

/// Home header (owner's home design, 15 Dec 2026): the AasYou logo with the delivery location under it
/// ("📍 Chomu, Rajasthan ▾", opens the location sheet) and, on the right, the notification bell and the cart
/// as rounded white squares with their badges.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.onLocationChanged,
    required this.showNotifications,
  });

  /// See [HomeTopAddressSection.onLocationChanged]: the page refetches when the location changes.
  final ValueChanged<String?> onLocationChanged;

  /// The bell is for signed-in customers (guests have no notifications).
  final bool showNotifications;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(kHomeGutter, DsSpace.md, kHomeGutter, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  label: 'AasYou',
                  image: true,
                  child: Image.asset(
                    getAppLogoUrl(context),
                    height: 44,
                    fit: BoxFit.contain,
                    alignment: AlignmentDirectional.centerStart,
                    excludeFromSemantics: true,
                  ),
                ),
                HomeTopAddressSection(
                  textColor: null,
                  compact: true,
                  onLocationChanged: onLocationChanged,
                ),
              ],
            ),
          ),
          const SizedBox(width: DsSpace.sm),
          if (showNotifications) ...[
            BlocBuilder<NotificationBloc, NotificationState>(
              builder: (context, state) {
                final unread = state is NotificationLoaded ? state.unreadCount : 0;
                return HomeSquareButton(
                  icon: HeroiconsOutline.bell,
                  tooltip: l10n?.notifications ?? 'Notifications',
                  // The design's red dot: unread notifications exist.
                  dot: unread > 0,
                  onTap: () => GoRouter.of(context).push(AppRoutes.notifications),
                );
              },
            ),
            const SizedBox(width: DsSpace.md),
          ],
          BlocBuilder<CartBloc, CartState>(
            builder: (context, state) {
              final count = state is CartLoaded ? state.totalItems : 0;
              return HomeSquareButton(
                icon: HeroiconsOutline.shoppingCart,
                tooltip: l10n?.cart ?? 'Cart',
                count: count,
                onTap: () => GoRouter.of(context).push(AppRoutes.cart),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// A 52dp rounded white square with a line icon and an optional badge: a red dot ([dot]) or an orange
/// count bubble ([count] > 0, "9+" above nine).
class HomeSquareButton extends StatelessWidget {
  const HomeSquareButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.count = 0,
    this.dot = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final int count;
  final bool dot;

  static const double size = 52;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final label = count > 0 ? '$tooltip, $count' : tooltip;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Tooltip(
        message: tooltip,
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: ds.isDark
                        ? null
                        : const [BoxShadow(color: Color(0x14312E81), blurRadius: 14, offset: Offset(0, 4))],
                  ),
                  child: Material(
                    color: ds.surface,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: ds.isDark ? BorderSide(color: ds.divider, width: 0.5) : BorderSide.none,
                    ),
                    shadowColor: Colors.transparent,
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: onTap,
                      child: Icon(icon, size: 26, color: ds.textStrong),
                    ),
                  ),
                ),
              ),
              if (count > 0)
                PositionedDirectional(
                  top: -6,
                  end: -6,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: ds.brandAccent,
                      borderRadius: DsRadius.pillAll,
                      border: Border.all(color: ds.surface, width: 2),
                    ),
                    child: Text(
                      count > 9 ? '9+' : '$count',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        height: 1.1,
                      ),
                    ),
                  ),
                )
              else if (dot)
                PositionedDirectional(
                  top: 10,
                  end: 11,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: ds.brandAccent,
                      shape: BoxShape.circle,
                      border: Border.all(color: ds.surface, width: 1.5),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opens the home search: the shop search (Stores tab with its search box focused). Home searches shops,
/// not products (client 2026-11-19); products are searched inside a shop. With [query] (voice search) the
/// box is filled with it and searched instead of focused.
void openHomeSearch(BuildContext context, {String? query}) {
  NearbyStoresPage.pendingQuery = query;
  NearbyStoresPage.searchRequests.value++;
  GoRouter.of(context).push(AppRoutes.nearbyStores);
}

/// The home search bar's mic: listens ([showVoiceSearchSheet]) and opens the shop search with what was said.
Future<void> startHomeVoiceSearch(BuildContext context) async {
  final words = await showVoiceSearchSheet(context);
  if (words == null || words.trim().isEmpty || !context.mounted) return;
  openHomeSearch(context, query: words);
}

/// Home search bar (owner's home design, 15 Dec 2026): a rounded white pill, a violet magnifier,
/// "Search markets, stores, products..." and a mic at the right end. The bar opens the search; the mic searches
/// by voice (owner, 15 Dec 2026) and opens the same search with what was said.
class HomeSearchBar extends StatelessWidget {
  const HomeSearchBar({super.key, this.onTap, this.onMicTap});

  /// Defaults to [openHomeSearch].
  final VoidCallback? onTap;

  /// Defaults to [startHomeVoiceSearch].
  final VoidCallback? onMicTap;

  static const double height = 54;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context);
    final hint = l10n?.homeSearchPlaceholder ?? 'Search markets, stores, products…';
    final open = onTap ?? () => openHomeSearch(context);
    final iconColor = ds.accent;
    Widget bar = Container(
      height: height,
      decoration: BoxDecoration(
        color: ds.isDark ? ds.surfaceMuted : ds.surface,
        borderRadius: DsRadius.pillAll,
        border: ds.isDark ? Border.all(color: ds.divider, width: 0.5) : null,
        boxShadow: ds.isDark ? null : const [BoxShadow(color: Color(0x14312E81), blurRadius: 14, offset: Offset(0, 4))],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                button: true,
                label: hint,
                excludeSemantics: true,
                child: InkWell(
                  onTap: open,
                  borderRadius: const BorderRadiusDirectional.horizontal(start: Radius.circular(height / 2))
                      .resolve(Directionality.of(context)),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(start: DsSpace.lg + 2, end: DsSpace.sm),
                    child: Row(
                      children: [
                        Icon(TablerIcons.search, color: iconColor, size: 24),
                        const SizedBox(width: DsSpace.md),
                        Expanded(
                          child: Text(
                            hint,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: ds.textMuted),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Container(width: 1, height: 26, color: ds.divider),
            IconButton(
              tooltip: l10n?.homeVoiceSearch ?? 'Voice search',
              onPressed: onMicTap ?? () => startHomeVoiceSearch(context),
              icon: Icon(TablerIcons.microphone, color: iconColor, size: 24),
            ),
            const SizedBox(width: DsSpace.xs),
          ],
        ),
      ),
    );
    // Landscape tablets: a form-width bar, not one running across the whole page.
    if (context.isExpanded) {
      bar = Align(
        alignment: AlignmentDirectional.centerStart,
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: DsSize.maxFormWidth), child: bar),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(kHomeGutter, DsSpace.md, kHomeGutter, 0),
      child: bar,
    );
  }
}

/// Section heading of the 15 Dec 2026 home: a bold title (with an optional [leading] icon), a muted
/// [subtitle] under it and a light-orange "View all →" pill on the right.
class HomePillSectionHeader extends StatelessWidget {
  const HomePillSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.onViewAll,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final VoidCallback? onViewAll;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(kHomeGutter, 0, kHomeGutter, DsSpace.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  header: true,
                  child: Row(
                    children: [
                      if (leading != null) ...[leading!, const SizedBox(width: DsSpace.sm)],
                      Flexible(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: ds.textStrong,
                            height: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500, color: ds.textMuted, height: 1.3),
                  ),
                ],
              ],
            ),
          ),
          if (onViewAll != null) ...[
            const SizedBox(width: DsSpace.sm),
            _ViewAllPill(label: l10n?.dsViewAll ?? 'View all', onTap: onViewAll!),
          ],
        ],
      ),
    );
  }
}

class _ViewAllPill extends StatelessWidget {
  const _ViewAllPill({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final isLtr = Directionality.of(context) == TextDirection.ltr;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: ds.brandSoft,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: ds.onBrandSoft),
                  ),
                  const SizedBox(width: 4),
                  Icon(isLtr ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded, size: 18, color: ds.onBrandSoft),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
