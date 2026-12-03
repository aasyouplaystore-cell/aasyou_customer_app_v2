import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:aasyou/config/global.dart';
import 'package:aasyou/config/helper.dart';
import 'package:aasyou/config/theme.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/widgets/ds/ds.dart';

import '../model/wishlist_share_model.dart';
import '../repo/wishlist_repo.dart';
import '../widgets/wishlist_cart_actions.dart';
import 'package:aasyou/utils/store_name_display.dart';

/// #133: a wishlist someone shared (`aasyou.com/share/wishlist/<token>`).
/// Read-only: the list name and its items. "Add all to cart" puts the items
/// into the viewer's OWN cart and needs a login.
class SharedWishlistPage extends StatefulWidget {
  const SharedWishlistPage({super.key, required this.token});

  final String token;

  @override
  State<SharedWishlistPage> createState() => _SharedWishlistPageState();
}

class _SharedWishlistPageState extends State<SharedWishlistPage> {
  SharedWishlist? _list;
  bool _failed = false;
  bool _adding = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _failed = false;
      _list = null;
    });
    SharedWishlist? list;
    try {
      list = widget.token.isEmpty ? null : await UserWishlistRepository().fetchSharedWishlist(token: widget.token);
    } catch (_) {
      list = null;
    }
    if (!mounted) return;
    setState(() {
      _list = list;
      _failed = list == null;
    });
  }

  bool get _isLoggedIn => Global.userData != null && (Global.token ?? '').isNotEmpty;

  Future<void> _addAll() async {
    if (!_isLoggedIn) {
      await GoRouter.of(context).push(AppRoutes.login);
      if (mounted) setState(() {});
      return;
    }
    if (_adding) return;
    setState(() => _adding = true);
    await WishlistCartActions.addAll(
      context,
      () => UserWishlistRepository().addSharedToCart(token: widget.token),
    );
    if (mounted) setState(() => _adding = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ds = context.ds;
    final list = _list;

    Widget body;
    Widget? bottom;
    if (_failed) {
      body = DsEmptyState(
        icon: Icons.link_off_rounded,
        title: l10n.sharedWishlistNotFound,
        actionLabel: l10n.retry,
        onAction: _load,
      );
    } else if (list == null) {
      body = const Center(child: DsLoader());
    } else {
      body = ListView(
        // Tablets: a centred DsSize.maxFormWidth column.
        padding: context.isTablet
            ? DsLayout.pageInsets(context, top: DsSpace.lg, bottom: DsSpace.lg, maxWidth: DsSize.maxFormWidth)
            : const EdgeInsets.all(DsSpace.lg),
        children: [
          Text(
            '${l10n.wishlistItemsCount(list.items.length)} · ${l10n.sharedWishlistNote}',
            style: DsText.subtitle(ds),
          ),
          const SizedBox(height: DsSpace.md),
          for (final item in list.items) ...[
            _itemTile(item, l10n),
            const SizedBox(height: DsSpace.md),
          ],
        ],
      );
      if (list.items.isNotEmpty) {
        bottom = DsBottomBar(
          child: DsButton(
            label: _isLoggedIn ? l10n.wishlistAddAllToCart : l10n.sharedWishlistLoginToAdd,
            icon: _isLoggedIn ? Icons.add_shopping_cart_rounded : Icons.login_rounded,
            loading: _adding,
            onPressed: _adding ? null : _addAll,
          ),
        );
      }
    }

    return Scaffold(
      backgroundColor: ds.bg,
      appBar: AppBar(
        title: Text(
          (list != null && list.title.isNotEmpty) ? list.title : l10n.sharedWishlistTitle,
        ),
      ),
      body: body,
      bottomNavigationBar: bottom == null || !context.isTablet
          ? bottom
          : ColoredBox(color: ds.surface, child: DsContent(maxWidth: DsSize.maxFormWidth, child: bottom)),
    );
  }

  Widget _itemTile(SharedWishlistItem item, AppLocalizations l10n) {
    final ds = context.ds;
    final price = item.sellingPrice;
    String money(double v) => '${AppHelpers.currency}${v.toStringAsFixed(v.truncateToDouble() == v ? 0 : 2)}';
    final subtitle = [item.variantTitle, item.storeName.toStoreDisplayName()]
        .whereType<String>()
        .where((s) => s.isNotEmpty)
        .join(' · ');
    return DsCard(
      padding: const EdgeInsets.all(DsSpace.md),
      onTap: item.slug.isEmpty
          ? null
          : () => GoRouter.of(context).push(
                AppRoutes.productDetailPage,
                extra: {'productSlug': item.slug},
              ),
      child: Row(
        children: [
          DsNetImage(
            path: item.image,
            fallbackText: item.title,
            width: 72,
            height: 72,
            padding: const EdgeInsets.all(DsSpace.xs),
            memCacheWidth: 160,
          ),
          const SizedBox(width: DsSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                    color: ds.textStrong,
                    fontFamily: AppTheme.fontFamily,
                  ),
                ),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: DsText.caption(ds)),
                ],
                const SizedBox(height: DsSpace.xs + 2),
                Row(
                  children: [
                    if (price != null)
                      Flexible(
                        child: DsPriceBlock(
                          price: money(price),
                          mrp: item.hasDiscount ? money(item.price!) : null,
                          showPercent: false,
                        ),
                      ),
                    if (!item.inStock) ...[
                      const SizedBox(width: DsSpace.sm),
                      Text(
                        l10n.wishlistReasonOutOfStock,
                        style: DsText.caption(ds).copyWith(color: ds.error, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
