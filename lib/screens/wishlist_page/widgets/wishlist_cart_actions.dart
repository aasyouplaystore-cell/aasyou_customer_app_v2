import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import 'package:aasyou/config/theme.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/screens/cart_page/bloc/get_user_cart/get_user_cart_bloc.dart';
import 'package:aasyou/utils/widgets/custom_toast.dart';

import '../model/wishlist_share_model.dart';
import '../repo/wishlist_repo.dart';

/// #133: the "Share" and "Add all to cart" actions of a wishlist, shared by
/// the user's own list page and the shared (read-only) list page.
class WishlistCartActions {
  WishlistCartActions._();

  /// Creates (or reuses) the list's link and opens the OS share sheet.
  static Future<void> share(BuildContext context, {required int wishlistId, required String title}) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final url = await UserWishlistRepository().shareWishlist(wishlistId: wishlistId);
      if (url == null) throw Exception('no link');
      await SharePlus.instance.share(
        ShareParams(text: '${l10n.wishlistShareText(title)}\n$url', title: title),
      );
    } catch (e) {
      if (context.mounted) {
        ToastManager.show(context: context, message: _errorText(e, l10n), type: ToastType.error);
      }
    }
  }

  static Future<void> stopSharing(BuildContext context, {required int wishlistId}) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      await UserWishlistRepository().stopSharingWishlist(wishlistId: wishlistId);
      if (context.mounted) {
        ToastManager.show(context: context, message: l10n.wishlistSharingStopped, type: ToastType.success);
      }
    } catch (e) {
      if (context.mounted) {
        ToastManager.show(context: context, message: _errorText(e, l10n), type: ToastType.error);
      }
    }
  }

  /// Runs [request] (own list or shared list), refreshes the cart when
  /// something was added, and shows what was added / skipped.
  static Future<void> addAll(BuildContext context, Future<WishlistCartResult> Function() request) async {
    final l10n = AppLocalizations.of(context)!;
    WishlistCartResult result;
    try {
      result = await request();
    } catch (e) {
      if (context.mounted) {
        ToastManager.show(context: context, message: _errorText(e, l10n), type: ToastType.error);
      }
      return;
    }
    if (!context.mounted) return;
    if (result.cartChanged) {
      // The server cart changed behind the local (Hive) cart: pull it down.
      context.read<GetUserCartBloc>().add(FetchUserCart(silent: true));
    }
    await showResult(context, result);
  }

  static Future<void> showResult(BuildContext context, WishlistCartResult result) {
    final l10n = AppLocalizations.of(context)!;
    final skipped = result.skippedItems;
    final canGoToCart = result.added > 0 || result.alreadyInCart > 0;

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(sheetContext).size.height * 0.7),
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 12.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      result.added > 0 ? Icons.check_circle : Icons.info_outline,
                      color: result.added > 0 ? Colors.green : Colors.orange,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        result.added > 0 ? l10n.wishlistAddedCount(result.added) : l10n.wishlistNothingAdded,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          fontFamily: AppTheme.fontFamily,
                        ),
                      ),
                    ),
                  ],
                ),
                if (result.alreadyInCart > 0) ...[
                  SizedBox(height: 6.h),
                  Text(
                    l10n.wishlistAlreadyInCartCount(result.alreadyInCart),
                    style: TextStyle(fontSize: 13.sp, color: Colors.grey.shade700, fontFamily: AppTheme.fontFamily),
                  ),
                ],
                if (skipped.isNotEmpty) ...[
                  SizedBox(height: 12.h),
                  Text(
                    l10n.wishlistCouldNotAdd,
                    style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600, fontFamily: AppTheme.fontFamily),
                  ),
                  SizedBox(height: 4.h),
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: skipped.length,
                      separatorBuilder: (_, __) => Divider(height: 12.h),
                      itemBuilder: (_, i) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            skipped[i].title,
                            style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w500, fontFamily: AppTheme.fontFamily),
                          ),
                          Text(
                            skipped[i].reasonText(l10n),
                            style: TextStyle(fontSize: 12.sp, color: Colors.red.shade700, fontFamily: AppTheme.fontFamily),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                if (canGoToCart) ...[
                  SizedBox(height: 12.h),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        GoRouter.of(context).push(AppRoutes.cart);
                      },
                      child: Text(l10n.wishlistGoToCart),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _errorText(Object e, AppLocalizations l10n) {
    final text = e.toString().replaceFirst('Exception: ', '').trim();
    return (text.isEmpty || text == 'null' || text == 'no link') ? l10n.wishlistReasonUnavailable : text;
  }
}
