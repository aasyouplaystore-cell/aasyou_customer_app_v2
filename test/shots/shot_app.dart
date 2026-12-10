// The real customer app around one screen, for the screenshot harness (test/support/shot_harness.dart).
//
// [ShotApp] mirrors lib/main.dart's MyApp: the real `globalBlocProviders()` from a fresh get_it locator
// (`setupLocator()`), CartStateListener, ThemeSwitcher + ThemeSwitcherProvider, ThemeBloc / LanguageBloc
// builders, ScreenUtilInit (design size from screenUtilDesignSize, like the app), the bottom SafeArea, and MaterialApp.router
// with AppTheme.lightTheme / darkTheme, FToastBuilder and AppLocales.delegates. The router is a fresh
// GoRouter over the app's own route table (MyAppRoute.router.configuration.routes), so tab screens open
// inside the real Dashboard shell (bottom nav) and every other screen is its real page.
// Not mirrored: AppStartupListener (FCM permission + store-referral start-up, nothing visible) and the
// Crashlytics / bloc-observer wiring of main().
//
// Data: the app's blocs build their own repositories, which all call the static Dio in
// lib/config/api_base_helper.dart; [ShotWorld] installs the fake network (test/support/shot_http.dart)
// with the canned responses of fixtures.dart, so every bloc runs its real code. Images come from
// ShotAssetBundle (test/support/shot_images.dart). Hive lives in a temp dir, seeded with a logged-in
// customer, a Jaipur delivery location, a selected address and the settings (INR, ₹).
//
// Adding a screen: add a [ShotScreen] value (shot name, route, optional `extra` like the app passes when it
// navigates there, optional tall size), and fixtures for any endpoint it calls (fixtures.dart). Nothing
// else changes.
import 'dart:async';
import 'dart:io';

import 'package:aasyou/bloc/language_bloc/language_bloc.dart';
import 'package:aasyou/bloc/theme_bloc/theme_bloc.dart';
import 'package:aasyou/config/app_locales.dart';
import 'package:aasyou/config/dependency_injection_container.dart';
import 'package:aasyou/config/global.dart';
import 'package:aasyou/config/global_bloc_providers.dart';
import 'package:aasyou/config/global_keys.dart';
import 'package:aasyou/config/helper.dart';
import 'package:aasyou/config/settings_data_instance.dart';
import 'package:aasyou/config/theme.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/model/recent_product_model/recent_product_model.dart';
import 'package:aasyou/model/selected_address/selected_address_model.dart';
import 'package:aasyou/model/settings_model/settings_model.dart';
import 'package:aasyou/model/user_cart_model/cart_addon.dart';
import 'package:aasyou/model/user_cart_model/cart_sync_action.dart';
import 'package:aasyou/model/user_cart_model/user_cart.dart';
import 'package:aasyou/model/user_data_model/user_data_model.dart';
import 'package:aasyou/model/user_location/user_location_model.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/screens/address_list_page/model/get_address_list_model.dart';
import 'package:aasyou/screens/policies/view/app_policies_page.dart';
import 'package:aasyou/services/address/selected_address_hive.dart';
import 'package:aasyou/services/location/user_location_hive.dart';
import 'package:aasyou/utils/theme_switcher_provider.dart';
import 'package:aasyou/utils/widgets/cache_manager.dart';
import 'package:aasyou/widgets/cart_state_listener.dart';
import 'package:animated_theme_switcher/animated_theme_switcher.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../support/shot_harness.dart';
import '../support/shot_http.dart';
import '../support/shot_images.dart';
import '../support/shot_platform.dart';
import 'fixtures.dart';
import 'fixtures_b1.dart';
import 'fixtures_catalog.dart';
import 'fixtures_sweep.dart';

/// The shot screens: file name, route and the `extra` the app passes when it navigates there.
/// Tab screens (home, account, ...) open inside the Dashboard shell with the bottom nav.
enum ShotScreen {
  home('home', AppRoutes.home),
  homeFull('home-full', AppRoutes.home, size: kShotTallSize),
  categoryProducts('category-products', AppRoutes.productListing, extra: {
    'type': 'category',
    'identifier': 'atta-rice-dal',
    'title': 'Atta, Rice & Dal',
    'logo': 'shots/img/cat-atta.png',
    'totalProduct': '88',
  }),
  productDetails('product-details', AppRoutes.productDetailPage, extra: {
    'productSlug': 'aashirvaad-shudh-chakki-atta-5kg',
    'title': 'Aashirvaad Shudh Chakki Atta 5 kg',
    'mainImage': 'shots/img/atta.png',
  }),
  cart('cart', AppRoutes.cart),
  cartFull('cart-full', AppRoutes.cart, size: kShotTallSize),
  account('account', AppRoutes.account),
  login('login', AppRoutes.mobileOtpLoginPage, extra: {'isDirectLogin': true, 'isUpdate': false}),
  otp('otp', AppRoutes.otpVerification, extra: {
    'phoneNumber': '+91 98290 12345',
    'verificationId': 'shot-verification',
    'userNumber': '9829012345',
    'countryCode': '+91',
    'isoCode': 'IN',
    'isLogin': true,
  }),
  orders('orders', AppRoutes.myOrders),
  orderDetails('order-details', AppRoutes.orderDetail, extra: {'order-slug': 'ord-30512'}),
  store('store', AppRoutes.nearbyStoreDetails,
      extra: {'store-slug': 'sharma-kirana-store', 'store-name': 'Sharma Kirana Store'}),
  search('search', AppRoutes.search),
  wallet('wallet', AppRoutes.wallet),
  checkoutAddress('checkout-address', AppRoutes.addressList),
  payment('payment', AppRoutes.paymentOptions, extra: {'totalAmount': 695.0}),
  orderSuccess('order-success', AppRoutes.orderSuccess, extra: {
    'address': 'B-42, Shanti Nagar, Near Hanuman Mandir, C-Scheme, Jaipur 302001',
    'addressType': 'home',
    'orderSlug': 'ord-30512',
  }),
  // B1 (product details + add sheets). The sheets (variant-sheet, addon-sheet, customisations-sheet) are shot by
  // b1_shots_test.dart on top of productDetailsFull.
  productDetailsFull('product-details-full', AppRoutes.productDetailPage, size: kShotTallSize, extra: {
    'productSlug': kB1RichSlug,
    'title': 'Aashirvaad Shudh Chakki Atta 5 kg',
    'mainImage': 'shots/img/atta.png',
  }),
  productDetailsAdd('product-details-add', AppRoutes.productDetailPage, extra: {
    'productSlug': 'amul-taaza-toned-milk-1l',
    'title': 'Amul Taaza Toned Milk 1 L',
    'mainImage': 'shots/img/milk.png',
  }),
  reviewsList('reviews-list', AppRoutes.reviewRatingPage, extra: <String, String>{
    'productSlug': 'aashirvaad-shudh-chakki-atta-5kg',
  }),
  faqList('faq-list', AppRoutes.faqPage, extra: <String, String>{'productSlug': kB1RichSlug}),
  // B5 (account, wallet, payment, promo)
  accountFull('account-full', AppRoutes.account, size: kShotTallSize),
  userProfile('user-profile', AppRoutes.userProfile, settleRounds: 12),
  addMoney('add-money', AppRoutes.addMoney),
  transactions('transactions', AppRoutes.transactions),
  orderTransactions('order-transactions', AppRoutes.orderTransactionsPage),
  referAndEarn('refer', AppRoutes.referAndEarnPage),
  khata('khata', AppRoutes.meraKhata),
  khataPassbook('khata-passbook', AppRoutes.khataPassbook, extra: {'id': 1, 'storeName': 'Sharma Kirana Store'}),
  notifications('notifications', AppRoutes.notifications),
  promoCodes('promo-codes', AppRoutes.promoCode, extra: {'cartAmount': 695.0, 'deliveryCharges': 20.0}),
  support('support', AppRoutes.supportPage),
  policy('policy', AppRoutes.policyPage, extra: {'policy-type': PolicyType.privacyPolicy}),
  // B3 (orders and tracking)
  orderDetailsFull('order-details-full', AppRoutes.orderDetail, extra: {'order-slug': 'ord-30512'}, size: kShotTallSize),
  orderDetailsDelivered('order-details-delivered', AppRoutes.orderDetail,
      extra: {'order-slug': 'ord-30488'}, size: kShotTallSize),
  orderDetailsCancelled('order-details-cancelled', AppRoutes.orderDetail, extra: {'order-slug': 'ord-30390'}),
  deliveryTracking('delivery-tracking', AppRoutes.deliveryTracking, extra: {'order-slug': 'ord-30512'}),
  deliveryTrackingFull('delivery-tracking-full', AppRoutes.deliveryTracking,
      extra: {'order-slug': 'ord-30512'}, size: kShotTallSize),
  rateExperience('rate-experience', AppRoutes.rateYourExp, extra: {'orderSlug': 'ord-30488', 'orderId': 30488}),
  parcelTrack('parcel-track', AppRoutes.parcelTrack, extra: {'token': 'shotparceltoken1'}),

  // B4 (stores, location, addresses)
  storesTab('stores-tab', AppRoutes.nearbyStores),
  storeClosed('store-closed', AppRoutes.nearbyStoreDetails,
      extra: {'store-slug': 'shree-ram-dairy', 'store-name': 'Shree Ram Dairy'}),
  locationPicker('location-picker', AppRoutes.locationPicker, extra: {'isFromAddressPage': false, 'isEdit': false}),
  addressAdd('address-add', AppRoutes.locationPicker, extra: {'isFromAddressPage': true, 'isEdit': false}),
  deliveryZones('delivery-zones', AppRoutes.deliveryZoneList),
  deliveryZoneDetail('delivery-zone-detail', AppRoutes.deliveryZoneDetail, extra: {'zoneId': 3}),

  // B2 (browse, search and lists)
  searchResults('search-results', AppRoutes.productListing, extra: {
    'type': 'search',
    'identifier': 'atta',
    'title': 'atta',
    'logo': '',
    'totalProduct': '7',
  }),
  categoryProductsSub('category-products-sub', AppRoutes.productListing, extra: {
    'type': 'category',
    'identifier': 'atta-rice-dal',
    'title': 'Atta, Rice & Dal',
    'logo': 'shots/img/cat-atta.png',
    'totalProduct': '88',
    'isTheirMoreCategory': true,
  }),
  categories('categories', AppRoutes.categories),
  subCategories('sub-categories', AppRoutes.subCategoryListPage, extra: {'slug': 'atta-rice-dal'}),
  brands('brands', AppRoutes.brandsListPage, extra: {'category-slug': 'atta-rice-dal'}),
  markets('markets', AppRoutes.marketCategoryListPage),
  marketDetail('market-detail', AppRoutes.marketCategoryDetailPage, extra: {'slug': 'grocery-kirana'}),
  marketDetailStores('market-detail-stores', AppRoutes.marketCategoryDetailPage, extra: {'slug': 'bapu-bazaar'}),
  wishlist('wishlist', AppRoutes.wishlistPage),
  wishlistProducts('wishlist-products', AppRoutes.wishlistProduct, extra: {'wishlist-id': 11}),
  saveForLater('save-for-later', AppRoutes.saveForLater),
  shoppingList('shopping-list', AppRoutes.shoppingList),

  // B6: auth, onboarding and system pages
  intro('intro', AppRoutes.introSlider),
  language('language', AppRoutes.chooseLanguage),
  register('register', AppRoutes.register, extra: {'name': '', 'email': ''}),
  forgotPassword('forgot-password', AppRoutes.forgotPassword),
  referralEntry('referral-entry', AppRoutes.referralCodeEntry),
  emailVerification('email-verification', AppRoutes.emailVerification),
  mobileVerification('mobile-verification', AppRoutes.mobileVerification),
  noInternet('no-internet', AppRoutes.noInternet),
  maintenance('maintenance', AppRoutes.maintenancePage, extra: {'message': 'We are upgrading our servers to serve you faster. Please check back in about 30 minutes.'}),

  // Home redesign (Dec 2026): data variants of the home page (fixtures_home.dart answers by screen).
  homeFewCategories('home-few-categories', AppRoutes.home, size: kShotTallSize),
  homeOneCategory('home-one-category', AppRoutes.home),
  homeEmptySections('home-empty-sections', AppRoutes.home, size: kShotTallSize),

  // Client bug fixes (Dec 2026): an order the store has not answered yet (fixtures_fix.dart).
  orderDetailsPlaced('order-details-placed', AppRoutes.orderDetail, extra: {'order-slug': 'ord-30533'}),
  productDetailsOtherShop('product-details-other-shop', AppRoutes.productDetailPage, extra: {
    'productSlug': 'shimla-apple-1kg',
    'title': 'Shimla Apple 1 kg',
    'mainImage': 'shots/img/apple.png',
  }),
  paymentShops('payment-shops', AppRoutes.paymentOptions, extra: {
    'totalAmount': 695.0,
    'shopNames': ['Sharma Kirana Store', 'Gupta General Store'],
  }),

  // Tablet sweep (Dec 2026): routes no other shot opened (fixtures_sweep.dart).
  followedShops('followed-shops', AppRoutes.followedShops),
  loginPassword('login-password', AppRoutes.login),
  orderDelivered('order-delivered', AppRoutes.orderDelivered, extra: {
    'address': 'B-42, Shanti Nagar, Near Hanuman Mandir, C-Scheme, Jaipur 302001',
    'addressType': 'home',
    'orderSlug': 'ord-30488',
  }),
  sharedWishlist('shared-wishlist', AppRoutes.sharedWishlist, extra: {'token': kSweepShareToken}),
  sharedWishlistMissing('shared-wishlist-missing', AppRoutes.sharedWishlist, extra: {'token': 'nolistwiththistoken0001'}),
  // The bill itself is a WebView (no platform view in a widget test): the page's "could not open" state.
  posBillMissing('pos-bill-missing', AppRoutes.posBill, extra: {'uuid': '0f8fad5b-d9cb-469f-a165-70867728950e'});

  const ShotScreen(this.shotName, this.location, {this.extra, this.size = kShotSize, this.settleRounds = 0});

  /// `<tag>-<shotName>-<light|dark>.png`.
  final String shotName;
  final String location;
  final Object? extra;
  final Size size;

  /// Extra settle rounds after the first one (screens whose bloc chains Hive writes inside the fake-async zone).
  final int settleRounds;
}

/// Process-wide test state: temp dir, fake network, pictures. Set up once per test file.
class ShotWorld {
  ShotWorld._();

  static late Directory dir;
  static final ShotBackend backend = ShotBackend();
  static late ShotAssetBundle bundle;

  /// The screen being shot (set when its [ShotApp] mounts), so fixtures can vary data per shot.
  static ShotScreen? currentScreen;

  /// Call from setUpAll (outside the fake-async zone: it does real file and image work).
  static Future<void> setUp() async {
    dir = Directory.systemTemp.createTempSync('aasyou_shots_');
    installShotPlatformMocks(dir);
    await Firebase.initializeApp();
    registerShotFixtures(backend);
    HttpOverrides.global = ShotHttpOverrides(backend);
    await _setUpHive();
    SettingsData.instance.setSettingsData(SettingsResponse.fromJson(settingsJson()).data);
    await loadShotFonts();
    final images = await renderShotImages(shotImageCatalog);
    bundle = ShotAssetBundle(images);
    // Widgets that use CachedNetworkImage directly fetch the same keys over HTTP.
    backend.on('GET', r'shots/img/.+', (r) {
      final bytes = images[r.apiPath];
      return bytes == null ? null : ShotResponse(200, bytes, contentType: 'image/png');
    });
    // Fill both image caches now, outside the fake-async zone. The cache managers are process singletons:
    // a download still pending when a test ends would block that picture in every later test.
    for (final manager in [DefaultCacheManager(), customCacheManager]) {
      for (final key in images.keys) {
        await manager.getSingleFile(key);
      }
    }
  }

  /// Call from tearDownAll.
  static Future<void> tearDown() async {
    // Writes started inside a widget test's fake-async zone may never finish; don't wait on them forever.
    await Hive.close().then((_) {}).timeout(const Duration(seconds: 5), onTimeout: () {});
    try {
      dir.deleteSync(recursive: true);
    } catch (_) {}
  }

  /// Mirrors AppBootstrap._initHive (without initFlutter / path_provider) and seeds a logged-in customer.
  static Future<void> _setUpHive() async {
    Hive.init('${dir.path}${Platform.pathSeparator}hive');
    void register<T>(TypeAdapter<T> adapter) {
      if (!Hive.isAdapterRegistered(adapter.typeId)) Hive.registerAdapter(adapter);
    }

    register(CartSyncActionAdapter());
    register(CartAddonAdapter());
    register(UserCartAdapter());
    register(RecentProductAdapter());
    register(UserLocationAdapter());
    register(SelectedAddressAdapter());
    await Future.wait([
      Hive.openBox<UserCart>('cartBox'),
      Hive.openBox('themebox'),
      Hive.openBox<dynamic>(HiveLocationHelper.boxName),
      Hive.openBox<dynamic>(HiveLocationHelper.recentLocationsKey),
      Hive.openBox<SelectedAddress>(HiveSelectedAddressHelper.boxName),
      Hive.openBox<dynamic>('shopping_history'),
      Hive.openBox<RecentProduct>('recently_viewed'),
    ]);
    await Global.initialize();
    await Global.initializePrefs();
    await Global.setIsFirstTime(false);
    await Global.setLanguage(AppLocales.english);
    await Global.setUserData(UserDataModel(
      token: 'shot-token',
      userId: '$kShotUserId',
      name: kShotUserName,
      email: kShotUserEmail,
      mobile: kShotUserMobile,
      country: 'India',
      iso2: 'IN',
      profileImage: '',
      referralCode: 'PRIYA4821',
      language: AppLocales.english,
      emailVerified: 'true',
      mobileVerified: 'true',
    ));
    await HiveLocationHelper.setCurrentUserLocation(UserLocation(
      latitude: kShotLatitude,
      longitude: kShotLongitude,
      fullAddress: 'B-42, Shanti Nagar, C-Scheme, Jaipur, Rajasthan 302001, India',
      area: 'C-Scheme',
      city: 'Jaipur',
      state: 'Rajasthan',
      country: 'India',
      pincode: '302001',
      landmark: 'Near Hanuman Mandir',
    ));
    await HiveSelectedAddressHelper.setSelectedAddress(
        AddressListData.fromJson(Map<String, dynamic>.from(kShotHomeAddress)));
    // Recently viewed (the search page shows them before anything is typed).
    final recent = Hive.box<RecentProduct>('recently_viewed');
    for (final p in [kGhee, kTea, kMaggi, kMilk, kOil, kAtta]) {
      await recent.add(RecentProduct(id: '${p.id}', name: p.title, imageUrl: img(p.image), productSlug: p.slug));
    }
  }

  /// Runs before each pump: theme choice, then a fresh get_it locator so every shot starts with new blocs.
  static Future<void> beforePump(WidgetTester tester, Brightness brightness) async {
    // Not awaited: Hive updates its in-memory copy synchronously (the new ThemeBloc reads that), while the
    // file write may queue behind writes the app started inside the fake-async zone, which never finish.
    unawaited(Hive.box('themebox')
        .put('themeMode', (brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light).index));
    await getIt.reset();
    setupLocator();
  }
}

/// The app around one [screen] (see the file header).
class ShotApp extends StatefulWidget {
  const ShotApp({super.key, required this.screen});

  final ShotScreen screen;

  @override
  State<ShotApp> createState() => _ShotAppState();
}

class _ShotAppState extends State<ShotApp> {
  @override
  void initState() {
    super.initState();
    ShotWorld.currentScreen = widget.screen;
  }

  late final GoRouter _router = GoRouter(
    navigatorKey: GlobalKeys.navigatorKey,
    initialLocation: widget.screen.location,
    initialExtra: widget.screen.extra,
    routes: MyAppRoute.router.configuration.routes,
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: globalBlocProviders(),
      child: CartStateListener(child: _ShotThemeWrapper(router: _router)),
    );
  }
}

/// lib/main.dart's _AnimatedThemeWrapper with the shot router and the shot asset bundle.
class _ShotThemeWrapper extends StatelessWidget {
  const _ShotThemeWrapper({required this.router});

  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return ThemeSwitcher.switcher(
      builder: (context, switcher) {
        return ThemeSwitcherProvider(
          changeTheme: (theme) => switcher.changeTheme(theme: theme),
          child: BlocBuilder<ThemeBloc, ThemeMode>(
            builder: (context, themeMode) {
              return BlocBuilder<LanguageBloc, LanguageState>(
                builder: (context, languageState) {
                  return GestureDetector(
                    onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
                    child: ScreenUtilInit(
                      designSize: screenUtilDesignSize(context),
                      child: SafeArea(
                        top: false,
                        left: false,
                        right: false,
                        child: DefaultAssetBundle(
                          bundle: ShotWorld.bundle,
                          child: MaterialApp.router(
                            debugShowCheckedModeBanner: false,
                            theme: AppTheme.lightTheme,
                            darkTheme: AppTheme.darkTheme,
                            themeMode: themeMode,
                            builder: FToastBuilder(),
                            routerConfig: router,
                            localizationsDelegates: AppLocales.delegates,
                            supportedLocales: AppLocalizations.supportedLocales,
                            locale: languageState is LanguageLoaded
                                ? languageState.locale
                                : AppLocales.localeFor(Global.currentLanguage),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}
