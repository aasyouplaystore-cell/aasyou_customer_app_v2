// Widget tests for the customer shopping components (lib/widgets/ds/ds_commerce.dart, ds_product_card.dart,
// ds_shop_parts.dart): semantics, 48dp targets and contrast in the light and dark app themes.
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ds_test_support.dart';

void main() {
  for (final b in Brightness.values) {
    final mode = b == Brightness.dark ? 'dark' : 'light';

    group('DsPriceBlock / DsDiscountTag ($mode)', () {
      testWidgets('price, struck MRP and % off read as one line', (tester) async {
        await pumpKit(tester, b,
            child: const Column(children: [
              DsPriceBlock(price: '₹265', mrp: '₹285', percentOff: 7),
              DsPriceBlock(price: '₹56'),
              DsDiscountTag(percentOff: 12),
            ]));
        expect(find.bySemanticsLabel('Price ₹265, MRP ₹285, 7% off'), findsOneWidget);
        expect(find.bySemanticsLabel('₹56'), findsOneWidget);
        expect(find.text('12% off'), findsOneWidget);
        final mrp = tester.widget<Text>(find.text('₹285'));
        expect(mrp.style!.decoration, TextDecoration.lineThrough);
        await expectKitAccessible(tester);
      });

      testWidgets('no MRP or % off without a discount', (tester) async {
        await pumpKit(tester, b, child: const DsPriceBlock(price: '₹56', mrp: '₹56', percentOff: 0));
        expect(find.text('₹56'), findsOneWidget);
        expect(find.textContaining('off'), findsNothing);
      });
    });

    group('DsCartStepper ($mode)', () {
      testWidgets('Add pill when not in the cart: a named 48dp button', (tester) async {
        var added = 0;
        await pumpKit(tester, b,
            child: DsCartStepper(
              quantity: 0,
              productName: 'Tata Salt',
              onAdd: () => added++,
              onIncrement: () {},
              onDecrement: () {},
            ));
        final add = find.bySemanticsLabel('Add Tata Salt to cart');
        expect(tester.getSemantics(add), containsSemantics(isButton: true, hasTapAction: true, isEnabled: true));
        expect(tester.getSize(add).height, greaterThanOrEqualTo(48));
        await tester.tap(find.text('Add'));
        expect(added, 1);
        await expectKitAccessible(tester);
      });

      testWidgets('stepper once in the cart: − and + are 48dp, the count is announced', (tester) async {
        final taps = <String>[];
        await pumpKit(tester, b,
            child: DsCartStepper(
              quantity: 2,
              productName: 'Tata Salt',
              onAdd: () {},
              onIncrement: () => taps.add('+'),
              onDecrement: () => taps.add('-'),
            ));
        expect(find.bySemanticsLabel('2 in cart'), findsOneWidget);
        final inc = find.bySemanticsLabel('Increase quantity, Tata Salt');
        final dec = find.bySemanticsLabel('Decrease quantity, Tata Salt');
        expect(tester.getSize(inc), const Size(48, 48));
        expect(tester.getSize(dec), const Size(48, 48));
        await tester.tap(inc);
        await tester.tap(dec);
        expect(taps, ['+', '-']);
        await expectKitAccessible(tester);
      });

      testWidgets('out of stock: Add is disabled; at the limit + is disabled', (tester) async {
        var added = 0;
        await pumpKit(tester, b,
            child: Column(children: [
              DsCartStepper(quantity: 0, enabled: false, onAdd: () => added++, onIncrement: null, onDecrement: null),
              DsCartStepper(quantity: 5, canIncrement: false, onAdd: () {}, onIncrement: () {}, onDecrement: () {}),
            ]));
        await tester.tap(find.text('Add'));
        expect(added, 0);
        expect(tester.getSemantics(find.bySemanticsLabel('Add')), containsSemantics(isEnabled: false));
        expect(tester.getSemantics(find.bySemanticsLabel('Increase quantity')), containsSemantics(isEnabled: false));
      });
    });

    group('DsProductCard / DsProductTile ($mode)', () {
      Widget card({int qty = 0, bool outOfStock = false, VoidCallback? onTap}) => SizedBox(
            width: 184,
            child: DsProductCard(
              image: const DsNetImage(path: '', fallbackText: 'Aashirvaad Atta'),
              title: 'Aashirvaad Shudh Chakki Atta 5 kg',
              unit: '5 kg',
              percentOff: 7,
              eta: '12 min',
              rating: 4.6,
              ratingCount: '1,284',
              outOfStock: outOfStock,
              price: const DsPriceBlock(price: '₹265', mrp: '₹285', percentOff: 7, showPercent: false),
              action: DsCartStepper(
                quantity: qty,
                productName: 'Aashirvaad Atta',
                enabled: !outOfStock,
                onAdd: () {},
                onIncrement: () {},
                onDecrement: () {},
              ),
              onTap: onTap,
            ),
          );

      testWidgets('grid card: name, unit, ETA, rating, price; the picture opens the product', (tester) async {
        var opened = 0;
        await pumpKit(tester, b, child: card(onTap: () => opened++));
        expect(find.text('Aashirvaad Shudh Chakki Atta 5 kg'), findsOneWidget);
        expect(find.text('5 kg'), findsOneWidget);
        expect(find.text('12 min'), findsOneWidget);
        expect(find.text('7% off'), findsOneWidget); // corner tag
        // The card is one button whose label carries the name, unit, rating and price; Add stays its own button.
        final node = tester.getSemantics(find.bySemanticsLabel(RegExp('Aashirvaad Shudh Chakki Atta 5 kg')));
        expect(node, containsSemantics(isButton: true, hasTapAction: true));
        expect(node.label, allOf(contains('5 kg'), contains('Rated 4.6 out of 5, 1,284'), contains('Price ₹265, MRP ₹285, 7% off')));
        expect(find.bySemanticsLabel('Add Aashirvaad Atta to cart'), findsOneWidget);
        await tester.tap(find.text('5 kg'));
        expect(opened, 1);
        await expectKitAccessible(tester);
      });

      testWidgets('out of stock card: label instead of the discount tag, Add disabled', (tester) async {
        await pumpKit(tester, b, child: card(outOfStock: true));
        expect(find.text('Out of stock'), findsOneWidget);
        expect(find.text('7% off'), findsNothing);
        expect(tester.getSemantics(find.bySemanticsLabel('Add Aashirvaad Atta to cart')),
            containsSemantics(isEnabled: false));
      });

      testWidgets('grid row: Add sits on the same line for a one-line and a two-line name', (tester) async {
        Widget cell(String title, String product, DsPriceBlock price) => Expanded(
              child: DsProductCard(
                image: const DsNetImage(path: '', fallbackText: 'x'),
                title: title,
                percentOff: 0,
                price: price,
                action: DsCartStepper(
                  quantity: 0,
                  productName: product,
                  onAdd: () {},
                  onIncrement: null,
                  onDecrement: null,
                ),
              ),
            );
        await pumpKit(tester, b,
            child: SizedBox(
              // Three-column phone grid cell (~110 x 260), where the MRP wraps under the price.
              width: 228,
              height: 260,
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                cell('vivo 60', 'short', const DsPriceBlock(price: '₹9,999')),
                const SizedBox(width: 8),
                cell('Motorola Edge 70 Fusion 5G 8GB 256GB', 'long',
                    const DsPriceBlock(price: '₹19,999', mrp: '₹21,999', percentOff: 9, showPercent: false)),
              ]),
            ));
        final shortAdd = tester.getRect(find.bySemanticsLabel('Add short to cart'));
        final longAdd = tester.getRect(find.bySemanticsLabel('Add long to cart'));
        expect(shortAdd.bottom, moreOrLessEquals(longAdd.bottom, epsilon: 0.5));
      });

      testWidgets('list tile carries the same parts', (tester) async {
        await pumpKit(tester, b,
            child: DsProductTile(
              image: const DsNetImage(path: '', fallbackText: 'Tata Salt'),
              title: 'Tata Salt Iodised 1 kg',
              unit: '1 kg',
              storeName: 'SHARMA KIRANA STORE',
              price: const DsPriceBlock(price: '₹28'),
              action: DsCartStepper(quantity: 1, onAdd: () {}, onIncrement: () {}, onDecrement: () {}),
              onTap: () {},
            ));
        expect(find.text('Tata Salt Iodised 1 kg'), findsOneWidget);
        expect(find.text('SHARMA KIRANA STORE'), findsOneWidget);
        expect(find.bySemanticsLabel('1 in cart'), findsOneWidget);
        await expectKitAccessible(tester);
      });
    });

    group('DsCartBar ($mode)', () {
      testWidgets('one button: View cart, item count, total and savings', (tester) async {
        var opened = 0;
        await pumpKit(tester, b,
            child: DsCartBar(itemCount: 5, total: '₹695', savings: '₹70', onTap: () => opened++));
        final bar = find.bySemanticsLabel('View cart, 5 items, ₹695, You save ₹70');
        expect(tester.getSemantics(bar), containsSemantics(isButton: true, hasTapAction: true));
        expect(find.text('5 items · ₹695'), findsOneWidget);
        await tester.tap(find.text('View cart'));
        expect(opened, 1);
        await expectKitAccessible(tester);
      });

      testWidgets('singular item', (tester) async {
        await pumpKit(tester, b, child: DsCartBar(itemCount: 1, onTap: () {}));
        expect(find.text('1 item'), findsOneWidget);
      });
    });

    group('DsStoreCard ($mode)', () {
      testWidgets('row card: CAPS name, rating pill, distance, ETA, open state, read as one button', (tester) async {
        var opened = 0;
        await pumpKit(tester, b,
            child: DsStoreCard(
              image: const DsNetImage(path: '', fallbackText: 'Sharma'),
              name: 'SHARMA KIRANA STORE',
              subtitle: 'Grocery · Raja Park',
              rating: 4.6,
              distance: '0.6 km',
              eta: '25 min',
              isOpen: true,
              onTap: () => opened++,
            ));
        final card = find.bySemanticsLabel(
            'SHARMA KIRANA STORE, Grocery · Raja Park, Rated 4.6 out of 5, 0.6 km, 25 min, Open');
        expect(tester.getSemantics(card), containsSemantics(isButton: true));
        expect(find.text('Open'), findsOneWidget);
        await tester.tap(find.text('SHARMA KIRANA STORE'));
        expect(opened, 1);
        await expectKitAccessible(tester);
      });

      testWidgets('tile card shows Closed', (tester) async {
        await pumpKit(tester, b,
            child: DsStoreCard(
              layout: DsStoreCardLayout.tile,
              width: 220,
              image: const DsNetImage(path: '', fallbackText: 'Gupta'),
              name: 'GUPTA GENERAL STORE',
              isOpen: false,
              onTap: () {},
            ));
        expect(find.text('Closed'), findsOneWidget);
        await expectKitAccessible(tester);
      });
    });

    group('DsCategoryTile / DsOfferCard ($mode)', () {
      testWidgets('category tile and offer banner are named buttons', (tester) async {
        final taps = <String>[];
        await pumpKit(tester, b,
            child: Column(children: [
              SizedBox(
                width: 84,
                child: DsCategoryTile(
                  image: const DsNetImage(path: '', fallbackText: 'Atta'),
                  label: 'Atta, Rice & Dal',
                  onTap: () => taps.add('cat'),
                ),
              ),
              const SizedBox(height: 16),
              DsOfferCard(
                title: 'Monthly ration in 30 min',
                subtitle: 'Up to 20% off on atta, dal & oil',
                ctaLabel: 'Shop now',
                onTap: () => taps.add('offer'),
              ),
              const SizedBox(height: 16),
              DsOfferCard(title: 'Fresh fruits', ctaLabel: 'Order', style: DsOfferStyle.soft, onTap: () {}),
            ]));
        expect(tester.getSemantics(find.bySemanticsLabel('Atta, Rice & Dal')), containsSemantics(isButton: true));
        expect(
            tester.getSemantics(
                find.bySemanticsLabel('Monthly ration in 30 min, Up to 20% off on atta, dal & oil, Shop now')),
            containsSemantics(isButton: true));
        await tester.tap(find.text('Atta, Rice & Dal'));
        await tester.tap(find.text('Shop now'));
        expect(taps, ['cat', 'offer']);
        await expectKitAccessible(tester);
      });
    });

    group('DsAddressHeader / DsAddressChip ($mode)', () {
      testWidgets('header is one button that names the place; chip has a 48dp Change', (tester) async {
        final taps = <String>[];
        await pumpKit(tester, b,
            child: Column(children: [
              DsAddressHeader(
                place: 'C-Scheme',
                address: 'B-42, Shanti Nagar, Jaipur',
                onTap: () => taps.add('header'),
              ),
              DsAddressHeader(
                place: 'HOME',
                address: 'B-42, Shanti Nagar',
                etaMinutes: '25',
                onTap: () {},
              ),
              DsAddressChip(label: 'HOME', address: 'B-42, Shanti Nagar', onChange: () => taps.add('chip')),
            ]));
        expect(find.bySemanticsLabel('Deliver to, C-Scheme, B-42, Shanti Nagar, Jaipur, Change'), findsOneWidget);
        expect(find.text('Delivery in 25 min'), findsOneWidget);
        await tester.tap(find.text('C-Scheme'));
        final change = find.bySemanticsLabel('Change, Deliver to HOME');
        expect(tester.getSize(change).height, greaterThanOrEqualTo(48));
        await tester.tap(find.text('Change'));
        expect(taps, ['header', 'chip']);
        await expectKitAccessible(tester);
      });
    });

    group('DsOrderTimeline ($mode)', () {
      testWidgets('each step reads its title, state and time', (tester) async {
        await pumpKit(tester, b,
            child: const DsOrderTimeline(steps: [
              DsTimelineStep(title: 'Order placed', subtitle: '10:30 am', state: DsStepState.done),
              DsTimelineStep(title: 'Packed', subtitle: '10:42 am', state: DsStepState.done),
              DsTimelineStep(title: 'Out for delivery', subtitle: 'Arriving by 11:05 am', state: DsStepState.current),
              DsTimelineStep(title: 'Delivered'),
            ]));
        expect(find.bySemanticsLabel('Packed, Done, 10:42 am'), findsOneWidget);
        expect(find.bySemanticsLabel('Out for delivery, In progress, Arriving by 11:05 am'), findsOneWidget);
        expect(find.bySemanticsLabel('Delivered, Pending'), findsOneWidget);
        await expectKitAccessible(tester);
      });
    });

    group('DsNetImage ($mode)', () {
      testWidgets('an empty path shows a monogram, not a broken image', (tester) async {
        await pumpKit(tester, b,
            child: const SizedBox(width: 80, height: 80, child: DsNetImage(path: '', fallbackText: 'parle-G')));
        expect(find.text('P'), findsOneWidget);
        expect(find.byIcon(Icons.broken_image), findsNothing);
      });
    });
  }
}
