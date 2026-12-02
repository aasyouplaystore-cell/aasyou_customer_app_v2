// The made-up shop world of the screenshot harness: a Jaipur customer (Priya Verma), nearby kirana stores,
// everyday Indian grocery products in INR, categories, markets, banners and the stand-in picture for each.
// fixtures.dart turns these into API responses in the exact shapes the app's models parse.
//
// All people, shops, numbers and addresses are made up. Image fields hold `shots/img/<name>.png` keys
// (see test/support/shot_images.dart); [shotImageCatalog] says how each one is drawn.
import 'package:flutter/painting.dart';

import '../support/shot_images.dart';

/// `shots/img/<name>.png`.
String img(String name) => 'shots/img/$name.png';

// ---------------------------------------------------------------------------
// Customer
// ---------------------------------------------------------------------------

const int kShotUserId = 4821;
const String kShotUserName = 'Priya Verma';
const String kShotUserEmail = 'priya.verma@example.com';
const String kShotUserMobile = '9829012345';

/// The saved home address (also the stored delivery location).
const Map<String, Object?> kShotHomeAddress = {
  'id': 311,
  'user_id': kShotUserId,
  'address_line1': 'B-42, Shanti Nagar',
  'address_line2': 'Near Hanuman Mandir, C-Scheme',
  'city': 'Jaipur',
  'landmark': 'Opposite SBI ATM',
  'state': 'Rajasthan',
  'zipcode': '302001',
  'mobile': kShotUserMobile,
  'address_type': 'home',
  'country': 'India',
  'country_code': 'IN',
  'latitude': '26.9124',
  'longitude': '75.7873',
  'created_at': '2026-09-14T10:20:00.000000Z',
  'updated_at': '2026-11-28T08:05:00.000000Z',
};

const Map<String, Object?> kShotWorkAddress = {
  'id': 312,
  'user_id': kShotUserId,
  'address_line1': '3rd Floor, Apex Tower',
  'address_line2': 'Tonk Road, Lal Kothi',
  'city': 'Jaipur',
  'landmark': 'Next to Gaurav Tower',
  'state': 'Rajasthan',
  'zipcode': '302015',
  'mobile': kShotUserMobile,
  'address_type': 'work',
  'country': 'India',
  'country_code': 'IN',
  'latitude': '26.8851',
  'longitude': '75.7900',
  'created_at': '2026-10-02T12:00:00.000000Z',
  'updated_at': '2026-10-02T12:00:00.000000Z',
};

const Map<String, Object?> kShotParentsAddress = {
  'id': 313,
  'user_id': kShotUserId,
  'address_line1': '17, Vaishali Nagar',
  'address_line2': 'Sector 4, Amrapali Marg',
  'city': 'Jaipur',
  'landmark': 'Behind Amrapali Circle',
  'state': 'Rajasthan',
  'zipcode': '302021',
  'mobile': '9414055566',
  'address_type': 'other',
  'country': 'India',
  'country_code': 'IN',
  'latitude': '26.9110',
  'longitude': '75.7430',
  'created_at': '2026-11-01T09:00:00.000000Z',
  'updated_at': '2026-11-01T09:00:00.000000Z',
};

// ---------------------------------------------------------------------------
// Stores
// ---------------------------------------------------------------------------

class ShotStore {
  const ShotStore(this.id, this.name, this.slug, this.logo, this.banner, this.distanceKm, this.rating,
      this.reviews, this.products, this.address,
      {this.followed = false, this.open = true, this.pickupOnly = false, this.description = ''});

  final int id;
  final String name;
  final String slug;
  final String logo;
  final String banner;
  final double distanceKm;
  final String rating;
  final int reviews;
  final int products;
  final String address;
  final bool followed;
  final bool open;
  final bool pickupOnly;
  final String description;
}

const ShotStore kSharmaKirana = ShotStore(12, 'Sharma Kirana Store', 'sharma-kirana-store', 'logo-sharma',
    'store-banner-sharma', 0.6, '4.6', 87, 148, 'Shop 14, Gandhi Market, C-Scheme, Jaipur',
    followed: true, description: 'Daily groceries, atta, dal, oil and household needs since 1998.');
const ShotStore kGuptaGeneral = ShotStore(15, 'Gupta General Store', 'gupta-general-store', 'logo-gupta',
    'store-banner-gupta', 1.2, '4.4', 52, 212, '22, Ashok Marg, C-Scheme, Jaipur', followed: true);
const ShotStore kJaipurFresh = ShotStore(18, 'Jaipur Fresh Fruits & Veg', 'jaipur-fresh-fruits-veg',
    'logo-fresh', 'store-banner-fresh', 0.9, '4.7', 64, 96, 'Stall 3, Sabzi Mandi Road, Jaipur');
const ShotStore kShreeRamDairy = ShotStore(21, 'Shree Ram Dairy', 'shree-ram-dairy', 'logo-dairy',
    'store-banner-dairy', 1.8, '4.5', 41, 38, '8, Bapu Bazaar, Jaipur', open: false);
const ShotStore kAgarwalMart = ShotStore(24, 'Agarwal Supermart', 'agarwal-supermart', 'logo-agarwal',
    'store-banner-agarwal', 2.4, '4.3', 29, 540, 'Plot 9, Raja Park Main Road, Jaipur', pickupOnly: true);

const List<ShotStore> kShotStores = [kSharmaKirana, kJaipurFresh, kGuptaGeneral, kShreeRamDairy, kAgarwalMart];

// ---------------------------------------------------------------------------
// Products
// ---------------------------------------------------------------------------

class ShotProduct {
  const ShotProduct(this.id, this.title, this.slug, this.brand, this.category, this.categorySlug, this.image,
      this.mrp, this.price, this.unit, this.store,
      {this.rating = 4.4, this.ratingCount = 120, this.stock = 40, this.indicator = 'veg', this.description = ''});

  final int id;
  final String title;
  final String slug;
  final String brand;
  final String category;
  final String categorySlug;
  final String image;
  final num mrp;
  final num price;

  /// Pack size shown as the variant title, e.g. `5 kg`.
  final String unit;
  final ShotStore store;
  final double rating;
  final int ratingCount;
  final int stock;
  final String indicator;
  final String description;

  int get variantId => id * 10 + 1;
}

const ShotProduct kAtta = ShotProduct(101, 'Aashirvaad Shudh Chakki Atta 5 kg', 'aashirvaad-shudh-chakki-atta-5kg',
    'Aashirvaad', 'Atta, Rice & Dal', 'atta-rice-dal', 'atta', 285, 265, '5 kg', kSharmaKirana,
    rating: 4.6, ratingCount: 1284,
    description: '100% whole wheat atta, stone-ground the chakki way for soft, fluffy rotis. No maida added.');
const ShotProduct kMilk = ShotProduct(102, 'Amul Taaza Toned Milk 1 L', 'amul-taaza-toned-milk-1l', 'Amul',
    'Dairy & Bread', 'dairy-bread', 'milk', 68, 66, '1 L', kShreeRamDairy, rating: 4.5, ratingCount: 932);
const ShotProduct kSalt = ShotProduct(103, 'Tata Salt Iodised 1 kg', 'tata-salt-1kg', 'Tata', 'Masala & Salt',
    'masala-salt', 'salt', 28, 28, '1 kg', kSharmaKirana, rating: 4.7, ratingCount: 2210);
const ShotProduct kOil = ShotProduct(104, 'Fortune Sunflower Refined Oil 1 L', 'fortune-sunflower-oil-1l',
    'Fortune', 'Oil & Ghee', 'oil-ghee', 'oil', 175, 159, '1 L', kGuptaGeneral, rating: 4.3, ratingCount: 640);
const ShotProduct kParleG = ShotProduct(105, 'Parle-G Gold Biscuits 800 g', 'parle-g-gold-800g', 'Parle',
    'Biscuits & Snacks', 'biscuits-snacks', 'parleg', 85, 80, '800 g', kSharmaKirana, rating: 4.4, ratingCount: 410);
const ShotProduct kMaggi = ShotProduct(106, 'Maggi 2-Minute Masala Noodles 280 g', 'maggi-masala-noodles-280g',
    'Nestle', 'Instant Food', 'instant-food', 'maggi', 56, 54, '280 g', kGuptaGeneral, rating: 4.5, ratingCount: 1530);
const ShotProduct kBanana = ShotProduct(107, 'Banana Robusta (1 dozen)', 'banana-robusta-dozen', 'Fresh',
    'Fruits & Vegetables', 'fruits-vegetables', 'banana', 60, 54, '12 pcs', kJaipurFresh, rating: 4.2, ratingCount: 88);
const ShotProduct kTomato = ShotProduct(108, 'Tomato Hybrid 1 kg', 'tomato-hybrid-1kg', 'Fresh',
    'Fruits & Vegetables', 'fruits-vegetables', 'tomato', 40, 32, '1 kg', kJaipurFresh, rating: 4.1, ratingCount: 64);
const ShotProduct kOnion = ShotProduct(109, 'Onion (Pyaz) 1 kg', 'onion-1kg', 'Fresh', 'Fruits & Vegetables',
    'fruits-vegetables', 'onion', 45, 38, '1 kg', kJaipurFresh, rating: 4.3, ratingCount: 71);
const ShotProduct kApple = ShotProduct(110, 'Shimla Apple 1 kg', 'shimla-apple-1kg', 'Fresh', 'Fruits & Vegetables',
    'fruits-vegetables', 'apple', 180, 160, '1 kg', kJaipurFresh, rating: 4.4, ratingCount: 52);
const ShotProduct kTea = ShotProduct(111, 'Tata Tea Gold 500 g', 'tata-tea-gold-500g', 'Tata', 'Tea & Coffee',
    'tea-coffee', 'tea', 310, 285, '500 g', kSharmaKirana, rating: 4.6, ratingCount: 780);
const ShotProduct kButter = ShotProduct(112, 'Amul Butter 100 g', 'amul-butter-100g', 'Amul', 'Dairy & Bread',
    'dairy-bread', 'butter', 58, 58, '100 g', kShreeRamDairy, rating: 4.8, ratingCount: 1450);
const ShotProduct kDal = ShotProduct(113, 'Tata Sampann Toor Dal 1 kg', 'tata-sampann-toor-dal-1kg', 'Tata',
    'Atta, Rice & Dal', 'atta-rice-dal', 'dal', 199, 175, '1 kg', kSharmaKirana, rating: 4.5, ratingCount: 356);
const ShotProduct kRice = ShotProduct(114, 'India Gate Basmati Rice Classic 1 kg', 'india-gate-basmati-classic-1kg',
    'India Gate', 'Atta, Rice & Dal', 'atta-rice-dal', 'rice', 230, 199, '1 kg', kGuptaGeneral,
    rating: 4.5, ratingCount: 612);
const ShotProduct kSurf = ShotProduct(115, 'Surf Excel Easy Wash Detergent 1 kg', 'surf-excel-easy-wash-1kg',
    'Surf Excel', 'Cleaning Essentials', 'cleaning-essentials', 'surf', 140, 128, '1 kg', kAgarwalMart,
    rating: 4.4, ratingCount: 505);
const ShotProduct kGhee = ShotProduct(116, 'Amul Pure Ghee 1 L', 'amul-pure-ghee-1l', 'Amul', 'Oil & Ghee',
    'oil-ghee', 'ghee', 650, 615, '1 L', kGuptaGeneral, rating: 4.7, ratingCount: 830);

const ShotProduct kAtta10 = ShotProduct(117, 'Fortune Chakki Fresh Atta 10 kg', 'fortune-chakki-fresh-atta-10kg',
    'Fortune', 'Atta, Rice & Dal', 'atta-rice-dal', 'atta10', 520, 475, '10 kg', kSharmaKirana,
    rating: 4.4, ratingCount: 388);
const ShotProduct kBesan = ShotProduct(118, 'Rajdhani Besan 500 g', 'rajdhani-besan-500g', 'Rajdhani',
    'Atta, Rice & Dal', 'atta-rice-dal', 'besan', 70, 62, '500 g', kSharmaKirana, rating: 4.3, ratingCount: 205);
const ShotProduct kMoong = ShotProduct(119, 'Tata Sampann Moong Dal 1 kg', 'tata-sampann-moong-dal-1kg', 'Tata',
    'Atta, Rice & Dal', 'atta-rice-dal', 'moong', 180, 162, '1 kg', kSharmaKirana, rating: 4.5, ratingCount: 174);
const ShotProduct kDaawat = ShotProduct(120, 'Daawat Rozana Basmati Rice 5 kg', 'daawat-rozana-basmati-5kg',
    'Daawat', 'Atta, Rice & Dal', 'atta-rice-dal', 'daawat', 499, 425, '5 kg', kGuptaGeneral,
    rating: 4.4, ratingCount: 296, stock: 0);

const List<ShotProduct> kShotProducts = [
  kAtta, kMilk, kSalt, kOil, kParleG, kMaggi, kBanana, kTomato, kOnion, kApple, kTea, kButter, kDal, kRice,
  kSurf, kGhee, kAtta10, kBesan, kMoong, kDaawat,
];

ShotProduct shotProductBySlug(String slug) =>
    kShotProducts.firstWhere((p) => p.slug == slug, orElse: () => kAtta);

// ---------------------------------------------------------------------------
// Categories, markets, brands
// ---------------------------------------------------------------------------

class ShotCategory {
  const ShotCategory(this.id, this.title, this.slug, this.image, this.products);

  final int id;
  final String title;
  final String slug;
  final String image;
  final int products;
}

const List<ShotCategory> kShotCategories = [
  ShotCategory(31, 'Fruits & Vegetables', 'fruits-vegetables', 'cat-fruits', 64),
  ShotCategory(32, 'Dairy & Bread', 'dairy-bread', 'cat-dairy', 41),
  ShotCategory(33, 'Atta, Rice & Dal', 'atta-rice-dal', 'cat-atta', 88),
  ShotCategory(34, 'Oil & Ghee', 'oil-ghee', 'cat-oil', 37),
  ShotCategory(35, 'Masala & Salt', 'masala-salt', 'cat-masala', 52),
  ShotCategory(36, 'Biscuits & Snacks', 'biscuits-snacks', 'cat-snacks', 96),
  ShotCategory(37, 'Instant Food', 'instant-food', 'cat-instant', 33),
  ShotCategory(38, 'Tea & Coffee', 'tea-coffee', 'cat-tea', 29),
  ShotCategory(39, 'Cleaning Essentials', 'cleaning-essentials', 'cat-cleaning', 45),
  ShotCategory(40, 'Personal Care', 'personal-care', 'cat-personal', 58),
];

ShotCategory shotCategoryBySlug(String slug) =>
    kShotCategories.firstWhere((c) => c.slug == slug, orElse: () => kShotCategories[2]);

class ShotMarket {
  const ShotMarket(this.id, this.title, this.slug, this.image, this.color, this.stores, {this.parentId});

  /// Set for a local market (bazaar) inside a market category; home's "Markets near you" lists those.
  final int? parentId;

  final int id;
  final String title;
  final String slug;
  final String image;
  final String color;
  final int stores;
}

const List<ShotMarket> kShotMarkets = [
  ShotMarket(51, 'Grocery & Kirana', 'grocery-kirana', 'market-grocery', '#FFF1E6', 14),
  ShotMarket(52, 'Fruits & Vegetables', 'fruits-vegetables-market', 'market-fresh', '#E8F7EC', 9),
  ShotMarket(53, 'Dairy & Sweets', 'dairy-sweets', 'market-dairy', '#EAF3FF', 6),
  ShotMarket(54, 'Pharmacy', 'pharmacy', 'market-pharmacy', '#F3EDFF', 4),
  ShotMarket(55, 'Bakery', 'bakery', 'market-bakery', '#FFF7E0', 5),
  ShotMarket(56, 'Meat & Fish', 'meat-fish', 'market-meat', '#FFEBEE', 3),
  ShotMarket(57, 'Bapu Bazaar', 'bapu-bazaar', 'market-bapu', '#FFF1E6', 8, parentId: 51),
  ShotMarket(58, 'Raja Park Market', 'raja-park-market', 'market-rajapark', '#E8F7EC', 6, parentId: 52),
  ShotMarket(59, 'C-Scheme Market', 'c-scheme-market', 'market-cscheme', '#EAF3FF', 5, parentId: 51),
  ShotMarket(60, 'Johari Bazaar', 'johari-bazaar', 'market-johari', '#FFF7E0', 4, parentId: 53),
];

const List<(int, String, String, String)> kShotBrands = [
  (61, 'Amul', 'amul', 'brand-amul'),
  (62, 'Tata', 'tata', 'brand-tata'),
  (63, 'Aashirvaad', 'aashirvaad', 'brand-aashirvaad'),
  (64, 'Fortune', 'fortune', 'brand-fortune'),
  (65, 'Parle', 'parle', 'brand-parle'),
  (66, 'Nestle', 'nestle', 'brand-nestle'),
  (67, 'Britannia', 'britannia', 'brand-britannia'),
  (68, 'Haldiram\'s', 'haldirams', 'brand-haldirams'),
];

// ---------------------------------------------------------------------------
// Stand-in pictures
// ---------------------------------------------------------------------------

const Color _orange = Color(0xFFFF6A1F);

/// Every `shots/img/<name>.png` the fixtures use and how it is drawn.
final Map<String, ShotImageSpec> shotImageCatalog = {
  // Products.
  img('atta'): const ShotImageSpec(ShotArt.pack, Color(0xFFD9A441), 'Aashirvaad ATTA', accent: Color(0xFFFFF4D6)),
  img('milk'): const ShotImageSpec(ShotArt.pack, Color(0xFF1E6FD9), 'Amul Taaza', accent: Color(0xFFFFFFFF)),
  img('salt'): const ShotImageSpec(ShotArt.pack, Color(0xFFFFFFFF), 'TATA SALT', accent: Color(0xFF1565C0)),
  img('oil'): const ShotImageSpec(ShotArt.bottle, Color(0xFFF2B705), 'Fortune', accent: Color(0xFF1B5E20)),
  img('parleg'): const ShotImageSpec(ShotArt.pack, Color(0xFFF7C948), 'Parle-G', accent: Color(0xFFD32F2F)),
  img('maggi'): const ShotImageSpec(ShotArt.pack, Color(0xFFFFD200), 'MAGGI', accent: Color(0xFFC62828)),
  img('banana'): const ShotImageSpec(ShotArt.fruit, Color(0xFFF6D743), 'Banana'),
  img('tomato'): const ShotImageSpec(ShotArt.fruit, Color(0xFFE53935), 'Tomato'),
  img('onion'): const ShotImageSpec(ShotArt.veg, Color(0xFFB0487A), 'Onion', accent: Color(0xFF7CB342)),
  img('apple'): const ShotImageSpec(ShotArt.fruit, Color(0xFFC62828), 'Apple'),
  img('tea'): const ShotImageSpec(ShotArt.pack, Color(0xFF8E1B1B), 'Tata Tea GOLD', accent: Color(0xFFFFC107)),
  img('butter'): const ShotImageSpec(ShotArt.pack, Color(0xFFFFE082), 'Amul Butter', accent: Color(0xFF1565C0)),
  img('dal'): const ShotImageSpec(ShotArt.pack, Color(0xFFFFB300), 'Toor Dal', accent: Color(0xFF6D4C41)),
  img('rice'): const ShotImageSpec(ShotArt.pack, Color(0xFF3E2723), 'India Gate Basmati', accent: Color(0xFFFFD54F)),
  img('surf'): const ShotImageSpec(ShotArt.pack, Color(0xFF1976D2), 'Surf excel', accent: Color(0xFFFFFFFF)),
  img('ghee'): const ShotImageSpec(ShotArt.jar, Color(0xFFFFCA28), 'Amul GHEE', accent: Color(0xFF1565C0)),
  img('atta10'): const ShotImageSpec(ShotArt.pack, Color(0xFF2E7D32), 'Fortune Chakki Atta', accent: Color(0xFFFFF59D)),
  img('besan'): const ShotImageSpec(ShotArt.pack, Color(0xFFFFA000), 'Rajdhani Besan', accent: Color(0xFFB71C1C)),
  img('moong'): const ShotImageSpec(ShotArt.pack, Color(0xFF7CB342), 'Moong Dal', accent: Color(0xFFFFFFFF)),
  img('daawat'): const ShotImageSpec(ShotArt.pack, Color(0xFF4A148C), 'Daawat Rozana', accent: Color(0xFFFFD54F)),
  // Stores.
  img('logo-sharma'): const ShotImageSpec(ShotArt.logo, Color(0xFFE65100), 'SK'),
  img('logo-gupta'): const ShotImageSpec(ShotArt.logo, Color(0xFF2E7D32), 'GG'),
  img('logo-fresh'): const ShotImageSpec(ShotArt.logo, Color(0xFF43A047), 'JF'),
  img('logo-dairy'): const ShotImageSpec(ShotArt.logo, Color(0xFF1E88E5), 'SR'),
  img('logo-agarwal'): const ShotImageSpec(ShotArt.logo, Color(0xFF6A1B9A), 'AS'),
  img('store-banner-sharma'): const ShotImageSpec(ShotArt.market, Color(0xFFB84A12), 'Sharma Kirana Store',
      accent: Color(0xFFF59E0B)),
  img('store-banner-gupta'): const ShotImageSpec(ShotArt.market, Color(0xFF1B5E20), 'Gupta General Store',
      accent: Color(0xFF66BB6A)),
  img('store-banner-fresh'): const ShotImageSpec(ShotArt.market, Color(0xFF2E7D32), 'Fresh every morning',
      accent: Color(0xFFAED581)),
  img('store-banner-dairy'): const ShotImageSpec(ShotArt.market, Color(0xFF0D47A1), 'Shree Ram Dairy',
      accent: Color(0xFF64B5F6)),
  img('store-banner-agarwal'): const ShotImageSpec(ShotArt.market, Color(0xFF4A148C), 'Agarwal Supermart',
      accent: Color(0xFFBA68C8)),
  // Categories.
  img('cat-fruits'): const ShotImageSpec(ShotArt.fruit, Color(0xFFE53935), 'Fruits'),
  img('cat-dairy'): const ShotImageSpec(ShotArt.category, Color(0xFF1E6FD9), 'Dairy', accent: Color(0xFFFFFFFF)),
  img('cat-atta'): const ShotImageSpec(ShotArt.category, Color(0xFFD9A441), 'Atta', accent: Color(0xFFFFF4D6)),
  img('cat-oil'): const ShotImageSpec(ShotArt.bottle, Color(0xFFF2B705), 'Oil', accent: Color(0xFF1B5E20)),
  img('cat-masala'): const ShotImageSpec(ShotArt.category, Color(0xFFD84315), 'Masala', accent: Color(0xFFFFE0B2)),
  img('cat-snacks'): const ShotImageSpec(ShotArt.category, Color(0xFFF7C948), 'Snacks', accent: Color(0xFFD32F2F)),
  img('cat-instant'): const ShotImageSpec(ShotArt.category, Color(0xFFFFD200), 'Noodles', accent: Color(0xFFC62828)),
  img('cat-tea'): const ShotImageSpec(ShotArt.category, Color(0xFF8E1B1B), 'Tea', accent: Color(0xFFFFC107)),
  img('cat-cleaning'): const ShotImageSpec(ShotArt.category, Color(0xFF1976D2), 'Clean', accent: Color(0xFFFFFFFF)),
  img('cat-personal'): const ShotImageSpec(ShotArt.category, Color(0xFF00897B), 'Care', accent: Color(0xFFE0F2F1)),
  // Markets.
  img('market-grocery'): const ShotImageSpec(ShotArt.market, Color(0xFFB84A12), 'Grocery & Kirana',
      accent: Color(0xFFF59E0B)),
  img('market-fresh'): const ShotImageSpec(ShotArt.market, Color(0xFF2E7D32), 'Fruits & Vegetables',
      accent: Color(0xFF9CCC65)),
  img('market-dairy'): const ShotImageSpec(ShotArt.market, Color(0xFF1565C0), 'Dairy & Sweets',
      accent: Color(0xFF4FC3F7)),
  img('market-pharmacy'): const ShotImageSpec(ShotArt.market, Color(0xFF5E35B1), 'Pharmacy',
      accent: Color(0xFF9575CD)),
  img('market-bakery'): const ShotImageSpec(ShotArt.market, Color(0xFF8D6E63), 'Bakery', accent: Color(0xFFFFCC80)),
  img('market-meat'): const ShotImageSpec(ShotArt.market, Color(0xFFC62828), 'Meat & Fish', accent: Color(0xFFEF9A9A)),
  img('market-bapu'): const ShotImageSpec(ShotArt.market, Color(0xFFAD1457), 'Bapu Bazaar', accent: Color(0xFFFF8A65)),
  img('market-rajapark'): const ShotImageSpec(ShotArt.market, Color(0xFF00695C), 'Raja Park', accent: Color(0xFFAED581)),
  img('market-cscheme'): const ShotImageSpec(ShotArt.market, Color(0xFF283593), 'C-Scheme', accent: Color(0xFF4FC3F7)),
  img('market-johari'): const ShotImageSpec(ShotArt.market, Color(0xFFE65100), 'Johari Bazaar', accent: Color(0xFFFFD54F)),
  // Brands.
  img('brand-amul'): const ShotImageSpec(ShotArt.logo, Color(0xFF1565C0), 'Amul'),
  img('brand-tata'): const ShotImageSpec(ShotArt.logo, Color(0xFF0D47A1), 'TATA'),
  img('brand-aashirvaad'): const ShotImageSpec(ShotArt.logo, Color(0xFFD9A441), 'AA'),
  img('brand-fortune'): const ShotImageSpec(ShotArt.logo, Color(0xFF2E7D32), 'F'),
  img('brand-parle'): const ShotImageSpec(ShotArt.logo, Color(0xFFD32F2F), 'Parle'),
  img('brand-nestle'): const ShotImageSpec(ShotArt.logo, Color(0xFF546E7A), 'N'),
  img('brand-britannia'): const ShotImageSpec(ShotArt.logo, Color(0xFFC62828), 'B'),
  img('brand-haldirams'): const ShotImageSpec(ShotArt.logo, Color(0xFFEF6C00), 'H'),
  // Banners.
  img('banner-ration'): const ShotImageSpec(ShotArt.banner, _orange, 'Monthly ration in 30 min',
      accent: Color(0xFFFFB020), subtitle: 'Up to 20% off on atta, dal & oil'),
  img('banner-fresh'): const ShotImageSpec(ShotArt.banner, Color(0xFF2E7D32), 'Fresh from the mandi',
      accent: Color(0xFF9CCC65), subtitle: 'Fruits & sabzi picked every morning'),
  img('banner-dairy'): const ShotImageSpec(ShotArt.banner, Color(0xFF1565C0), 'Doodh, dahi, paneer',
      accent: Color(0xFF4FC3F7), subtitle: 'Delivered before 7 AM'),
  img('banner-store'): const ShotImageSpec(ShotArt.banner, Color(0xFF6A1B9A), 'Your local kirana, online',
      accent: Color(0xFFEC407A), subtitle: 'Order from shops you already trust'),
  // People.
  img('avatar-priya'): const ShotImageSpec(ShotArt.avatar, Color(0xFFEC407A), 'PV'),
  img('avatar-rider'): const ShotImageSpec(ShotArt.avatar, Color(0xFF00897B), 'RK'),
};
