// Tablet sweep (Dec 2026, docs/TABLET-SWEEP-2026-12-11.md): targeted checks next to the screen matrix
// (test/tablet_matrix_*_test.dart):
// - similar products on the product page never squeeze cards under 120dp (foldables overflowed);
// - Followed Shops is a 2 / 3 column grid on tablets, the phone keeps its single list;
// - the "Order delivered" card stays a centred form-width column on tablets;
// - the order transactions search pill and status chips line up with the centred card list on tablets;
// - sheets and dialogs open as centred dialogs (or the filter side panel) inside the screen on every tablet,
//   including the short 7" and foldable landscapes;
// - forms keep laying out with the keyboard up in landscape (and portrait) on tablets;
// - the two pages only reachable by a tap (item feedback, shopping list results) lay out on every size.
import 'package:aasyou/screens/cart_page/widgets/address_selection_bottom_sheet.dart';
import 'package:aasyou/screens/home_page/widgets/tablet_rows.dart';
import 'package:aasyou/screens/my_orders/view/rate_your_exp_comments.dart';
import 'package:aasyou/screens/my_orders/widgets/order_result_view.dart';
import 'package:aasyou/screens/near_by_stores/widgets/store_banner_card.dart';
import 'package:aasyou/screens/order__transaction/widgets/order_transaction_card.dart';
import 'package:aasyou/screens/product_detail_page/widgets/similar_product_widget.dart';
import 'package:aasyou/screens/shopping_list_page/view/shopping_list_result_page.dart';
import 'package:aasyou/utils/widgets/custom_filter_bottom_sheet.dart';
import 'package:aasyou/utils/widgets/custom_product_card.dart';
import 'package:aasyou/utils/widgets/custom_sorting_bottom_sheet.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'shots/shot_app.dart';
import 'support/shot_harness.dart';
import 'support/tablet_matrix.dart';

MatrixSize _size(String name) => kMatrixSizes.firstWhere((s) => s.name == name);

/// The short and the wide tablets every sheet / keyboard check runs at.
final List<MatrixSize> _sheetSizes = [
  for (final n in ['7in-600x1024', '7in-1024x600', 'fold-673x841', 'fold-841x673', '10in-1280x800', '12in-1366x1024'])
    _size(n),
];

/// Rect of the visible surface of the open dialog (the `Dialog` widget itself fills the route).
Rect _dialogSurface(WidgetTester tester) {
  final dialog = find.byType(Dialog).last;
  return tester.getRect(find.descendant(of: dialog, matching: find.byType(Material)).first);
}

/// Opens [screen] at [size], runs [open] (taps), and returns the layout errors of both steps.
Future<List<String>> _openThen(
  WidgetTester tester,
  ShotScreen screen,
  Size size,
  Future<void> Function() open,
) async {
  final errors = await openMatrixScreen(tester, screen, size);
  errors.addAll(await captureLayoutErrors(tester, () async {
    await open();
    await settleShot(tester, rounds: 2);
  }));
  return errors;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pump();
  await tester.tap(finder.first, warnIfMissed: false);
  await tester.pump();
}

void main() {
  group('similar products columns', () {
    test('tablets: 4-5 cards of ~140dp, but a narrow product pane takes 3 instead of squeezing them', () {
      // The 720 portrait column and the panes beside the landscape gallery: unchanged.
      expect(SimilarProductWidget.tabletColumns(552), 4);
      expect(SimilarProductWidget.tabletColumns(672), 4);
      expect(SimilarProductWidget.tabletColumns(760), 5);
      expect(SimilarProductWidget.tabletColumns(1000), 5);
      // The product pane of a foldable (884x1104 / 841x673): 4 cards were ~100dp wide and overflowed.
      expect(SimilarProductWidget.tabletColumns(437), 3);
      expect(SimilarProductWidget.tabletColumns(414), 3);
      expect(SimilarProductWidget.tabletColumns(300), 3);
    });

    test('a card is never narrower than 120dp while the grid is at least 376dp wide', () {
      for (var w = 376.0; w <= 1200; w += 1) {
        final n = SimilarProductWidget.tabletColumns(w);
        expect((w - 8 * (n - 1)) / n, greaterThanOrEqualTo(120), reason: 'grid $w: $n columns');
        expect(n, inInclusiveRange(3, 5), reason: 'grid $w');
      }
    });
  });

  group('the real screens', () {
    setUpAll(setUpMatrix);
    tearDownAll(ShotWorld.tearDown);

    testWidgets('product page: similar product cards are at least 120dp wide on every tablet', (tester) async {
      final problems = <String>[];
      for (final s in kMatrixTablets) {
        final errors = await openMatrixScreen(tester, ShotScreen.productDetails, s.size);
        final cards = find.descendant(of: find.byType(SimilarProductWidget), matching: find.byType(CustomProductCard));
        if (cards.evaluate().isEmpty) {
          problems.add('${s.name}: no similar products');
        } else {
          final width = tester.getSize(cards.first).width;
          if (width < 120) problems.add('${s.name}: card ${width.toStringAsFixed(1)}dp');
        }
        if (errors.isNotEmpty) problems.add('${s.name}: ${errors.join(' | ')}');
        await closeMatrixScreen(tester);
      }
      expect(problems, isEmpty, reason: problems.join('\n'));
    }, timeout: const Timeout(Duration(minutes: 6)));

    testWidgets('followed shops: 2 cards a row on portrait tablets, 3 from 840dp, one list on phones',
        (tester) async {
      for (final s in kMatrixSizes) {
        final errors = await openMatrixScreen(tester, ShotScreen.followedShops, s.size);
        expect(errors, isEmpty, reason: '${s.name}: ${errors.join(' | ')}');
        final cards = find.byType(StoreBannerCard);
        expect(cards, findsNWidgets(2), reason: s.name);
        if (s.size.shortestSide < 600) {
          // Phones: today's single column, unchanged.
          expect(find.byKey(const ValueKey('followed-shops-tablet-grid')), findsNothing, reason: s.name);
          expect(tester.getTopLeft(cards.at(1)).dy, greaterThan(tester.getBottomLeft(cards.at(0)).dy - 1),
              reason: s.name);
        } else {
          final columns = tester.widget<TabletRow>(find.byType(TabletRow).first).columns;
          expect(columns, s.size.width >= 840 ? 3 : 2, reason: s.name);
          // Both shops share the first row, equally tall, inside the centred 1200 column.
          expect(tester.getTopLeft(cards.at(0)).dy, tester.getTopLeft(cards.at(1)).dy, reason: s.name);
          expect(tester.getSize(cards.at(0)).height, tester.getSize(cards.at(1)).height, reason: s.name);
          final row = tester.getRect(find.byType(TabletRow).first);
          expect(row.width, lessThanOrEqualTo(DsSize.maxPageWidth), reason: s.name);
          expect(row.center.dx, closeTo(s.size.width / 2, 1), reason: s.name);
        }
        await closeMatrixScreen(tester);
      }
    }, timeout: const Timeout(Duration(minutes: 6)));

    testWidgets('order delivered: the address card is a centred form-width column on tablets', (tester) async {
      for (final s in kMatrixSizes) {
        final errors = await openMatrixScreen(tester, ShotScreen.orderDelivered, s.size);
        expect(errors, isEmpty, reason: '${s.name}: ${errors.join(' | ')}');
        final card = tester.getRect(find.descendant(of: find.byType(OrderResultView), matching: find.byType(DsCard)));
        if (s.size.shortestSide >= 600) {
          expect(card.width, lessThanOrEqualTo(DsSize.maxFormWidth), reason: s.name);
          expect(card.center.dx, closeTo(s.size.width / 2, 1), reason: s.name);
        } else {
          // Phones: the full width minus the 20dp page padding, as before.
          expect(card.width, closeTo(s.size.width - 2 * DsSpace.xl, 0.5), reason: s.name);
        }
        await closeMatrixScreen(tester);
      }
    }, timeout: const Timeout(Duration(minutes: 6)));

    testWidgets('order transactions: search and chips line up with the card column on tablets', (tester) async {
      for (final s in kMatrixSizes) {
        final errors = await openMatrixScreen(tester, ShotScreen.orderTransactions, s.size);
        expect(errors, isEmpty, reason: '${s.name}: ${errors.join(' | ')}');
        final search = tester.getRect(find.byType(DsSearchField));
        final chip = tester.getRect(find.byType(DsPillChip).first);
        final card = tester.getRect(find.byType(OrderTransactionCard).first);
        if (s.size.shortestSide >= 600) {
          expect(card.width, lessThanOrEqualTo(DsSize.maxContentWidth), reason: s.name);
          expect(search.left, closeTo(card.left, 1), reason: '${s.name}: search $search, card $card');
          expect(search.right, closeTo(card.right, 1), reason: '${s.name}: search $search, card $card');
          expect(chip.left, closeTo(card.left, 1), reason: '${s.name}: chip $chip, card $card');
        } else {
          // Phones: as before, the search pill spans the width minus 16dp a side and the chips start at 16dp.
          expect(search.left, closeTo(DsSpace.lg, 0.5), reason: s.name);
          expect(search.width, closeTo(s.size.width - 2 * DsSpace.lg, 0.5), reason: s.name);
          expect(chip.left, closeTo(DsSpace.lg, 0.5), reason: s.name);
        }
        await closeMatrixScreen(tester);
      }
    }, timeout: const Timeout(Duration(minutes: 6)));

    group('sheets and dialogs on tablets', () {
      Future<void> checkDialog(
        WidgetTester tester,
        ShotScreen screen,
        Future<void> Function() open, {
        required Finder content,
        bool side = false,
      }) async {
        final problems = <String>[];
        for (final s in _sheetSizes) {
          final errors = await _openThen(tester, screen, s.size, open);
          if (errors.isNotEmpty) problems.add('${s.name}: ${errors.join(' | ')}');
          if (content.evaluate().isEmpty) {
            problems.add('${s.name}: did not open');
          } else {
            final rect = _dialogSurface(tester);
            final screenRect = Offset.zero & s.size;
            if (!screenRect.inflate(0.5).contains(rect.topLeft) || !screenRect.inflate(0.5).contains(rect.bottomRight)) {
              problems.add('${s.name}: $rect leaves the screen');
            }
            final maxWidth = side ? DsSheetDialog.sideWidth : DsSheetDialog.centerMaxWidth;
            if (rect.width > maxWidth + 0.5) problems.add('${s.name}: ${rect.width} wide');
            if (!side && (rect.center.dx - s.size.width / 2).abs() > 1) problems.add('${s.name}: not centred');
            if (side && (rect.right - s.size.width).abs() > DsSpace.xxl + 1) problems.add('${s.name}: not at the end');
          }
          await closeMatrixScreen(tester);
        }
        expect(problems, isEmpty, reason: problems.join('\n'));
      }

      testWidgets('home: the delivery location sheet', (tester) async {
        await checkDialog(
          tester,
          ShotScreen.home,
          () => _tap(tester, find.textContaining('Jaipur, Rajasthan')),
          content: find.byKey(const ValueKey('ds-sheet-dialog')),
        );
      }, timeout: const Timeout(Duration(minutes: 6)));

      testWidgets('cart: the delivery address picker', (tester) async {
        await checkDialog(
          tester,
          ShotScreen.cart,
          () => _tap(tester, find.text('Change')),
          content: find.byType(AddressSelectionBottomSheet),
        );
      }, timeout: const Timeout(Duration(minutes: 6)));

      testWidgets('product list: sort is a centred dialog', (tester) async {
        await checkDialog(
          tester,
          ShotScreen.categoryProducts,
          () => _tap(tester, find.text('Sort')),
          content: find.byType(CustomSortBottomSheet),
        );
      }, timeout: const Timeout(Duration(minutes: 6)));

      testWidgets('product list: filters are a side panel', (tester) async {
        await checkDialog(
          tester,
          ShotScreen.categoryProducts,
          () => _tap(tester, find.text('Filter')),
          content: find.byType(CustomFilterBottomSheet),
          side: true,
        );
      }, timeout: const Timeout(Duration(minutes: 6)));

      testWidgets('rate experience: the seller feedback sheet', (tester) async {
        await checkDialog(
          tester,
          ShotScreen.rateExperience,
          () => _tap(tester, find.text('Leave Seller Feedback')),
          content: find.byKey(const ValueKey('ds-sheet-dialog')),
        );
      }, timeout: const Timeout(Duration(minutes: 6)));

      testWidgets('account: the logout confirmation', (tester) async {
        await checkDialog(
          tester,
          ShotScreen.account,
          () => _tap(tester, find.text('Logout')),
          content: find.byType(DsDialog),
        );
      }, timeout: const Timeout(Duration(minutes: 6)));
    });

    group('pages only reachable by a tap', () {
      // Their route needs objects from the page before (order items, the shopping list bloc), so they are
      // opened the way a customer gets there, at every size of the matrix.
      Future<void> checkFlow(
        WidgetTester tester,
        ShotScreen start,
        String shotName,
        Future<void> Function() go,
        Finder page,
      ) async {
        final problems = <String>[];
        for (final s in kMatrixSizes) {
          final errors = await _openThen(tester, start, s.size, go);
          if (page.evaluate().isEmpty) problems.add('${s.name}: did not open');
          await maybeWriteMatrixShot(tester, '$shotName-${s.name}', s.size);
          if (errors.isNotEmpty) problems.add('${s.name}: ${errors.toSet().join(' | ')}');
          await closeMatrixScreen(tester);
        }
        expect(problems, isEmpty, reason: problems.join('\n'));
      }

      testWidgets('rate experience -> item feedback', (tester) async {
        await checkFlow(
          tester,
          ShotScreen.rateExperience,
          'rate-your-exp-comments',
          () => _tap(tester, find.text('Leave Item Feedback')),
          find.byType(RateYourExpComments),
        );
      }, timeout: const Timeout(Duration(minutes: 8)));

      testWidgets('shopping list -> results', (tester) async {
        await checkFlow(
          tester,
          ShotScreen.shoppingList,
          'shopping-list-result',
          () async {
            // As test/shots/b2_shots_test.dart: the page keeps the last list in Hive, so only the first size
            // types an item; later sizes start with that item (unchecked) and just tick it.
            await settleShot(tester, rounds: 1);
            final first = find.text('Add First Item');
            if (tester.any(first)) {
              await _tap(tester, first);
              await settleShot(tester, rounds: 1);
              await tester.enterText(find.byType(TextField).first, 'Atta 5 kg');
              await tester.testTextInput.receiveAction(TextInputAction.done);
              await settleShot(tester, rounds: 1);
            }
            final boxes = find.byType(Checkbox);
            for (var i = 0; i < boxes.evaluate().length; i++) {
              if (tester.widget<Checkbox>(boxes.at(i)).value != true) await _tap(tester, boxes.at(i));
            }
            await _tap(tester, find.text('Start Shopping'));
            await settleShot(tester, rounds: 3);
          },
          find.byType(ShoppingListResultPage),
        );
      }, timeout: const Timeout(Duration(minutes: 8)));
    });

    group('keyboard up on tablets', () {
      // A tablet keyboard takes about 45% of a landscape screen and 30% of a portrait one.
      double keyboard(Size size) => size.height * (size.width > size.height ? 0.45 : 0.3);

      for (final screen in [
        ShotScreen.login,
        ShotScreen.otp,
        ShotScreen.register,
        ShotScreen.forgotPassword,
        ShotScreen.referralEntry,
        ShotScreen.mobileVerification,
        ShotScreen.emailVerification,
        ShotScreen.userProfile,
        ShotScreen.addMoney,
        ShotScreen.promoCodes,
        ShotScreen.search,
        ShotScreen.shoppingList,
        ShotScreen.cart,
        ShotScreen.rateExperience,
        ShotScreen.locationPicker,
        ShotScreen.storesTab,
      ]) {
        testWidgets('${screen.shotName}: no layout error with the keyboard up', (tester) async {
          final problems = <String>[];
          for (final s in kMatrixTablets) {
            final errors = await openMatrixScreen(tester, screen, s.size);
            errors.addAll(await captureLayoutErrors(tester, () async {
              tester.view.viewInsets = FakeViewPadding(bottom: keyboard(s.size) * tester.view.devicePixelRatio);
              await settleShot(tester, rounds: 1);
            }));
            if (errors.isNotEmpty) problems.add('${s.name}: ${errors.toSet().join(' | ')}');
            tester.view.resetViewInsets();
            await closeMatrixScreen(tester);
          }
          expect(problems, isEmpty, reason: problems.join('\n'));
        }, timeout: const Timeout(Duration(minutes: 8)));
      }
    });
  });
}
