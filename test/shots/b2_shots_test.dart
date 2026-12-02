// Before/after shots of the B2 screens (browse, search, categories, markets, wishlist, lists) and their
// sheets, with the interactions the plain route shots cannot do (typing in search, opening the filter and
// sort sheets, adding a shopping-list item).
//
//   flutter test test/shots/b2_shots_test.dart --dart-define=AASYOU_SHOTS=true --dart-define=AASYOU_SHOTS_TAG=after
//   only some: --dart-define=AASYOU_SHOTS_ONLY=search-typed,filter-sheet
//
// Writes reports/customer-redesign-2026-12/shots/<tag>-<name>-<light|dark>.png. Skipped without the define.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/shot_harness.dart';
import 'shot_app.dart';

class _B2Shot {
  const _B2Shot(this.name, this.screen, {this.prepare});

  final String name;
  final ShotScreen screen;
  final Future<void> Function(WidgetTester tester)? prepare;
}

Future<void> _tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text).first);
  await settleShot(tester);
}

Future<void> _typeInSearch(WidgetTester tester) async {
  await tester.enterText(find.byType(TextField).first, 'atta');
  // The page debounces the query by 400 ms before it asks the backend.
  await tester.pump(const Duration(milliseconds: 600));
  await settleShot(tester);
}

Future<void> _addShoppingItems(WidgetTester tester) async {
  // The page keeps the last list in Hive: the dark pass starts with the light pass's three items.
  if (!tester.any(find.text('Add First Item'))) return;
  var first = true;
  for (final item in ['Atta 5 kg', 'Toor dal', 'Fortune oil']) {
    if (first) {
      await _tapText(tester, 'Add First Item');
      first = false;
    } else {
      await tester.tap(find.text('List item').first);
      await settleShot(tester);
    }
    await tester.enterText(find.byType(TextField).first, item);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settleShot(tester);
  }
}

Future<void> _startShopping(WidgetTester tester) async {
  await _addShoppingItems(tester);
  // A list loaded from Hive comes back unchecked; "Start shopping" searches the checked items.
  final boxes = find.byType(Checkbox);
  for (var i = 0; i < boxes.evaluate().length; i++) {
    if (tester.widget<Checkbox>(boxes.at(i)).value != true) {
      await tester.tap(boxes.at(i));
      await tester.pump();
    }
  }
  await _tapText(tester, 'Start Shopping');
}

final List<_B2Shot> _shots = [
  const _B2Shot('category-products', ShotScreen.categoryProducts),
  const _B2Shot('category-products-sub', ShotScreen.categoryProductsSub),
  _B2Shot('filter-sheet', ShotScreen.categoryProducts, prepare: (t) => _tapText(t, 'Filter')),
  _B2Shot('sort-sheet', ShotScreen.categoryProducts, prepare: (t) => _tapText(t, 'Sort')),
  const _B2Shot('search', ShotScreen.search),
  const _B2Shot('search-typed', ShotScreen.search, prepare: _typeInSearch),
  const _B2Shot('search-results', ShotScreen.searchResults),
  const _B2Shot('categories', ShotScreen.categories),
  const _B2Shot('sub-categories', ShotScreen.subCategories),
  const _B2Shot('brands', ShotScreen.brands),
  const _B2Shot('markets', ShotScreen.markets),
  const _B2Shot('market-detail', ShotScreen.marketDetail),
  const _B2Shot('market-detail-stores', ShotScreen.marketDetailStores),
  const _B2Shot('wishlist', ShotScreen.wishlist),
  const _B2Shot('wishlist-products', ShotScreen.wishlistProducts),
  const _B2Shot('save-for-later', ShotScreen.saveForLater),
  const _B2Shot('shopping-list', ShotScreen.shoppingList),
  const _B2Shot('shopping-list-items', ShotScreen.shoppingList, prepare: _addShoppingItems),
  const _B2Shot('shopping-list-result', ShotScreen.shoppingList, prepare: _startShopping),
];

void main() {
  setUpAll(() async {
    if (kShotsEnabled) await ShotWorld.setUp();
  });
  tearDownAll(() async {
    if (kShotsEnabled) await ShotWorld.tearDown();
  });

  for (final shot in _shots) {
    testWidgets('b2 shot: ${shot.name}', (tester) async {
      ShotWorld.backend.requests.clear();
      ShotWorld.backend.unmatched.clear();
      final result = await shootLightAndDark(
        tester,
        shot.name,
        (_) => ShotApp(screen: shot.screen),
        before: ShotWorld.beforePump,
        prepare: shot.prepare,
        size: shot.screen.size,
      );
      if (result.errors.isNotEmpty || ShotWorld.backend.unmatched.isNotEmpty) {
        // ignore: avoid_print
        print('--- ${shot.name}: ${result.errors.length} render errors, '
            '${ShotWorld.backend.unmatched.length} unanswered requests');
        for (final e in result.errors.take(6)) {
          // ignore: avoid_print
          print('  ! $e');
        }
        for (final r in ShotWorld.backend.unmatched.take(6)) {
          // ignore: avoid_print
          print('  ? $r');
        }
      }
      for (final f in result.files) {
        expect(f.lengthSync(), greaterThan(10000), reason: f.path);
      }
    }, skip: !kShotsEnabled || !shotSelected(shot.name), timeout: const Timeout(Duration(minutes: 4)));
  }
}
