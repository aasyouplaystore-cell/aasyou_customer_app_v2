import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/wishlist_page/model/wishlist_share_model.dart';

void main() {
  const token = 'aB3dE5fG7hJ9kL1mN3pQ5rS7tU9vW1xY3zA5bC7d';

  group('WishlistShareLink.tokenFromLink', () {
    test('reads the token from the shared link, with or without the trailing slash', () {
      expect(WishlistShareLink.tokenFromLink(Uri.parse('https://aasyou.com/share/wishlist/$token')), token);
      expect(WishlistShareLink.tokenFromLink(Uri.parse('https://aasyou.com/share/wishlist/$token/')), token);
      expect(WishlistShareLink.tokenFromLink(Uri.parse('https://aasyou.com/SHARE/Wishlist/$token/?utm=wa')), token);
    });

    test('ignores links that are not a shared wishlist', () {
      expect(WishlistShareLink.tokenFromLink(Uri.parse('https://aasyou.com/share/wishlist/')), isNull);
      expect(WishlistShareLink.tokenFromLink(Uri.parse('https://aasyou.com/share/wishlist/short')), isNull);
      expect(WishlistShareLink.tokenFromLink(Uri.parse('https://aasyou.com/share/products/rice-1kg/')), isNull);
      expect(WishlistShareLink.tokenFromLink(Uri.parse('https://aasyou.com/wishlist/$token')), isNull);
      expect(WishlistShareLink.tokenFromLink(Uri.parse('https://aasyou.com/products/$token')), isNull);
      expect(WishlistShareLink.tokenFromLink(Uri.parse('https://aasyou.com/share/wishlist/abc%27--$token')), isNull);
    });
  });

  group('SharedWishlist.fromResponse', () {
    Map<String, dynamic> payload() => {
          'success': true,
          'data': {
            'title': 'guru',
            'items_count': 2,
            'items': [
              {
                'product': {'id': 1, 'title': 'Rice 1kg', 'slug': 'rice-1kg', 'image': 'https://cdn/r.jpg'},
                'variant': {'id': 11, 'title': 'Default'},
                'store': {'name': 'Ram Store', 'slug': 'ram-store'},
                'price': 100,
                'special_price': 90,
                'in_stock': true,
                'status': null,
              },
              {
                'product': {'id': 2, 'title': 'Oil 1L', 'slug': 'oil-1l', 'image': ''},
                'variant': null,
                'store': {'name': 'Ram Store', 'slug': 'ram-store'},
                'price': '150.50',
                'special_price': 0,
                'in_stock': false,
                'status': 'out_of_stock',
              },
            ],
          },
        };

    test('parses the public payload', () {
      final list = SharedWishlist.fromResponse(payload())!;
      expect(list.title, 'guru');
      expect(list.items, hasLength(2));
      final rice = list.items.first;
      expect(rice.title, 'Rice 1kg');
      expect(rice.variantTitle, 'Default');
      expect(rice.storeName, 'Ram Store');
      expect(rice.sellingPrice, 90);
      expect(rice.hasDiscount, isTrue);
      expect(rice.inStock, isTrue);
      final oil = list.items.last;
      expect(oil.variantTitle, isNull);
      expect(oil.sellingPrice, 150.5, reason: 'a zero special price is no discount');
      expect(oil.hasDiscount, isFalse);
      expect(oil.inStock, isFalse);
      expect(oil.status, 'out_of_stock');
    });

    test('a failed or odd response gives null', () {
      expect(SharedWishlist.fromResponse(null), isNull);
      expect(SharedWishlist.fromResponse('oops'), isNull);
      expect(SharedWishlist.fromResponse({'success': false, 'message': 'gone', 'data': null}), isNull);
    });
  });

  group('WishlistCartResult', () {
    final l10n = lookupAppLocalizations(const Locale('en'));

    Map<String, dynamic> response() => {
          'success': true,
          'message': '2 item(s) added to the cart, 3 could not be added.',
          'data': {
            'added': 2,
            'skipped': 3,
            'already_in_cart': 1,
            'items': [
              {'title': 'Rice 1kg', 'status': 'added', 'reason': null, 'message': null},
              {'title': 'Dal 1kg', 'status': 'added', 'reason': null, 'message': null},
              {'title': 'Sugar', 'status': 'already_in_cart', 'reason': 'already_in_cart', 'message': 'Already in your cart'},
              {'title': 'Oil 1L', 'status': 'skipped', 'reason': 'out_of_stock', 'message': 'Out of stock'},
              {
                'title': 'Atta 5kg',
                'status': 'skipped',
                'reason': 'cart_conflict',
                'message': 'Mohan Store only offers self pickup, so its items cannot be in the same cart as another shop.',
              },
              {'title': 'Ghee', 'status': 'skipped', 'reason': 'something_new', 'message': 'x'},
            ],
          },
        };

    test('counts and lists the skipped items', () {
      final result = WishlistCartResult.fromResponse(response());
      expect(result.success, isTrue);
      expect(result.added, 2);
      expect(result.skipped, 3);
      expect(result.alreadyInCart, 1);
      expect(result.cartChanged, isTrue);
      expect(result.skippedItems.map((i) => i.title), ['Oil 1L', 'Atta 5kg', 'Ghee']);
    });

    test('explains each skip in the app language; a cart conflict keeps the shop-specific message', () {
      final skipped = WishlistCartResult.fromResponse(response()).skippedItems;
      expect(skipped[0].reasonText(l10n), l10n.wishlistReasonOutOfStock);
      expect(skipped[1].reasonText(l10n), startsWith('Mohan Store only offers self pickup'));
      expect(skipped[2].reasonText(l10n), l10n.wishlistReasonUnavailable, reason: 'unknown reasons fall back');
      expect(
        const WishlistCartResultItem(title: 'x', status: 'skipped', reason: 'cart_conflict').reasonText(l10n),
        l10n.wishlistReasonCartConflict,
      );
      expect(
        const WishlistCartResultItem(title: 'x', status: 'skipped', reason: 'not_deliverable').reasonText(l10n),
        l10n.wishlistReasonNotDeliverable,
      );
    });

    test('nothing added (all already in cart) does not touch the local cart', () {
      final result = WishlistCartResult.fromResponse({
        'success': true,
        'message': 'The available items are already in your cart.',
        'data': {'added': 0, 'skipped': 0, 'already_in_cart': 2, 'items': []},
      });
      expect(result.cartChanged, isFalse);
      expect(result.skippedItems, isEmpty);
    });

    test('an error body parses to an empty failed result', () {
      final result = WishlistCartResult.fromResponse({'success': false, 'message': 'Wishlist not found', 'data': []});
      expect(result.success, isFalse);
      expect(result.added, 0);
      expect(result.items, isEmpty);
      expect(WishlistCartResult.fromResponse(null).success, isFalse);
    });
  });
}
