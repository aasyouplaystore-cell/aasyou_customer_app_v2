import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';
import 'package:heroicons_flutter/heroicons_flutter.dart';
import 'package:aasyou/bloc/user_cart_bloc/user_cart_event.dart';
import 'package:aasyou/config/helper.dart';
import 'package:aasyou/config/notification_service.dart';
import 'package:aasyou/config/theme.dart';
import 'package:remixicon/remixicon.dart';
import '../../../bloc/user_cart_bloc/user_cart_bloc.dart';
import '../../../bloc/user_cart_bloc/user_cart_state.dart';
import '../../../services/location/location_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../../services/cart_service.dart';
import '../../../utils/widgets/custom_toast.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// Bottom-nav item that is highlighted for shell branch [shellIndex]. The bottom nav has 4 items, but My
/// Orders is a 5th shell branch (index 4): in single-vendor mode it is the nav's 3rd item ("My Orders"); in
/// multi-vendor mode the Account page opens it, so Account (item 3) stays highlighted. Returning 4 there
/// failed BottomNavigationBar's currentIndex range assert.
@visibleForTesting
int dashboardNavIndex(int shellIndex, {required bool singleVendor}) {
  if (shellIndex == 4) return singleVendor ? 2 : 3;
  return shellIndex;
}

class Dashboard extends StatefulWidget {
  final int index;
  final StatefulNavigationShell navigationShell;
  const Dashboard(
      {super.key, required this.index, required this.navigationShell});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard>
    with SingleTickerProviderStateMixin {
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  late int _currentIndex;
  DateTime? _lastBackPressed;

  /// Drives the hide-on-scroll animation for the bottom nav.
  late final AnimationController _bottomNavController;

  @override
  void initState() {
    super.initState();
    _currentIndex = _calculateCurrentIndex();
    _bottomNavController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
      value: 1.0, // start visible
    );
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/launcher_icon');
    DarwinInitializationSettings initializationSettingsDarwin =
        const DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    final InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
    );

    flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        log('Notification response received');
        if (response.payload != null) {
          try {
            log('User navigating from foreground notification tap');
            final Map<String, dynamic> data = jsonDecode(response.payload!);
            NotificationService.handleNotificationNavigation(data);
          } catch (e) {
            log('Error parsing notification payload: ${e.runtimeType}');
          }
        }
      },
    );

    // Debug: Print stored location
    final storedLocation = LocationService.getStoredLocation();
    if (storedLocation != null) {
      // customer-app-11: do not log the customer's stored address.
      log('Stored location present');
    } else {
      log('No location stored in Hive');
    }
  }

  int _calculateCurrentIndex() => dashboardNavIndex(
        widget.navigationShell.currentIndex,
        singleVendor: AppHelpers.systemVendorTypeIsSingle,
      );

  void _goBranch(int index) {
    // Always reveal the bottom nav when user switches tabs — they'd expect
    _bottomNavController.forward();

    if (index == 2) {
      if (AppHelpers.systemVendorTypeIsSingle) {
        widget.navigationShell.goBranch(4);
        _currentIndex = 2;
        setState(() {});
        return;
      }
    }

    widget.navigationShell.goBranch(index);
    _currentIndex = index;
    setState(() {});
    context.read<CartBloc>().add(LoadCart());
  }

  /// Reacts to any vertical scroll anywhere inside the shell body and.
  bool _handleScrollNotification(UserScrollNotification notification) {
    // Ignore horizontal scrolls (carousels, TabBarViews, etc).
    if (notification.metrics.axis != Axis.vertical || _currentIndex == 3) return false;

    switch (notification.direction) {
      case ScrollDirection.reverse:
        // User is scrolling DOWN → hide.
        if (_bottomNavController.status != AnimationStatus.dismissed &&
            _bottomNavController.status != AnimationStatus.reverse) {
          _bottomNavController.reverse();
        }
        break;
      case ScrollDirection.forward:
        // User is scrolling UP → show.
        if (_bottomNavController.status != AnimationStatus.completed &&
            _bottomNavController.status != AnimationStatus.forward) {
          _bottomNavController.forward();
        }
        break;
      case ScrollDirection.idle:
        break;
    }
    return false;
  }

  Future<void> _handleBack(BuildContext context) async {
    if (widget.index != 0) {
      _goBranch(0);
      return;
    }

    final now = DateTime.now();
    if (_lastBackPressed == null ||
        now.difference(_lastBackPressed!) > const Duration(seconds: 2)) {
      _lastBackPressed = now;
      ToastManager.show(
        context: context,
        message: AppLocalizations.of(context)?.pressAgainToExitTheApp ??
            'Press again to exit the app',
      );
      return;
    }

    SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    _currentIndex = _calculateCurrentIndex();
    final l10n = AppLocalizations.of(context);
    return BlocListener<CartBloc, CartState>(
      listener: (context, state) {
        if (state is CartLoaded) {
          if (state.errorMessage != null) {
            ToastManager.show(
              context: context,
              message: state.errorMessage ??
                  l10n?.cmnFailedToAddItemToCart ??
                  'Failed to add item to cart',
              type: ToastType.error,
            );
          }
        }
        // context.read<GetUserCartBloc>().add(FetchUserCart());
        CartService.triggerCartAnimationOnFirstAdd(context, state);
      },
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (bool didPop, Object? result) async {
          if (didPop) return;
          await _handleBack(context);
        },
        child: DashboardNavScaffold(
          currentIndex: _currentIndex,
          singleVendor: AppHelpers.systemVendorTypeIsSingle,
          onDestinationSelected: _goBranch,
          bottomNavAnimation: _bottomNavController,
          onUserScroll: _handleScrollNotification,
          body: widget.navigationShell,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _bottomNavController.dispose();
    super.dispose();
  }
}

/// The Dashboard's scaffold around the shell body (separate so tests can pump it without the app's
/// plugins). Phones and portrait tablets (compact / medium): today's bottom nav, hidden on scroll down.
/// Landscape tablets (DsBreakpoint.expanded): the same 4 destinations - labels, icons and selected index
/// - in a NavigationRail on the left, with no hide-on-scroll (the rail never covers content).
class DashboardNavScaffold extends StatelessWidget {
  const DashboardNavScaffold({
    super.key,
    required this.currentIndex,
    required this.singleVendor,
    required this.onDestinationSelected,
    required this.body,
    this.bottomNavAnimation = kAlwaysCompleteAnimation,
    this.onUserScroll,
  });

  /// Selected item (0..3), from [dashboardNavIndex].
  final int currentIndex;
  final bool singleVendor;
  final ValueChanged<int> onDestinationSelected;
  final Widget body;

  /// 1 = bottom nav shown, 0 = hidden (scrolled away). Not used by the rail.
  final Animation<double> bottomNavAnimation;
  final bool Function(UserScrollNotification notification)? onUserScroll;

  @override
  Widget build(BuildContext context) {
    return context.isExpanded ? _rail(context) : _bottomNav(context);
  }

  Widget _bottomNav(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ds = context.ds;
    return Scaffold(
      // Listen to scroll notifications from any descendant page and hide / show the bottom nav.
      body: NotificationListener<UserScrollNotification>(
        onNotification: onUserScroll,
        child: body,
      ),
      // SizeTransition both slides the nav down and shrinks its slot.
      bottomNavigationBar: SizeTransition(
        sizeFactor: bottomNavAnimation,
        axisAlignment: -1,
        child: Container(
          height: AppHelpers.bottomNavBarHeight,
          decoration: BoxDecoration(
            color: ds.surface,
            border: Border(
              top: BorderSide(
                color: ds.divider,
                width: 1.0,
              ),
            ),
          ),
          // Customer redesign: white bar, brand active item with a soft pill behind its icon.
          child: BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              currentIndex: currentIndex,
              backgroundColor: ds.surface,
              elevation: 0,
              selectedItemColor: isDarkMode(context) ? ds.brandText : ds.brand,
              unselectedItemColor: isDarkMode(context)
                  ? AppTheme.darkNavUnselected // customer-app-15
                  : ds.textMuted,
              unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
              selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
              onTap: onDestinationSelected,
              items: [
                BottomNavigationBarItem(
                  icon: _navIcon(context, RemixIcons.home_smile_line),
                  activeIcon: _navIcon(context, RemixIcons.home_smile_fill, active: true),
                  label: l10n?.home ?? 'Home',
                ),
                BottomNavigationBarItem(
                  icon: _navIcon(context, RemixIcons.community_line),
                  activeIcon: _navIcon(context, RemixIcons.community_fill, active: true),
                  label: l10n?.cmnMarkets ?? 'Markets',
                ),
                if (singleVendor)
                  BottomNavigationBarItem(
                    icon: _navIcon(context, HeroiconsOutline.shoppingCart),
                    activeIcon: _navIcon(context, HeroiconsSolid.shoppingCart, active: true),
                    label: l10n?.myOrders ?? 'My Orders',
                  )
                else
                  BottomNavigationBarItem(
                    icon: _navIcon(context, HeroiconsOutline.buildingStorefront),
                    activeIcon: _navIcon(context, HeroiconsSolid.buildingStorefront, active: true),
                    label: l10n?.stores ?? 'Stores',
                  ),
                BottomNavigationBarItem(
                  icon: _navIcon(context, HeroiconsOutline.userCircle),
                  activeIcon: _navIcon(context, HeroiconsSolid.userCircle, active: true),
                  label: l10n?.account ?? 'Account',
                ),
              ]),
        ),
      ),
    );
  }

  Widget _rail(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ds = context.ds;
    final dark = isDarkMode(context);
    final selected = dark ? ds.brandText : ds.brand;
    final unselected = dark ? AppTheme.darkNavUnselected : ds.textMuted;
    NavigationRailDestination dest(IconData icon, IconData activeIcon, String label) => NavigationRailDestination(
          icon: Icon(icon, size: 24),
          selectedIcon: Icon(activeIcon, size: 24),
          label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        );
    return Scaffold(
      backgroundColor: ds.bg,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: ds.surface,
            child: SafeArea(
              right: false,
              child: NavigationRail(
                key: const ValueKey('dashboard-rail'),
                minWidth: DsSize.railWidth,
                backgroundColor: ds.surface,
                selectedIndex: currentIndex,
                onDestinationSelected: onDestinationSelected,
                labelType: NavigationRailLabelType.all,
                groupAlignment: -0.85,
                useIndicator: true,
                indicatorColor: ds.brandSoft,
                selectedIconTheme: IconThemeData(color: selected, size: 24),
                unselectedIconTheme: IconThemeData(color: unselected, size: 24),
                selectedLabelTextStyle: TextStyle(
                    fontFamily: AppTheme.fontFamily, fontWeight: FontWeight.w700, fontSize: 12, color: selected),
                unselectedLabelTextStyle: TextStyle(
                    fontFamily: AppTheme.fontFamily, fontWeight: FontWeight.w500, fontSize: 12, color: unselected),
                destinations: [
                  dest(RemixIcons.home_smile_line, RemixIcons.home_smile_fill, l10n?.home ?? 'Home'),
                  dest(RemixIcons.community_line, RemixIcons.community_fill, l10n?.cmnMarkets ?? 'Markets'),
                  if (singleVendor)
                    dest(HeroiconsOutline.shoppingCart, HeroiconsSolid.shoppingCart, l10n?.myOrders ?? 'My Orders')
                  else
                    dest(HeroiconsOutline.buildingStorefront, HeroiconsSolid.buildingStorefront,
                        l10n?.stores ?? 'Stores'),
                  dest(HeroiconsOutline.userCircle, HeroiconsSolid.userCircle, l10n?.account ?? 'Account'),
                ],
              ),
            ),
          ),
          VerticalDivider(width: 1, thickness: 1, color: ds.divider),
          Expanded(child: body),
        ],
      ),
    );
  }

  /// Nav icon; the active one sits on a soft brand pill (Paytm / vendor app bottom bar).
  Widget _navIcon(BuildContext context, IconData icon, {bool active = false}) {
    if (!active) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Icon(icon, size: 24),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      decoration: ShapeDecoration(color: context.ds.brandSoft, shape: const StadiumBorder()),
      child: Icon(icon, size: 24),
    );
  }
}
