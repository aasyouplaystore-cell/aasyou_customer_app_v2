// Canned API responses for the screenshot harness, served by the fake network in
// test/support/shot_http.dart. Each builder returns JSON in the exact shape the backend sends, so the app's
// real repositories, blocs and `X.fromJson` models run unchanged. The data itself (customer, stores,
// products, pictures) lives in fixtures_catalog.dart.
//
// Adding a screen usually means: find the endpoints its blocs call (run the shot once; unanswered requests
// are listed in reports/.../shots/_http-<shot>.txt), add a builder here and register it in
// [registerShotFixtures].
import '../support/shot_http.dart';
import 'fixtures_b1.dart';
import 'fixtures_b5.dart';
import 'fixtures_b2.dart';
import 'fixtures_b3.dart';
import 'fixtures_b4.dart';
import 'fixtures_catalog.dart';
import 'fixtures_fix.dart';
import 'fixtures_home.dart';
import 'fixtures_store3.dart';
import 'fixtures_sweep.dart';

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

Map<String, Object?> _ok(Object? data, [String message = 'Data retrieved successfully']) =>
    {'success': true, 'message': message, 'data': data};

/// Laravel-style paginator around [rows].
Map<String, Object?> _page(List<Object?> rows, {int perPage = 15, String path = ''}) => {
      'current_page': 1,
      'data': rows,
      'first_page_url': '$path?page=1',
      'from': rows.isEmpty ? null : 1,
      'last_page': 1,
      'last_page_url': '$path?page=1',
      'links': const [],
      'next_page_url': null,
      'path': path,
      'per_page': perPage,
      'prev_page_url': null,
      'to': rows.length,
      'total': rows.length,
    };

const String _created = '2026-10-05T09:00:00.000000Z';
const String _updated = '2026-12-01T08:00:00.000000Z';

// ---------------------------------------------------------------------------
// Settings
// ---------------------------------------------------------------------------

/// GET settings: the list the SettingsBloc parses into SettingsData (also seeded before every shot).
Map<String, Object?> settingsJson() => {
      'success': true,
      'message': 'Settings retrieved successfully',
      'data': [
        {
          'variable': 'system',
          'value': {
            'appName': 'AasYou',
            'sellerSupportNumber': '9001234567',
            'sellerSupportEmail': 'support@example.com',
            'systemTimezone': 'Asia/Kolkata',
            'copyrightDetails': '© 2026 AasYou',
            'logo': '',
            'favicon': '',
            'enableThirdPartyStoreSync': false,
            'Shopify': false,
            'Woocommerce': false,
            'etsy': false,
            'systemVendorType': 'multiple',
            'checkoutType': 'multi_store',
            'minimumCartAmount': 99,
            'maximumItemsAllowedInCart': 50,
            'lowStockLimit': '5',
            'maximumDistanceToNearestStore': '10',
            'enableWallet': true,
            'welcomeWalletBalanceAmount': 0,
            'sellerAppMaintenanceMode': false,
            'sellerAppMaintenanceMessage': '',
            'webMaintenanceMode': false,
            'webMaintenanceMessage': '',
            'demoMode': false,
            'adminDemoModeMessage': '',
            'sellerDemoModeMessage': '',
            'customerDemoModeMessage': '',
            'customerLocationDemoModeMessage': '',
            'deliveryBoyDemoModeMessage': '',
            'referEarnStatus': true,
            'referEarnMethodUser': 'fixed',
            'referEarnBonusUser': '50',
            'referEarnMaximumBonusAmountUser': '50',
            'referEarnMethodReferral': 'fixed',
            'referEarnBonusReferral': '50',
            'referEarnMaximumBonusAmountReferral': '50',
            'referEarnMinimumOrderAmount': '199',
            'referEarnNumberOfTimesBonus': '1',
            'currency': 'INR',
            'currencySymbol': '₹',
            'countryCode': 'IN',
            'notificationType': ['order_update', 'offer'],
            'dataFilterEnum': ['today', 'week', 'month'],
            'orderStatusEnum': [
              'pending',
              'awaiting_store_response',
              'accepted',
              'preparing',
              'ready_for_pickup',
              'assigned',
              'out_for_delivery',
              'delivered',
              'cancelled',
            ],
          },
        },
        {
          'variable': 'payment',
          'value': {
            'stripePayment': false,
            'stripePaymentMode': 'test',
            'stripePublishableKey': '',
            'stripeCurrencyCode': 'INR',
            'razorpayPayment': true,
            'razorpayPaymentMode': 'test',
            'razorpayKeyId': 'rzp_test_shots',
            'paystackPayment': false,
            'paystackPaymentMode': 'test',
            'paystackPublicKey': '',
            'wallet': true,
            'cod': true,
            'directBankTransfer': false,
            'bankAccountName': '',
            'bankAccountNumber': '',
            'bankName': '',
            'bankCode': '',
            'bankExtraNote': '',
            'flutterwavePayment': false,
            'flutterwavePaymentMode': 'test',
            'flutterwavePublicKey': '',
            'flutterwaveCurrencyCode': 'INR',
          },
        },
        {
          'variable': 'authentication',
          'value': {
            'customSms': true,
            'customSmsUrl': '',
            'customSmsMethod': 'POST',
            'googleRecaptchaSiteKey': '',
            'firebase': false,
            'fireBaseApiKey': '',
            'fireBaseAuthDomain': '',
            'fireBaseDatabaseURL': '',
            'fireBaseProjectId': '',
            'fireBaseStorageBucket': '',
            'fireBaseMessagingSenderId': '',
            'fireBaseAppId': '',
            'fireBaseMeasurementId': '',
            'googleLogin': true,
            'googleApiKey': '',
            'smsGateway': 'custom',
            'mobileLogin': true,
            'emailLogin': false,
            'otpLogin': true,
            'signupEnabled': true,
            'autoSignupOnLogin': true,
          },
        },
        {
          'variable': 'notification',
          'value': {'firebaseProjectId': '', 'vapIdKey': '', 'notification_unread_count': 2},
        },
        {
          'variable': 'web',
          'value': {
            'siteName': 'AasYou',
            'customerWebUrl': 'https://aasyou.com',
            'siteCopyright': '© 2026 AasYou',
            'supportNumber': '9001234567',
            'supportEmail': 'support@example.com',
            'address': 'Jaipur, Rajasthan',
            'shortDescription': 'Order from local stores near you.',
            'siteHeaderLogo': '',
            'siteFooterLogo': '',
            'siteFavicon': '',
            'headerScript': '',
            'footerScript': '',
            'googleMapKey': '',
            'mapIframe': '',
            'appDownloadSection': false,
            'appSectionTitle': '',
            'appSectionTagline': '',
            'appSectionPlaystoreLink': '',
            'appSectionAppstoreLink': '',
            'appSectionShortDescription': '',
            'facebookLink': '',
            'instagramLink': '',
            'xLink': '',
            'youtubeLink': '',
            'shippingFeatureSection': '',
            'shippingFeatureSectionTitle': '',
            'shippingFeatureSectionDescription': '',
            'returnFeatureSection': '',
            'returnFeatureSectionTitle': '',
            'returnFeatureSectionDescription': '',
            'safetySecurityFeatureSection': '',
            'safetySecurityFeatureSectionTitle': '',
            'safetySecurityFeatureSectionDescription': '',
            'supportFeatureSection': '',
            'supportFeatureSectionTitle': '',
            'supportFeatureSectionDescription': '',
            'metaKeywords': '',
            'metaDescription': '',
            'defaultLatitude': '26.9124',
            'defaultLongitude': '75.7873',
            'enableCountryValidation': true,
            'allowedCountries': ['IN'],
            'returnRefundPolicy': '<p>Returns within 24 hours for damaged items.</p>',
            'shippingPolicy': '<p>Delivery by the store or our riders.</p>',
            'privacyPolicy': '<p>We keep your data safe.</p>',
            'termsCondition': '<p>Terms of use.</p>',
            'aboutUs': '<p>AasYou connects you with stores near you.</p>',
            'storeSharePath': '/stores/{slug}',
            'productSharePath': '/share/products/{slug}?lat={lat}&lng={lng}',
          },
        },
        {
          'variable': 'app',
          'value': {
            'customerAppstoreLink': '',
            'customerPlaystoreLink': 'https://play.google.com/store/apps/details?id=com.aasyou.user',
            'customerAppScheme': 'aasyou',
          },
        },
        {
          'variable': 'delivery_boy',
          'value': {'termsCondition': '', 'privacyPolicy': ''},
        },
        {
          // Like prod: the generic "All" tab, no custom icons -> the app's default orange header.
          'variable': 'home_general_settings',
          'value': {
            'title': 'All',
            'searchLabels': ['atta', 'doodh', 'fresh_sabzi', 'maggi', 'cold_drinks'],
            'backgroundType': 'color',
            'backgroundColor': '',
            'backgroundImage': '',
            'icon': '',
            'activeIcon': '',
            'fontColor': '',
          },
        },
      ],
    };

Map<String, Object?> _webSettingsJson() => _ok({
      'variable': 'web',
      'value': {
        'homeTopRatedSection': true,
        'homeFeaturedProductsSection': true,
        'homeFeaturedSection': true,
        'homeShopByCategorySection': true,
        'homeFeaturedBrandsSection': true,
      },
    });

// ---------------------------------------------------------------------------
// Customer
// ---------------------------------------------------------------------------

Map<String, Object?> _profileJson() => _ok({
      'id': kShotUserId,
      'name': kShotUserName,
      'email': kShotUserEmail,
      'mobile': kShotUserMobile,
      'country': 'India',
      'iso_2': 'IN',
      'wallet_balance': '1250.00',
      'referral_code': 'PRIYA4821',
      'friends_code': '',
      'reward_points': 120,
      'profile_image': '',
      'email_verified_at': '2026-09-14T10:25:00.000000Z',
      'mobile_verified_at': '2026-09-14T10:20:00.000000Z',
      'created_at': '2026-09-14T10:20:00.000000Z',
      'updated_at': _updated,
    }, 'User profile retrieved successfully');

Map<String, Object?> _addressesJson() => _ok(
      _page([kShotHomeAddress, kShotWorkAddress, kShotParentsAddress], path: 'user/addresses'),
      'Addresses retrieved successfully',
    );

Map<String, Object?> _notificationsJson() => _ok({
      'notifications': [
        {
          'id': 'n-1',
          'user_id': kShotUserId,
          'store_id': kSharmaKirana.id,
          'order_id': 30512,
          'type': 'order_update',
          'sent_to': 'customer',
          'title': 'Order out for delivery',
          'message': 'Your order from Sharma Kirana Store is on the way.',
          'is_read': false,
          'metadata': null,
          'created_at': '2026-12-02T09:40:00.000000Z',
          'updated_at': '2026-12-02T09:40:00.000000Z',
        },
        {
          'id': 'n-2',
          'user_id': kShotUserId,
          'store_id': null,
          'order_id': null,
          'type': 'offer',
          'sent_to': 'customer',
          'title': 'Weekend offer',
          'message': 'Flat ₹50 off on orders above ₹499.',
          'is_read': false,
          'metadata': null,
          'created_at': '2026-12-01T18:00:00.000000Z',
          'updated_at': '2026-12-01T18:00:00.000000Z',
        },
      ],
      'unread_count': 2,
      'pagination': {'current_page': 1, 'last_page': 1, 'per_page': 15, 'total': 2},
    });

// ---------------------------------------------------------------------------
// Catalog builders
// ---------------------------------------------------------------------------

Map<String, Object?> storeJson(ShotStore s) => {
      'id': s.id,
      'name': s.name,
      'slug': s.slug,
      'product_count': s.products,
      'description': s.description.isEmpty ? 'Groceries and daily needs near you.' : s.description,
      'contact_number': '98290${s.id.toString().padLeft(5, '0')}',
      'contact_email': '${s.slug}@example.com',
      'address': s.address,
      'city': 'Jaipur',
      'state': 'Rajasthan',
      'zipcode': '302001',
      'latitude': '26.91${s.id}',
      'longitude': '75.78${s.id}',
      'distance': s.distanceKm,
      'timing': '08:00 AM - 10:00 PM',
      'logo': img(s.logo),
      'banner': img(s.banner),
      // false = "outside this store's delivery zones" (shared-link browse mode) on the store page.
      'same_location': true,
      'created_at': _created,
      'updated_at': _updated,
      'verification_status': 'approved',
      'visibility_status': 'visible',
      'status': {'is_open': s.open, 'status': s.open ? 'online' : 'offline'},
      'avg_products_rating': s.rating,
      'avg_store_rating': s.rating,
      'total_store_feedback': s.reviews,
      'is_recommended': s.id == kSharmaKirana.id,
      'is_followed': s.followed,
      'followers_count': 40 + s.id * 3,
      'allow_self_pickup': true,
      'allow_home_delivery': !s.pickupOnly,
      'fulfilment_mode': s.pickupOnly ? 'pickup' : 'both',
    };

Map<String, Object?> variantJson(ShotProduct p, {int? stock}) => {
      'id': p.variantId,
      'title': p.unit,
      'slug': '${p.slug}-${p.unit.replaceAll(' ', '').toLowerCase()}',
      'image': img(p.image),
      'images': <String>[],
      'weight': 1,
      'height': 0,
      'breadth': 0,
      'length': 0,
      'availability': (stock ?? p.stock) > 0,
      'barcode': '${8901000000000 + p.id}',
      'is_default': true,
      'price': p.mrp,
      'special_price': p.price,
      'store_id': p.store.id,
      'store_slug': p.store.slug,
      'store_name': p.store.name,
      'stock': stock ?? p.stock,
      'sku': 'SKU-${p.id}',
      'attributes': <Object?>[],
      'addon_groups': <Object?>[],
    };

Map<String, Object?> productJson(ShotProduct p, {int inCart = 0, bool detail = false}) {
  final cat = shotCategoryBySlug(p.categorySlug);
  return {
    'id': p.id,
    'category_id': cat.id,
    'brand_id': 60 + p.id % 8,
    'seller_id': p.store.id + 100,
    'title': p.title,
    'slug': p.slug,
    'type': 'simple',
    'short_description': p.description.isEmpty ? p.title : p.description,
    'description': detail
        ? '<p>${p.description.isEmpty ? '${p.title} from ${p.brand}, delivered fresh from ${p.store.name}.' : p.description}</p>'
            '<ul><li>Pack size: ${p.unit}</li><li>Country of origin: India</li><li>Shelf life: 6 months</li></ul>'
        : '',
    'category': p.categorySlug,
    'brand': p.brand.toLowerCase(),
    'seller': p.store.slug,
    'category_name': p.category,
    'brand_name': p.brand,
    'indicator': p.indicator,
    'favorite': <Object?>[],
    'estimated_delivery_time': '${18 + (p.store.distanceKm * 8).round()}',
    'ratings': p.rating,
    'rating_count': p.ratingCount,
    'main_image': img(p.image),
    'image_fit': 'contain',
    'item_count_in_cart': '$inCart',
    'additional_images': <String>[],
    'minimum_order_quantity': 1,
    'quantity_step_size': 1,
    'total_allowed_quantity': 10,
    'is_returnable': false,
    'tags': <String>[],
    'custom_fields': <Object?>[],
    'warranty_period': '',
    'guarantee_period': '',
    'made_in': 'India',
    'is_inclusive_tax': true,
    'gst_rate': 5,
    'video_type': '',
    'video_link': '',
    'status': 'active',
    'featured': '1',
    'badge': null,
    'metadata': null,
    'created_at': _created,
    'updated_at': _updated,
    'store_status': {
      'is_open': p.store.open,
      'current_slot': {'from': '08:00', 'to': '22:00'},
      'next_opening_time': p.store.open ? null : 'Tomorrow, 7:00 AM',
    },
    'variants': [variantJson(p)],
    'attributes': <Object?>[],
    'custom_product_sections': <Object?>[],
    'is_sponsored': false,
    'campaign_id': null,
    'visitor_key': null,
    'is_deliverable': true,
  };
}

Map<String, Object?> categoryJson(ShotCategory c) => {
      'id': c.id,
      'title': c.title,
      'slug': c.slug,
      'image': img(c.image),
      'banner': '',
      'icon': '',
      'active_icon': '',
      'background_type': 'color',
      'background_color': '',
      'background_image': '',
      'font_color': '',
      'search_labels': <String>[],
      'parent_id': null,
      'commission': 0,
      'parent_slug': null,
      'description': '',
      'status': 'active',
      'requires_approval': false,
      'metadata': null,
      'subcategory_count': 0,
      'product_count': c.products,
    };

Map<String, Object?> marketJson(ShotMarket m) => {
      'id': m.id,
      'title': m.title,
      'slug': m.slug,
      'image': img(m.image),
      'banner': img(m.image),
      'wide_banner': img(m.image),
      'icon': '',
      'active_icon': '',
      'background_type': 'color',
      'background_color': m.color,
      'background_image': '',
      'font_color': '',
      'search_labels': <String>[],
      'parent_id': m.parentId,
      'parent_slug': m.parentId == null ? null : kShotMarkets.firstWhere((p) => p.id == m.parentId).slug,
      'description': '${m.stores} shops near you',
      'status': 'active',
      'requires_approval': false,
      'metadata': {'stores_open': m.stores - 1, 'nearest_km': 0.6 + m.id % 3 * 0.4},
      'subcategory_count': 0,
      'store_count': m.stores,
      'enabled': true,
    };

Map<String, Object?> _banner(int id, String image, String title, String position) => {
      'id': id,
      'type': 'category',
      'title': title,
      'scope_type': 'global',
      'scope_id': null,
      'scope_category_slug': null,
      'slug': 'banner-$id',
      'custom_url': '',
      'product_id': null,
      'product_slug': null,
      'category_id': 33,
      'category_slug': 'atta-rice-dal',
      'brand_id': null,
      'brand_slug': null,
      'position': position,
      'visibility_status': 'published',
      'display_order': id,
      'metadata': null,
      'banner_image': img(image),
    };

Map<String, Object?> _bannersJson() => _ok({
      'current_page': 1,
      'last_page': 1,
      'per_page': 18,
      'total': 4,
      'data': {
        'top': [
          _banner(1, 'banner-ration', 'Monthly ration', 'top'),
          _banner(2, 'banner-fresh', 'Fresh from the mandi', 'top'),
          _banner(3, 'banner-dairy', 'Dairy', 'top'),
        ],
        'carousel': [_banner(4, 'banner-store', 'Your local kirana', 'carousel')],
        'sidebar': <Object?>[],
      },
    });

Map<String, Object?> _section(int id, String title, String type, List<ShotProduct> products,
        {String background = ''}) =>
    {
      'id': id,
      'title': title,
      'slug': title.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '-'),
      'short_description': '',
      'style': 'with_background',
      'section_type': type,
      'sort_order': id,
      'status': 'active',
      'scope_type': 'global',
      'scope_id': null,
      'scope_category_slug': null,
      'scope_category_title': null,
      'background_type': background.isEmpty ? 'none' : 'color',
      'background_color': background,
      'desktop_4k_background_image': '',
      'desktop_fdh_background_image': '',
      'tablet_background_image': '',
      'mobile_background_image': '',
      'text_color': '',
      'categories': <Object?>[],
      'scope_category': null,
      'products': [for (final p in products) productJson(p)],
      'products_count': products.length + 12,
      'created_at': _created,
      'updated_at': _updated,
    };

Map<String, Object?> _featuredSectionsJson() => _ok({
      'current_page': 1,
      'last_page': 1,
      'per_page': 10,
      'total': 3,
      'data': [
        _section(1, 'Fresh arrivals', 'newly_added', [kBanana, kTomato, kApple, kOnion, kMilk, kButter],
            background: '#FFF4E8'),
        _section(2, 'Kirana bestsellers', 'featured', [kAtta, kOil, kDal, kRice, kSalt, kTea, kGhee]),
        _section(3, 'Top rated near you', 'top_rated', [kMaggi, kParleG, kButter, kSurf, kTea, kMilk]),
      ],
    });

Map<String, Object?> _categoriesJson({int perPage = 20}) => _ok({
      'current_page': 1,
      'last_page': 1,
      'per_page': perPage,
      'total': kShotCategories.length,
      'data': [for (final c in kShotCategories) categoryJson(c)],
    });

Map<String, Object?> _brandsJson() => _ok({
      'current_page': 1,
      'last_page': 1,
      'per_page': 20,
      'total': kShotBrands.length,
      'data': [
        for (final (id, title, slug, logo) in kShotBrands)
          {
            'id': id,
            'title': title,
            'slug': slug,
            'logo': img(logo),
            'status': 'active',
            'scope_type': 'global',
            'scope_id': null,
            'scope_category_slug': null,
            'scope_category_title': null,
            'description': '',
            'metadata': null,
          },
      ],
    });

Map<String, Object?> _marketsJson() => _ok({
      'current_page': 1,
      'last_page': 1,
      'per_page': 20,
      'total': kShotMarkets.length,
      'data': [for (final m in kShotMarkets) marketJson(m)],
    });

Map<String, Object?> _nearbyStoresJson() =>
    _ok(_page([for (final s in kShotStores) storeJson(s)], perPage: 15, path: 'delivery-zone/stores'),
        'Stores retrieved successfully');

// ---------------------------------------------------------------------------
// Product listing, search, store catalog, similar products
// ---------------------------------------------------------------------------

/// Sub-categories shown as chips on a category listing (`categories?slug=`).
const Map<String, List<(int, String, String, String)>> _subCategories = {
  'atta-rice-dal': [
    (331, 'Atta & Flours', 'atta-flours', 'cat-atta'),
    (332, 'Rice', 'rice', 'cat-atta'),
    (333, 'Dals & Pulses', 'dals-pulses', 'cat-masala'),
    (334, 'Besan & Sooji', 'besan-sooji', 'cat-snacks'),
  ],
};

Map<String, Object?> _categoriesForSlug(String slug) {
  final subs = _subCategories[slug];
  if (subs == null) return _categoriesJson();
  return _ok({
    'current_page': 1,
    'last_page': 1,
    'per_page': 20,
    'total': subs.length,
    'data': [
      for (final (id, title, sub, image) in subs)
        {
          ...categoryJson(ShotCategory(id, title, sub, image, 12)),
          'parent_slug': slug,
          'parent_id': shotCategoryBySlug(slug).id,
        },
    ],
  });
}

List<ShotProduct> _productsFor(Map<String, String> q) {
  final category = q['categories'] ?? '';
  final search = (q['search'] ?? '').toLowerCase();
  final store = q['store'] ?? q['store_slug'] ?? '';
  final exclude = q['exclude_product'] ?? '';
  var products = kShotProducts.toList();
  if (category.isNotEmpty) {
    products = products.where((p) => category.split(',').contains(p.categorySlug)).toList();
  }
  if (store.isNotEmpty) {
    // A store page shows its own shelf first, then the rest of what it stocks.
    final own = products.where((p) => p.store.slug == store).toList();
    products = [...own, ...products.where((p) => p.store.slug != store && p.store.slug != kJaipurFresh.slug)];
  }
  if (search.isNotEmpty) {
    final hits = products
        .where((p) => '${p.title} ${p.brand} ${p.category}'.toLowerCase().contains(search))
        .toList();
    if (hits.isNotEmpty) products = hits;
  }
  if (exclude.isNotEmpty) {
    products = products.where((p) => p.slug != exclude && '${p.id}' != exclude).toList();
  }
  return products;
}

List<String> _keywordsFor(String search) {
  final q = search.trim().toLowerCase();
  if (q.isEmpty) return const [];
  return ['$q 5 kg', '$q 10 kg', 'aashirvaad $q', 'fortune chakki fresh $q'];
}

Map<String, Object?> _productListJson(ShotRequest r) {
  final products = _productsFor(r.uri.queryParameters);
  return _ok({
    'current_page': 1,
    'last_page': 1,
    'per_page': 20,
    'total': products.length,
    'data': [for (final p in products) productJson(p)],
    'category_ids': {for (final p in products) shotCategoryBySlug(p.categorySlug).id}.toList(),
    'brand_ids': {for (final p in products) 60 + p.id % 8}.toList(),
    // A search also answers the suggestion keywords (the search page lists them above the products).
    'keywords': _keywordsFor(r.uri.queryParameters['search'] ?? ''),
  }, 'Products retrieved successfully');
}

// ---------------------------------------------------------------------------
// Product detail
// ---------------------------------------------------------------------------

Map<String, Object?> _productDetailJson(String slug) {
  final p = shotProductBySlug(slug);
  return _ok({
    ...productJson(p, detail: true),
    'additional_images': [img(p.image), img(p.image)],
    'tags': ['atta', 'chakki', 'whole wheat'],
  }, 'Product retrieved successfully');
}

/// Two FAQs for a product page (not served yet, see the `products/<slug>/faqs` route).
Map<String, Object?> faqsFixture(String slug) {
  final p = shotProductBySlug(slug);
  return _ok(_page([
    for (final (i, (q, a)) in const [
      ('Is this atta 100% whole wheat?', 'Yes. It is made from whole wheat grains with no maida added.'),
      ('How long does it stay fresh?', 'Best before 3 months from packing; keep it in an airtight container.'),
    ].indexed)
      {
        'id': 900 + i,
        'product_id': p.id,
        'product_slug': slug,
        'product': {'id': p.id, 'title': p.title, 'slug': slug},
        'question': q,
        'answer': a,
        'status': 'active',
        'created_at': _created,
        'updated_at': _updated,
      },
  ], perPage: 10));
}

Map<String, Object?> _review(int id, int rating, String title, String comment, String name, String at) => {
      'id': id,
      'product_id': kAtta.id,
      'rating': rating,
      'title': title,
      'slug': 'review-$id',
      'comment': comment,
      'review_images': <String>[],
      'user': {'id': 5000 + id, 'name': name},
      'created_at': at,
    };

Map<String, Object?> _reviewsJson() => _ok({
      'current_page': 1,
      'last_page': 1,
      'per_page': 10,
      'total': 3,
      'data': {
        'total_reviews': 1284,
        'average_rating': 4.6,
        'ratings_breakdown': {'1_star': 18, '2_star': 22, '3_star': 96, '4_star': 310, '5_star': 838},
        'reviews': [
          _review(1, 5, 'Soft rotis every time', 'Rotis stay soft till evening. Delivered sealed and fresh.',
              'Anjali Sharma', '2026-11-28T12:10:00.000000Z'),
          _review(2, 4, 'Good quality', 'Good atta, slightly costlier than the local chakki but consistent.',
              'Rakesh Meena', '2026-11-20T08:45:00.000000Z'),
          _review(3, 5, 'Fast delivery', 'Came from Sharma Kirana within 25 minutes.', 'Sunita Jain',
              '2026-11-12T17:30:00.000000Z'),
        ],
      },
    });

// ---------------------------------------------------------------------------
// Cart
// ---------------------------------------------------------------------------

/// The cart: 4 items from 2 stores.
const List<(ShotProduct, int)> kShotCart = [(kAtta, 1), (kDal, 1), (kSalt, 2), (kOil, 1)];

Map<String, Object?> _cartItem(int i, ShotProduct p, int qty) => {
      'id': 7001 + i,
      'cart_id': 801,
      'product_id': p.id,
      'product_variant_id': p.variantId,
      'store_id': p.store.id,
      'quantity': qty,
      'save_for_later': false,
      'product': {
        'id': p.id,
        'name': p.title,
        'slug': p.slug,
        'minimum_order_quantity': 1,
        'quantity_step_size': 1,
        'total_allowed_quantity': 10,
        'is_attachment_required': false,
        'attachment_mode': null,
        'image': img(p.image),
        'estimated_delivery_time': 25,
        'image_fit': 'contain',
        'store_status': {'is_open': true, 'status': 'online'},
        'ratings': p.rating.round(),
        'rating_count': p.ratingCount,
      },
      'variant': {
        'id': p.variantId,
        'title': p.unit,
        'slug': '${p.slug}-variant',
        'image': img(p.image),
        'price': p.mrp,
        'special_price': p.price,
        'stock': p.stock,
        'sku': 'SKU-${p.id}',
        'is_addons': false,
      },
      'store': {
        'id': p.store.id,
        'name': p.store.name,
        'slug': p.store.slug,
        'total_products': p.store.products,
        'status': {'is_open': true, 'status': 'online'},
        'address': p.store.address,
        'city': 'Jaipur',
        'latitude': 26.91,
        'longitude': 75.78,
        'allow_self_pickup': true,
        'allow_home_delivery': true,
      },
      'addons': <Object?>[],
      'addons_total': 0,
      'total_item_price': p.mrp * qty,
      'total_item_special_price': p.price * qty,
      'created_at': '2026-12-02T09:10:00.000000Z',
      'updated_at': '2026-12-02T09:12:00.000000Z',
    };

/// Sum of the cart lines at their selling price.
num get kShotCartItemsTotal => kShotCart.fold<num>(0, (t, e) => t + e.$1.price * e.$2);

Map<String, Object?> _cartJson(ShotRequest r) {
  final pickup = r.uri.queryParameters['delivery_mode'] == 'self_pickup';
  final items = kShotCartItemsTotal;
  const delivery = 25;
  const handling = 5;
  const dropOff = 10;
  final deliveryTotal = pickup ? 0 : delivery + dropOff;
  return {
    'success': true,
    'message': 'Cart retrieved successfully',
    'cart_empty': false,
    'data': {
      'id': 801,
      'uuid': 'cart-801',
      'user_id': kShotUserId,
      'items_count': kShotCart.length,
      'total_quantity': kShotCart.fold<int>(0, (t, e) => t + e.$2),
      'items': [for (final (i, (p, q)) in kShotCart.indexed) _cartItem(i, p, q)],
      'payment_summary': {
        'items_total': items,
        'per_store_drop_off_fee': pickup ? 0 : dropOff,
        'is_rush_delivery': false,
        'is_rush_delivery_available': true,
        'delivery_charges': pickup ? 0 : delivery,
        'regular_delivery_charge': delivery,
        'rush_delivery_charge': 40,
        'handling_charges': handling,
        'delivery_distance_charges': 0,
        'delivery_distance_km': 1.2,
        'total_stores': 2,
        'total_delivery_charges': deliveryTotal,
        'estimated_delivery_time': 30,
        'use_wallet': false,
        'promo_code': null,
        'promo_discount': '0',
        'promo_applied': null,
        'promo_error': null,
        'wallet_balance': 1250,
        'wallet_amount_used': 0,
        'payable_amount': items + deliveryTotal + handling,
      },
      'removed_items': <Object?>[],
      'removed_count': 0,
      'delivery_zone': {
        'exists': true,
        'zone': 'Jaipur Central',
        'zone_count': 1,
        'zone_id': 3,
        'handling_charges': handling,
        'delivery_time_per_km': 4,
        'rush_delivery_enabled': true,
        'rush_delivery_time_per_km': 2,
        'rush_delivery_charges': 40,
        'regular_delivery_charges': delivery,
        'free_delivery_amount': 999,
        'distance_based_delivery_charges': 0,
        'per_store_drop_off_fee': dropOff,
        'buffer_time': 10,
        'rush_delivery_available': true,
      },
      'created_at': '2026-12-02T09:10:00.000000Z',
      'updated_at': '2026-12-02T09:12:00.000000Z',
    },
  };
}

Map<String, Object?> _promosJson() => _ok(_page([
      {
        'id': 41,
        'code': 'KIRANA50',
        'title': 'Flat ₹50 off',
        'description': 'On orders above ₹499 from local kirana stores.',
        'discount_type': 'flat',
        'discount_amount': 50,
        'min_order_total': 499,
        'max_discount_value': 50,
        'start_date': '2026-11-25',
        'end_date': '2026-12-31',
      },
    ]));

// ---------------------------------------------------------------------------
// Orders
// ---------------------------------------------------------------------------

class ShotOrder {
  const ShotOrder(this.id, this.status, this.payment, this.createdAt, this.items, {this.rider = false});

  final int id;
  final String status;
  final String payment;
  /// ISO time, or `live` for "placed 12 minutes before the shot" (so the tracking card reads on time).
  final String createdAt;
  final List<(ShotProduct, int)> items;
  final bool rider;

  String get slug => 'ord-$id';

  String get placedAt => createdAt == 'live'
      ? DateTime.now().toUtc().subtract(const Duration(minutes: 12)).toIso8601String()
      : createdAt;
}

/// My orders, newest first. The first one is on its way (order-details shows it).
const List<ShotOrder> kShotOrders = [
  ShotOrder(30512, 'out_for_delivery', 'cod', 'live', kShotCart, rider: true),
  ShotOrder(30488, 'delivered', 'razorpay', '2026-12-01T18:32:00.000000Z', [(kMilk, 2), (kButter, 1), (kBanana, 1)]),
  ShotOrder(30411, 'delivered', 'wallet', '2026-11-28T11:05:00.000000Z', [(kMaggi, 3), (kParleG, 2)]),
  ShotOrder(30390, 'cancelled', 'cod', '2026-11-26T20:40:00.000000Z', [(kGhee, 1)]),
];

String _money(num v) => v.toStringAsFixed(2);

Map<String, Object?> _orderItem(ShotOrder o, int i, ShotProduct p, int qty, {required bool detail}) => {
      'id': o.id * 10 + i,
      'order_id': o.id,
      'product_id': p.id,
      'product_variant_id': p.variantId,
      'store_id': p.store.id,
      'seller_id': p.store.id + 100,
      'title': p.title,
      'variant_title': p.unit,
      'gift_card_discount': '0.00',
      'admin_commission_amount': '0.00',
      'seller_commission_amount': '0.00',
      'commission_settled': '0',
      'discounted_price': _money(p.price),
      'promo_discount': '0.00',
      'discount': _money(p.mrp - p.price),
      'tax_amount': '0.00',
      'tax_percent': '5',
      'sku': 'SKU-${p.id}',
      'return_eligible': false,
      'return_deadline': null,
      'quantity': qty,
      'price': _money(p.price),
      'subtotal': _money(p.price * qty),
      'status': o.status,
      'rejection_reason': null,
      'rejected_at': null,
      'otp': null,
      'otp_verified': false,
      'is_user_review_given': false,
      'user_review': null,
      'product': {
        'id': p.id,
        'name': p.title,
        'slug': p.slug,
        'is_returnable': false,
        'returnable_days': 0,
        'is_cancelable': o.status != 'delivered',
        'cancelable_till': 'preparing',
        'image': img(p.image),
        'requires_otp': false,
      },
      'variant': {'id': p.variantId, 'title': p.unit, 'slug': '${p.slug}-variant', 'image': img(p.image)},
      'store': {'id': p.store.id, 'name': p.store.name, 'slug': p.store.slug},
      if (detail) 'returns': <Object?>[],
      if (detail) 'attachments': <Object?>[],
      if (detail) 'addons': <Object?>[],
      if (detail) 'addons_total': '0.00',
      'created_at': o.placedAt,
      'updated_at': o.placedAt,
    };

Map<String, Object?> _orderJson(ShotOrder o, {bool detail = false}) {
  final subtotal = o.items.fold<num>(0, (t, e) => t + e.$1.price * e.$2);
  const delivery = 35;
  const handling = 5;
  final total = subtotal + delivery + handling;
  return {
    'id': o.id,
    'uuid': 'uuid-${o.id}',
    'slug': o.slug,
    'user_id': kShotUserId,
    'email': kShotUserEmail,
    'currency_code': 'INR',
    'currency_rate': '1.00',
    'payment_method': o.payment,
    'payment_status': o.payment == 'cod' && o.status != 'delivered' ? 'pending' : 'completed',
    'status': o.status,
    'invoice': null,
    'fulfillment_type': 'hyperlocal',
    'delivery_mode': 'delivery',
    'estimated_delivery_time': 30,
    'delivery_time_slot_id': null,
    'delivery_boy_id': o.rider ? 77 : null,
    'delivery_boy_name': o.rider ? 'Ravi Kumar' : null,
    'delivery_boy_phone': o.rider ? '9876501234' : null,
    'delivery_boy_profile': o.rider ? img('avatar-rider') : null,
    'is_delivery_feedback_given': false,
    'delivery_feedback': null,
    'wallet_balance': '0.00',
    'promo_code': null,
    'promo_discount': '0.00',
    'gift_card': null,
    'gift_card_discount': '0.00',
    'delivery_charge': _money(delivery),
    'handling_charges': _money(handling),
    'per_store_drop_off_fee': '10.00',
    'subtotal': _money(subtotal),
    'total_payable': _money(total),
    'final_total': _money(total),
    'shipping_name': kShotUserName,
    'shipping_address_1': kShotHomeAddress['address_line1'],
    'shipping_address_2': kShotHomeAddress['address_line2'],
    'shipping_landmark': kShotHomeAddress['landmark'],
    'shipping_zip': kShotHomeAddress['zipcode'],
    'shipping_phone': kShotUserMobile,
    'shipping_address_type': 'home',
    'shipping_latitude': '26.9124',
    'shipping_longitude': '75.7873',
    'shipping_city': 'Jaipur',
    'shipping_state': 'Rajasthan',
    'shipping_country': 'India',
    'shipping_country_code': 'IN',
    'order_note': o.rider ? 'Please ring the bell twice.' : null,
    'seller_feedbacks': <Object?>[],
    'items': [for (final (i, (p, q)) in o.items.indexed) _orderItem(o, i, p, q, detail: detail)],
    'created_at': o.placedAt,
    'updated_at': o.placedAt,
  };
}

/// One order as the orders API sends it (public for fixtures_b3.dart's tracking response).
Map<String, Object?> shotOrderJson(ShotOrder o, {bool detail = false}) => _orderJson(o, detail: detail);

Map<String, Object?> _ordersJson() => _ok({
      'current_page': 1,
      'last_page': 1,
      'per_page': 10,
      'total': kShotOrders.length,
      'data': [for (final o in kShotOrders) _orderJson(o)],
    }, 'Orders retrieved successfully');

Map<String, Object?> _orderDetailJson(String slug) => _ok(
      _orderJson(kShotOrders.firstWhere((o) => o.slug == slug, orElse: () => kShotOrders.first), detail: true),
      'Order retrieved successfully',
    );

// ---------------------------------------------------------------------------
// Wallet
// ---------------------------------------------------------------------------

Map<String, Object?> _walletJson() => _ok({
      'id': 61,
      'user_id': kShotUserId,
      'balance': '1250.00',
      'blocked_balance': '0.00',
      'currency_code': 'INR',
      'created_at': '2026-09-14T10:20:00.000000Z',
      'updated_at': _updated,
    });

Map<String, Object?> _walletTransactionsJson() => _ok(_page([
      for (final (i, (type, amount, desc, at, order)) in const <(String, String, String, String, int?)>[
        ('credit', '500.00', 'Wallet recharge via UPI', '2026-12-01T19:02:00.000000Z', null),
        ('debit', '312.00', 'Paid for order #30411', '2026-11-28T11:05:00.000000Z', 30411),
        ('credit', '12.00', 'Refund for order #30390', '2026-11-26T21:10:00.000000Z', 30390),
        ('credit', '50.00', 'Referral bonus: Anjali joined', '2026-11-22T10:00:00.000000Z', null),
        ('credit', '1000.00', 'Wallet recharge via UPI', '2026-11-15T09:30:00.000000Z', null),
      ].indexed)
        {
          'id': 2100 + i,
          'wallet_id': 61,
          'user_id': kShotUserId,
          'order_id': order,
          'store_id': null,
          'transaction_type': type,
          'payment_method': type == 'credit' ? 'razorpay' : 'wallet',
          'amount': amount,
          'currency_code': 'INR',
          'status': 'completed',
          'transaction_reference': 'TXN${88123400 + i}',
          'description': desc,
          'created_at': at,
          'updated_at': at,
        },
    ], perPage: 10));

// ---------------------------------------------------------------------------
// Registration
// ---------------------------------------------------------------------------

/// Registers every canned endpoint on [backend]. Later registrations win, so a screen can override one.
void registerShotFixtures(ShotBackend backend) {
  // Connectivity probe (lib/config/connectivity_service.dart): online.
  backend.on('GET', 'generate_204', (_) => ShotResponse(204, const []));
  backend.on('GET', 'cdn-cgi/trace', (_) => ShotResponse(200, const [], contentType: 'text/plain'));

  backend.getJson('settings', settingsJson);
  backend.getJson('settings/web', _webSettingsJson);
  backend.getJson('settings/check-version',
      () => _ok({'latest_version': '2.0.40', 'min_version': '2.0.0', 'force_update': false}));
  backend.getJson('user/profile', _profileJson);
  backend.getJson('user/addresses', _addressesJson);
  backend.getJson('user/notifications', _notificationsJson);
  backend.getJson('banners', _bannersJson);
  backend.getJson('categories', _categoriesJson);
  backend.getJson('categories/sub-categories', _categoriesJson);
  backend.getJson('featured-sections', _featuredSectionsJson);
  backend.getJson('brands', _brandsJson);
  backend.getJson('market-categories', _marketsJson);
  backend.getJson('delivery-zone/stores', _nearbyStoresJson);
  backend.getJson('user/followed-stores',
      () => _ok(_page([for (final s in kShotStores.where((s) => s.followed)) storeJson(s)])));
  backend.on('GET', 'categories', (r) {
    final slug = r.uri.queryParameters['slug'] ?? '';
    return ShotResponse.json(slug.isEmpty ? _categoriesJson() : _categoriesForSlug(slug));
  });
  backend.on('GET', 'delivery-zone/products', (r) => ShotResponse.json(_productListJson(r)));
  backend.on('GET', 'products/store-wise', (r) => ShotResponse.json(_productListJson(r)));
  backend.on('GET', 'products/search-by-keywords', (r) => ShotResponse.json(_productListJson(r)));
  backend.on('GET', r'featured-sections/[^/]+/products', (r) => ShotResponse.json(_productListJson(r)));
  backend.on('GET', r'products/[^/]+', (r) => ShotResponse.json(_productDetailJson(r.apiPath.split('/')[1])));
  // No FAQs: with any FAQ the Q&A cards (product_faq_section.dart, Column at line ~147) put flex children
  // in an unbounded height, which fails layout in a debug build and blanks the whole product page.
  // [faqsFixture] has two ready-made FAQs for when that is fixed.
  backend.on('GET', r'products/[^/]+/faqs', (r) => ShotResponse.json(_ok(_page(const []))));
  backend.getJson(r'products/[^/]+/reviews', _reviewsJson);
  backend.on('GET', r'stores/[^/]+', (r) {
    final slug = r.apiPath.split('/')[1];
    final store = kShotStores.firstWhere((s) => s.slug == slug, orElse: () => kSharmaKirana);
    return ShotResponse.json(_ok(storeJson(store), 'Store retrieved successfully'));
  });
  backend.on('GET', 'user/cart', (r) => ShotResponse.json(_cartJson(r)));
  backend.on('POST', 'user/cart/sync', (r) => ShotResponse.json(_cartJson(r)));
  backend.getJson('user/promos/available', _promosJson);
  backend.getJson('user/orders', _ordersJson);
  backend.on('GET', r'user/orders/[^/]+', (r) => ShotResponse.json(_orderDetailJson(r.apiPath.split('/')[2])));
  backend.getJson('user/wallet', _walletJson);
  backend.getJson('user/wallet/transactions', _walletTransactionsJson);
  backend.getJson(
      'delivery-zone/check',
      () => _ok({
            'is_deliverable': true,
            'zone_count': 1,
            'zone': 'Jaipur Central',
            'zone_id': 3,
            'coordinates': {'latitude': 26.9124, 'longitude': 75.7873},
          }));
  backend.getJson(r'user/orders/[^/]+/delivery-otp', () => _ok({'delivery_otp': '4821'}));
  registerB3Fixtures(backend);
  backend.on('POST', 'ads/bulk-(impressions|clicks)', (_) => ShotResponse.json({'success': true}));
  backend.on('POST', 'devices/sync', (_) => ShotResponse.json({'success': true}));
  registerB1Fixtures(backend); // B1 product details + add sheets
  registerB5Fixtures(backend);
  registerB2Fixtures(backend);
  registerB4Fixtures(backend);
  registerHomeFixtures(backend); // home redesign: local markets + home data variants
  registerFixFixtures(backend); // client bug fixes: placed order + cancel endpoint
  registerStore3Fixtures(backend); // store page redesign: a store's own products + its categories
  registerSweepFixtures(backend); // tablet sweep: a shared wishlist
}
