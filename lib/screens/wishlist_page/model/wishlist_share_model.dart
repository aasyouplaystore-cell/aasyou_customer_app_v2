import 'package:aasyou/l10n/app_localizations.dart';

/// #133: a wishlist shared as `https://aasyou.com/share/wishlist/<token>`.
class WishlistShareLink {
  WishlistShareLink._();

  static final RegExp _token = RegExp(r'^[A-Za-z0-9]{20,64}$');

  /// The token in a `/share/wishlist/<token>` link (trailing slash and query
  /// allowed), or null for any other link.
  static String? tokenFromLink(Uri uri) {
    final segments = uri.pathSegments
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    if (segments.length < 3 ||
        segments[0].toLowerCase() != 'share' ||
        segments[1].toLowerCase() != 'wishlist') {
      return null;
    }
    final token = segments[2];
    return _token.hasMatch(token) ? token : null;
  }
}

double? _toDouble(dynamic v) => v == null ? null : double.tryParse('$v');
int _toInt(dynamic v) => int.tryParse('$v') ?? 0;
String _toStr(dynamic v) => v == null ? '' : '$v';

/// One item of a shared list, as GET /api/wishlists/shared/{token} returns it.
class SharedWishlistItem {
  const SharedWishlistItem({
    required this.title,
    required this.slug,
    required this.image,
    required this.storeName,
    required this.inStock,
    this.variantTitle,
    this.price,
    this.specialPrice,
    this.status,
  });

  final String title;
  final String slug;
  final String image;
  final String storeName;
  final String? variantTitle;
  final double? price;
  final double? specialPrice;
  final bool inStock;

  /// null = can be added; otherwise the reason it cannot (out_of_stock, ...).
  final String? status;

  /// The price the customer pays: the special price when it is a real discount.
  double? get sellingPrice {
    final sp = specialPrice;
    if (sp != null && sp > 0 && (price == null || sp < price!)) return sp;
    return price;
  }

  bool get hasDiscount => sellingPrice != null && price != null && sellingPrice! < price!;

  factory SharedWishlistItem.fromJson(Map json) {
    final product = json['product'] is Map ? json['product'] as Map : const {};
    final variant = json['variant'] is Map ? json['variant'] as Map : null;
    final store = json['store'] is Map ? json['store'] as Map : const {};
    final variantTitle = variant == null ? null : _toStr(variant['title']);
    return SharedWishlistItem(
      title: _toStr(product['title']),
      slug: _toStr(product['slug']),
      image: _toStr(product['image']),
      storeName: _toStr(store['name']),
      variantTitle: (variantTitle == null || variantTitle.isEmpty) ? null : variantTitle,
      price: _toDouble(json['price']),
      specialPrice: _toDouble(json['special_price']),
      inStock: json['in_stock'] == true,
      status: json['status']?.toString(),
    );
  }
}

class SharedWishlist {
  const SharedWishlist({required this.title, required this.items});

  final String title;
  final List<SharedWishlistItem> items;

  /// Parses the public payload; null when it is not a shared list.
  static SharedWishlist? fromResponse(dynamic body) {
    final data = body is Map ? body['data'] : null;
    if (body is! Map || body['success'] != true || data is! Map) return null;
    final items = data['items'] is List ? data['items'] as List : const [];
    return SharedWishlist(
      title: _toStr(data['title']),
      items: items.whereType<Map>().map(SharedWishlistItem.fromJson).toList(),
    );
  }
}

/// One line of the "add all to cart" result.
class WishlistCartResultItem {
  const WishlistCartResultItem({
    required this.title,
    required this.status,
    this.reason,
    this.message,
  });

  final String title;

  /// added | skipped | already_in_cart
  final String status;
  final String? reason;
  final String? message;

  bool get isSkipped => status == 'skipped';

  factory WishlistCartResultItem.fromJson(Map json) => WishlistCartResultItem(
        title: _toStr(json['title']),
        status: _toStr(json['status']),
        reason: json['reason']?.toString(),
        message: json['message']?.toString(),
      );

  /// Why it was skipped, in the app's language. A cart conflict keeps the
  /// server's message: it names the shop that blocks it.
  String reasonText(AppLocalizations l10n) {
    switch (reason) {
      case 'out_of_stock':
        return l10n.wishlistReasonOutOfStock;
      case 'store_closed':
        return l10n.wishlistReasonStoreClosed;
      case 'not_deliverable':
        return l10n.wishlistReasonNotDeliverable;
      case 'cart_conflict':
        return (message != null && message!.isNotEmpty)
            ? message!
            : l10n.wishlistReasonCartConflict;
      case 'cart_full':
        return l10n.wishlistReasonCartFull;
      case 'choose_variant':
        return l10n.wishlistReasonChooseVariant;
      default:
        return l10n.wishlistReasonUnavailable;
    }
  }
}

/// The result of POST .../add-to-cart (own list or a shared one).
class WishlistCartResult {
  const WishlistCartResult({
    required this.success,
    required this.message,
    required this.added,
    required this.skipped,
    required this.alreadyInCart,
    required this.items,
  });

  final bool success;
  final String message;
  final int added;
  final int skipped;
  final int alreadyInCart;
  final List<WishlistCartResultItem> items;

  List<WishlistCartResultItem> get skippedItems =>
      items.where((i) => i.isSkipped).toList();

  /// Something new reached the server cart, so the local cart must be refreshed.
  bool get cartChanged => added > 0;

  factory WishlistCartResult.fromResponse(dynamic body) {
    final map = body is Map ? body : const {};
    final data = map['data'] is Map ? map['data'] as Map : const {};
    final items = data['items'] is List ? data['items'] as List : const [];
    return WishlistCartResult(
      success: map['success'] == true,
      message: _toStr(map['message']),
      added: _toInt(data['added']),
      skipped: _toInt(data['skipped']),
      alreadyInCart: _toInt(data['already_in_cart']),
      items: items.whereType<Map>().map(WishlistCartResultItem.fromJson).toList(),
    );
  }
}
