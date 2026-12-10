// Gallery of the customer shopping components (lib/widgets/ds: ds_commerce, ds_product_card, ds_shop_parts)
// in the real app themes, for design review:
//   flutter test test/shots/ds_shop_gallery_shots_test.dart --dart-define=AASYOU_SHOTS=true
// writes reports/customer-redesign-2026-12/shots/ds-shop-gallery-<light|dark>.png. Skipped without the define.
import 'package:aasyou/config/theme.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/shot_harness.dart';
import '../support/shot_images.dart';
import 'fixtures_catalog.dart';

void main() {
  late ShotAssetBundle bundle;

  setUpAll(() async {
    if (!kShotsEnabled) return;
    await loadShotFonts();
    bundle = ShotAssetBundle(await renderShotImages(shotImageCatalog));
  });

  testWidgets('shot: ds-shop-gallery', (tester) async {
    final result = await shootLightAndDark(
      tester,
      'ds-shop-gallery',
      (b) => DefaultAssetBundle(bundle: bundle, child: _Gallery(brightness: b)),
      size: const Size(412, 2200),
      tagged: false,
    );
    expect(result.errors, isEmpty, reason: result.errors.join('\n'));
  }, skip: !kShotsEnabled);
}

class _Gallery extends StatelessWidget {
  const _Gallery({required this.brightness});

  final Brightness brightness;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(builder: (context) {
        final ds = context.ds;
        Widget pic(String name, String title) => DsNetImage(path: img(name), fallbackText: title, background: ds.isDark ? ds.surfaceMuted : const Color(0xFFF7F8FA));
        Widget stepper(int qty, String name, {bool enabled = true}) => DsCartStepper(
            quantity: qty, productName: name, enabled: enabled, onAdd: () {}, onIncrement: () {}, onDecrement: () {});
        return Scaffold(
          backgroundColor: ds.bg,
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(DsSpace.lg),
              children: [
                DsAddressHeader(
                  place: 'C-Scheme',
                  address: 'B-42, Shanti Nagar, Jaipur, Rajasthan 302001',
                  onTap: () {},
                  actions: [
                    IconButton(onPressed: () {}, tooltip: 'Notifications', icon: const Icon(Icons.notifications_none_rounded)),
                  ],
                ),
                const SizedBox(height: DsSpace.md),
                const DsSearchField(hint: 'Search "atta"', onTap: _noop),
                const SizedBox(height: DsSpace.lg),
                DsOfferCard(
                  title: 'Monthly ration in 30 min',
                  subtitle: 'Up to 20% off on atta, dal & oil',
                  ctaLabel: 'Shop now',
                  image: pic('atta', 'Atta'),
                  onTap: () {},
                ),
                const SizedBox(height: DsSpace.xl),
                DsSectionHeader(title: 'Shop by category', onViewAll: () {}),
                const SizedBox(height: DsSpace.sm),
                Row(
                  children: [
                    for (final (n, t) in [('atta', 'Atta, Rice & Dal'), ('milk', 'Dairy & Bread'), ('banana', 'Fruits & Vegetables'), ('parleg', 'Snacks & Biscuits')])
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: DsCategoryTile(image: pic(n, t), label: t, onTap: () {}),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: DsSpace.xl),
                DsSectionHeader(title: 'Best sellers', onViewAll: () {}),
                const SizedBox(height: DsSpace.sm),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: DsProductCard(
                        image: pic('atta', 'Aashirvaad Atta'),
                        title: 'Aashirvaad Shudh Chakki Atta 5 kg',
                        unit: '5 kg',
                        percentOff: 7,
                        eta: '12 min',
                        rating: 4.6,
                        ratingCount: '1,284',
                        price: const DsPriceBlock(price: '₹265', mrp: '₹285', percentOff: 7, showPercent: false),
                        action: stepper(0, 'Aashirvaad Atta'),
                        onTap: () {},
                      ),
                    ),
                    const SizedBox(width: DsSpace.md),
                    Expanded(
                      child: DsProductCard(
                        image: pic('milk', 'Amul Taaza'),
                        title: 'Amul Taaza Toned Milk 1 L',
                        unit: '1 L',
                        eta: '12 min',
                        price: const DsPriceBlock(price: '₹68'),
                        action: stepper(2, 'Amul Taaza'),
                        onTap: () {},
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: DsSpace.md),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: DsProductCard(
                        image: pic('rice', 'India Gate'),
                        title: 'India Gate Basmati Rice Classic 1 kg',
                        unit: '1 kg',
                        outOfStock: true,
                        price: const DsPriceBlock(price: '₹199', mrp: '₹230', percentOff: 13, showPercent: false),
                        action: stepper(0, 'India Gate', enabled: false),
                        onTap: () {},
                      ),
                    ),
                    const SizedBox(width: DsSpace.md),
                    Expanded(
                      child: DsProductCard(
                        image: pic('oil', 'Fortune'),
                        title: 'Fortune Sunflower Refined Oil 1 L',
                        unit: '1 L',
                        percentOff: 9,
                        storeName: 'GUPTA GENERAL STORE',
                        price: const DsPriceBlock(price: '₹159', mrp: '₹175', percentOff: 9, showPercent: false),
                        action: DsCartStepper(quantity: 0, optionsLabel: '2 options', onAdd: () {}, onIncrement: () {}, onDecrement: () {}),
                        onTap: () {},
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: DsSpace.md),
                DsProductTile(
                  image: pic('salt', 'Tata Salt'),
                  title: 'Tata Salt Iodised 1 kg',
                  unit: '1 kg',
                  storeName: 'SHARMA KIRANA STORE',
                  price: const DsPriceBlock(price: '₹28', mrp: '₹30', percentOff: 7),
                  action: stepper(1, 'Tata Salt'),
                  onTap: () {},
                ),
                const SizedBox(height: DsSpace.xl),
                DsSectionHeader(title: 'Stores near you', onViewAll: () {}),
                const SizedBox(height: DsSpace.sm),
                DsStoreCard(
                  image: pic('atta', 'Sharma'),
                  name: 'SHARMA KIRANA STORE',
                  subtitle: 'Grocery · Raja Park',
                  rating: 4.6,
                  distance: '0.6 km',
                  eta: '25 min',
                  isOpen: true,
                  trailing: IconButton(onPressed: () {}, tooltip: 'Follow', icon: Icon(Icons.favorite_rounded, color: ds.error)),
                  onTap: () {},
                ),
                const SizedBox(height: DsSpace.md),
                SizedBox(
                  height: 236,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      DsStoreCard(
                        layout: DsStoreCardLayout.tile,
                        width: 200,
                        image: pic('banana', 'Fresh'),
                        name: 'FRESH FRUIT CORNER',
                        rating: 4.3,
                        distance: '1.2 km',
                        isOpen: true,
                        onTap: () {},
                      ),
                      const SizedBox(width: DsSpace.md),
                      DsStoreCard(
                        layout: DsStoreCardLayout.tile,
                        width: 200,
                        image: pic('tea', 'Gupta'),
                        name: 'GUPTA GENERAL STORE',
                        rating: 4.4,
                        distance: '0.9 km',
                        isOpen: false,
                        onTap: () {},
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: DsSpace.xl),
                DsCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Order status', style: DsText.cardTitle(ds)),
                      const SizedBox(height: DsSpace.md),
                      const DsOrderTimeline(steps: [
                        DsTimelineStep(title: 'Order placed', subtitle: '10:30 am', state: DsStepState.done),
                        DsTimelineStep(title: 'Packed', subtitle: '10:42 am', state: DsStepState.done),
                        DsTimelineStep(title: 'Out for delivery', subtitle: 'Arriving by 11:05 am', state: DsStepState.current),
                        DsTimelineStep(title: 'Delivered'),
                      ]),
                    ],
                  ),
                ),
                const SizedBox(height: DsSpace.md),
                DsCard(child: DsAddressChip(label: 'HOME', address: 'B-42, Shanti Nagar, Near Hanuman Mandir', onChange: () {})),
                const SizedBox(height: DsSpace.md),
                DsCartBar(
                  itemCount: 5,
                  total: '₹695',
                  savings: '₹70',
                  thumbnails: [pic('atta', 'a'), pic('salt', 's'), pic('oil', 'o')],
                  onTap: () {},
                ),
                const SizedBox(height: DsSpace.md),
                const DsEmptyState(icon: Icons.shopping_basket_outlined, title: 'Your cart is empty', message: 'Add atta, milk and more from shops near you.'),
              ],
            ),
          ),
        );
      }),
    );
  }
}

void _noop() {}
