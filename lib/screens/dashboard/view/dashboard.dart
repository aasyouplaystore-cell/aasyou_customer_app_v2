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
import '../../../router/app_routes.dart';
import '../../../services/location/location_service.dart';
import '../../scan_and_go/view/scan_and_go_page.dart';
import '../../../l10n/app_localizations.dart';
import '../../../services/cart_service.dart';
import '../../../utils/widgets/custom_toast.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// Bottom-nav item that is highlighted for shell branch [shellIndex]. The bottom nav has 4 items, but My
/// Orders is a 5th shell branch (index 4): in single-vendor mode it is the nav's 3rd item ("My Orders"); in
/// multi-vendor mode the Account page opens it, so Account (item 3) stays highlighted. Returning 4 there
/// failed BottomNavigationBar's currentIndex range assert.
///
/// Scan & Go is shell branch [kScanAndGoBranch] (5): no tab item is highlighted (-1); the bar's centre
/// circle shows it is open instead.
@visibleForTesting
int dashboardNavIndex(int shellIndex, {required bool singleVendor}) {
  if (shellIndex == 4) return singleVendor ? 2 : 3;
  if (shellIndex == kScanAndGoBranch) return -1;
  return shellIndex;
}

/// Shell branch of the Scan & Go tab (lib/router/app_routes.dart; appended after My Orders).
const int kScanAndGoBranch = 5;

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

  void _goScanAndGo() {
    _bottomNavController.forward();
    widget.navigationShell.goBranch(kScanAndGoBranch);
    setState(() => _currentIndex = -1);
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
          onScanAndGo: _goScanAndGo,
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
/// plugins). Phones and portrait tablets (compact / medium): the bottom bar of the owner's home design
/// (15 Dec 2026) - Home, Markets, a raised orange "Scan & Go" circle in the centre, Stores, Account - hidden
/// on scroll down. Landscape tablets (DsBreakpoint.expanded): the same 4 destinations - labels, icons and
/// selected index - in a NavigationRail on the left with the Scan & Go circle above them, and no
/// hide-on-scroll (the rail never covers content).
class DashboardNavScaffold extends StatelessWidget {
  const DashboardNavScaffold({
    super.key,
    required this.currentIndex,
    required this.singleVendor,
    required this.onDestinationSelected,
    required this.body,
    this.onScanAndGo,
    this.bottomNavAnimation = kAlwaysCompleteAnimation,
    this.onUserScroll,
  });

  /// Selected item (0..3), or -1 while Scan & Go is open; from [dashboardNavIndex].
  final int currentIndex;
  final bool singleVendor;
  final ValueChanged<int> onDestinationSelected;
  final Widget body;

  /// The centre "Scan & Go" button; defaults to going to [AppRoutes.scanAndGo] (the Scan & Go tab).
  final VoidCallback? onScanAndGo;

  /// 1 = bottom nav shown, 0 = hidden (scrolled away). Not used by the rail.
  final Animation<double> bottomNavAnimation;
  final bool Function(UserScrollNotification notification)? onUserScroll;

  @override
  Widget build(BuildContext context) {
    return context.isExpanded ? _rail(context) : _bottomNav(context);
  }

  VoidCallback _scan(BuildContext context) => onScanAndGo ?? () => GoRouter.of(context).go(AppRoutes.scanAndGo);

  Widget _bottomNav(BuildContext context) {
    final ds = context.ds;
    final media = MediaQuery.of(context);
    final safeBottom = media.padding.bottom;
    final keyboard = media.viewInsets.bottom;
    // The bar's solid part (the raised circle sticks out above it, over the page).
    final solid = DashboardBottomNav.barHeight + safeBottom;
    return Scaffold(
      backgroundColor: ds.bg,
      // The page runs under the bar so the raised Scan & Go circle sits over the page, not over a blank
      // band; the page itself stops at the bar's solid top (padding below), so nothing hides under the bar.
      extendBody: true,
      body: Builder(
        builder: (inner) => AnimatedBuilder(
          animation: bottomNavAnimation,
          builder: (context, child) => Padding(
            padding: EdgeInsets.only(
              bottom: ((solid - keyboard).clamp(0.0, solid)) * bottomNavAnimation.value,
            ),
            child: child,
          ),
          child: MediaQuery.removePadding(
            context: inner,
            removeBottom: true,
            // Listen to scroll notifications from any descendant page and hide / show the bottom nav.
            child: NotificationListener<UserScrollNotification>(
              onNotification: onUserScroll,
              child: body,
            ),
          ),
        ),
      ),
      // SizeTransition both slides the nav down and shrinks its slot.
      bottomNavigationBar: SizeTransition(
        sizeFactor: bottomNavAnimation,
        axisAlignment: -1,
        child: DashboardBottomNav(
          currentIndex: currentIndex,
          singleVendor: singleVendor,
          onDestinationSelected: onDestinationSelected,
          onScanAndGo: _scan(context),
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
              // The Scan & Go button plus four labelled destinations need about [_kRailMinHeight]; on a
              // shorter rail (keyboard up on a landscape tablet) the rail scrolls instead of overflowing.
              child: LayoutBuilder(builder: (context, box) {
                final short = box.maxHeight < _kRailMinHeight;
                final rail = NavigationRail(
                  key: const ValueKey('dashboard-rail'),
                  minWidth: DsSize.railWidth,
                  backgroundColor: ds.surface,
                  selectedIndex: currentIndex < 0 ? null : currentIndex,
                  onDestinationSelected: onDestinationSelected,
                  labelType: NavigationRailLabelType.all,
                  groupAlignment: -0.85,
                  leading: Padding(
                    padding: const EdgeInsets.only(top: DsSpace.sm, bottom: DsSpace.md),
                    child: _RailScanButton(onTap: _scan(context), selected: currentIndex < 0),
                  ),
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
                );
                if (!short) return rail;
                return SingleChildScrollView(
                  key: const ValueKey('dashboard-rail-scroll'),
                  child: SizedBox(height: _kRailMinHeight, child: rail),
                );
              }),
            ),
          ),
          VerticalDivider(width: 1, thickness: 1, color: ds.divider),
          Expanded(child: body),
        ],
      ),
    );
  }
}

/// The phone / portrait-tablet bottom bar (owner's home design, 15 Dec 2026): a white bar with rounded top
/// corners holding Home, Markets, Stores (single vendor: My Orders) and Account - the selected one on a
/// light-orange pill - and a raised orange "Scan & Go" circle in the middle that rises [scanRise] above the
/// bar. [currentIndex] / [onDestinationSelected] use the 4-item numbering (0..3) of [dashboardNavIndex];
/// [currentIndex] -1 = the Scan & Go tab is open (no item highlighted, the circle gets a ring).
class DashboardBottomNav extends StatelessWidget {
  const DashboardBottomNav({
    super.key,
    required this.currentIndex,
    required this.singleVendor,
    required this.onDestinationSelected,
    required this.onScanAndGo,
  });

  final int currentIndex;
  final bool singleVendor;
  final ValueChanged<int> onDestinationSelected;
  final VoidCallback onScanAndGo;

  /// Height of the white bar (without the system inset).
  static const double barHeight = 68;

  /// Diameter of the Scan & Go circle.
  static const double scanSize = 68;

  /// How far the circle rises above the bar.
  static const double scanRise = 20;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ds = context.ds;
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    final items = <({IconData icon, IconData activeIcon, String label})>[
      (icon: RemixIcons.home_smile_line, activeIcon: RemixIcons.home_smile_fill, label: l10n?.home ?? 'Home'),
      (icon: RemixIcons.community_line, activeIcon: RemixIcons.community_fill, label: l10n?.cmnMarkets ?? 'Markets'),
      if (singleVendor)
        (
          icon: HeroiconsOutline.shoppingCart,
          activeIcon: HeroiconsSolid.shoppingCart,
          label: l10n?.myOrders ?? 'My Orders'
        )
      else
        (
          icon: HeroiconsOutline.buildingStorefront,
          activeIcon: HeroiconsSolid.buildingStorefront,
          label: l10n?.stores ?? 'Stores'
        ),
      (icon: HeroiconsOutline.userCircle, activeIcon: HeroiconsSolid.userCircle, label: l10n?.account ?? 'Account'),
    ];
    Widget item(int index) => Expanded(
          child: _NavItem(
            icon: items[index].icon,
            activeIcon: items[index].activeIcon,
            label: items[index].label,
            selected: currentIndex == index,
            onTap: () => onDestinationSelected(index),
          ),
        );
    // Big system text must not break the bar.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: SizedBox(
        height: scanRise + barHeight + safeBottom,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              top: scanRise,
              child: Container(
                decoration: BoxDecoration(
                  color: ds.surface,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                  border: ds.isDark ? Border(top: BorderSide(color: ds.divider)) : null,
                  boxShadow: ds.isDark
                      ? null
                      : const [BoxShadow(color: Color(0x1A312E81), blurRadius: 18, offset: Offset(0, -4))],
                ),
                padding: EdgeInsets.only(bottom: safeBottom),
                child: Row(
                  children: [
                    item(0),
                    item(1),
                    // The circle's slot.
                    const SizedBox(width: scanSize + DsSpace.md),
                    item(2),
                    item(3),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Center(
                child: Semantics(
                  button: true,
                  selected: currentIndex < 0,
                  label: l10n?.navScanAndGo ?? 'Scan & Go',
                  excludeSemantics: true,
                  child: Material(
                    type: MaterialType.transparency,
                    shape: const CircleBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      key: const ValueKey('nav-scan-and-go'),
                      customBorder: const CircleBorder(),
                      onTap: onScanAndGo,
                      child: ScanAndGoBadge(size: scanSize, selected: currentIndex < 0),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One bottom-bar tab: icon over label; the selected one on a light-orange pill in the brand colour.
class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final dark = isDarkMode(context);
    final color = selected ? (dark ? ds.brandText : ds.brand) : (dark ? AppTheme.darkNavUnselected : ds.text);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            margin: const EdgeInsets.symmetric(horizontal: 2),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: ShapeDecoration(
              color: selected ? ds.brandSoft : Colors.transparent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(selected ? activeIcon : icon, size: 24, color: color),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                      color: color,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The Scan & Go circle at the top of the landscape-tablet rail, with its label under it.
/// Rail height that fits the Scan & Go button above four labelled destinations (they end at ~372dp
/// with the test font; the rest is slack for larger system text).
const double _kRailMinHeight = 440;

class _RailScanButton extends StatelessWidget {
  const _RailScanButton({required this.onTap, this.selected = false});

  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ds = context.ds;
    final label = l10n?.navScanAndGo ?? 'Scan & Go';
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        key: const ValueKey('rail-scan-and-go'),
        onTap: onTap,
        borderRadius: DsRadius.cardAll,
        child: Padding(
          padding: const EdgeInsets.all(DsSpace.xs),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ScanAndGoBadge(size: 52, showLabel: false, selected: selected),
              const SizedBox(height: 4),
              // Never wider than the rail.
              SizedBox(
                width: DsSize.railWidth - 2 * DsSpace.sm,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: ds.brandText),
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
