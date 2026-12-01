import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:aasyou/config/global.dart';
import 'package:aasyou/config/helper.dart';
import 'package:aasyou/config/theme.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/utils/widgets/custom_image_container.dart';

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
      list = widget.token.isEmpty
          ? null
          : await UserWishlistRepository().fetchSharedWishlist(token: widget.token);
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
    final list = _list;

    Widget body;
    if (_failed) {
      body = Center(
        child: Padding(
          padding: EdgeInsets.all(24.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.link_off, size: 40.r, color: Colors.grey),
              SizedBox(height: 8.h),
              Text(l10n.sharedWishlistNotFound, textAlign: TextAlign.center),
              SizedBox(height: 8.h),
              TextButton(onPressed: _load, child: Text(l10n.retry)),
            ],
          ),
        ),
      );
    } else if (list == null) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      body = Column(
        children: [
          Container(
            width: double.infinity,
            color: Theme.of(context).colorScheme.surface,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
            child: Text(
              '${l10n.wishlistItemsCount(list.items.length)} · ${l10n.sharedWishlistNote}',
              style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade700, fontFamily: AppTheme.fontFamily),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              itemCount: list.items.length,
              separatorBuilder: (_, __) => SizedBox(height: 8.h),
              itemBuilder: (_, i) => _itemTile(list.items[i], l10n),
            ),
          ),
          if (list.items.isNotEmpty)
            SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.all(12.w),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryColor),
                    onPressed: _adding ? null : _addAll,
                    icon: _adding
                        ? SizedBox(
                            width: 16.w,
                            height: 16.w,
                            child: const CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(_isLoggedIn ? Icons.add_shopping_cart : Icons.login),
                    label: Text(_isLoggedIn ? l10n.wishlistAddAllToCart : l10n.sharedWishlistLoginToAdd),
                  ),
                ),
              ),
            ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          (list != null && list.title.isNotEmpty) ? list.title : l10n.sharedWishlistTitle,
        ),
      ),
      body: body,
    );
  }

  Widget _itemTile(SharedWishlistItem item, AppLocalizations l10n) {
    final price = item.sellingPrice;
    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(10.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(10.r),
        onTap: item.slug.isEmpty
            ? null
            : () => GoRouter.of(context).push(
                  AppRoutes.productDetailPage,
                  extra: {'productSlug': item.slug},
                ),
        child: Padding(
          padding: EdgeInsets.all(8.w),
          child: Row(
            children: [
              CustomImageContainer(
                imagePath: item.image,
                width: 64.w,
                height: 64.w,
                borderRadius: BorderRadius.circular(8.r),
                memCacheWidth: 160,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500, fontFamily: AppTheme.fontFamily),
                    ),
                    if (item.variantTitle != null || item.storeName.isNotEmpty)
                      Text(
                        [item.variantTitle, item.storeName.toStoreDisplayName()].whereType<String>().where((s) => s.isNotEmpty).join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade600, fontFamily: AppTheme.fontFamily),
                      ),
                    SizedBox(height: 4.h),
                    Row(
                      children: [
                        if (price != null)
                          Text(
                            '${AppHelpers.currency}${price.toStringAsFixed(price.truncateToDouble() == price ? 0 : 2)}',
                            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600, fontFamily: AppTheme.fontFamily),
                          ),
                        if (item.hasDiscount) ...[
                          SizedBox(width: 6.w),
                          Text(
                            '${AppHelpers.currency}${item.price!.toStringAsFixed(item.price!.truncateToDouble() == item.price! ? 0 : 2)}',
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: Colors.grey,
                              decoration: TextDecoration.lineThrough,
                              fontFamily: AppTheme.fontFamily,
                            ),
                          ),
                        ],
                        const Spacer(),
                        if (!item.inStock)
                          Text(
                            l10n.wishlistReasonOutOfStock,
                            style: TextStyle(fontSize: 11.sp, color: Colors.red.shade700, fontFamily: AppTheme.fontFamily),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
