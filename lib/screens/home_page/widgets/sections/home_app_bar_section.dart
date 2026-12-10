import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:heroicons_flutter/heroicons_flutter.dart';

import '../../../../bloc/user_cart_bloc/user_cart_bloc.dart';
import '../../../../bloc/user_cart_bloc/user_cart_state.dart';
import '../../../../router/app_routes.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/widgets/ds/ds.dart';

class HomeAppBarSection extends StatelessWidget {
  final bool canUseTabController;
  final double appBarOpacity;
  final Color? textColor;
  final Widget title;
  final Widget flexibleSpaceBackground;
  final Widget searchField;
  final Widget? tabBar;
  final Widget? notificationsAction;
  final bool isDarkMode;
  final Color? darkBackgroundColor;

  const HomeAppBarSection({
    super.key,
    required this.canUseTabController,
    required this.appBarOpacity,
    required this.textColor,
    required this.title,
    required this.flexibleSpaceBackground,
    required this.searchField,
    required this.isDarkMode,
    this.darkBackgroundColor,
    this.tabBar,
    this.notificationsAction,
  });

  /// Toolbar row: the delivery location (two lines) with the bell and cart on the same centre line.
  static const double toolbarHeight = 64;

  /// Search pill (48) + 12 below it.
  static const double searchBarHeight = 60;

  @override
  Widget build(BuildContext context) {
    // Landscape tablets: the search pill keeps a form width under the address instead of running across
    // the whole page.
    final Widget searchField = context.isExpanded
        ? Align(
            alignment: AlignmentDirectional.centerStart,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: DsSize.maxFormWidth),
              child: this.searchField,
            ),
          )
        : this.searchField;
    // Customer redesign: a fixed-height white header (location row + search pill), pinned. The bottom's
    // preferred size is its real height, so the location row never gets squeezed when the page scrolls.
    return SliverAppBar(
      expandedHeight: canUseTabController ? 210.0 : null,
      toolbarHeight: toolbarHeight,
      floating: false,
      pinned: true,
      centerTitle: false,
      titleSpacing: DsSpace.lg,
      // Flat white header; once scrolled it settles on the surface colour with a hairline.
      elevation: 0,
      scrolledUnderElevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shape: appBarOpacity < 0.5
          ? Border(bottom: BorderSide(color: context.ds.divider))
          : null,
      backgroundColor: Color.lerp(
        Colors.transparent,
        context.ds.surface,
        1 - appBarOpacity,
      ),
      automaticallyImplyLeading: false,
      title: title,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          color: isDarkMode ? darkBackgroundColor : null,
        ),
        child: FlexibleSpaceBar(
          background: flexibleSpaceBackground,
        ),
      ),
      actions: [
        if (notificationsAction != null) notificationsAction!,
        _buildCartAction(context),
        const SizedBox(width: DsSpace.sm),
      ],
      bottom: canUseTabController
          ? PreferredSize(
              preferredSize: const Size.fromHeight(86),
              child: Column(
                children: [
                  searchField,
                  const SizedBox(height: 6),
                  tabBar ?? const SizedBox(height: 80),
                ],
              ),
            )
          : PreferredSize(
              preferredSize: const Size.fromHeight(searchBarHeight),
              child: Padding(
                padding: const EdgeInsets.only(bottom: DsSpace.md),
                child: searchField,
              ),
            ),
    );
  }

  Widget _buildCartAction(BuildContext context) {
    return IconButton(
      tooltip: AppLocalizations.of(context)?.cart ?? 'Cart',
      onPressed: () {
        GoRouter.of(context).push(AppRoutes.cart);
      },
      icon: BlocBuilder<CartBloc, CartState>(
        builder: (context, state) {
          int itemCount = 0;
          if (state is CartLoaded) {
            itemCount = state.totalItems;
          }
          final bool showBadge = itemCount > 0;
          return Badge(
            isLabelVisible: showBadge,
            label: Text(
              itemCount > 9 ? '9+' : itemCount.toString(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w600,
                height: 1.0,
              ),
            ),
            // Owner's home reference: a brand badge on the cart.
            backgroundColor: context.ds.brand,
            textColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Icon(HeroiconsOutline.shoppingCart, color: textColor),
          );
        },
      ),
    );
  }
}
