import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/widgets/ds/ds.dart';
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

    Widget sheet(BuildContext sheetContext) {
        final ds = sheetContext.ds;
        final added = result.added > 0;
        return DsSheet(
          title: added ? l10n.wishlistAddedCount(result.added) : l10n.wishlistNothingAdded,
          showClose: true,
          footer: canGoToCart
              ? DsButton(
                  label: l10n.wishlistGoToCart,
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    GoRouter.of(context).push(AppRoutes.cart);
                  },
                )
              : null,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(sheetContext).size.height * 0.55),
            child: ListView(
              shrinkWrap: true,
              children: [
                if (result.alreadyInCart > 0)
                  Row(
                    children: [
                      Icon(
                        added ? Icons.check_circle_rounded : Icons.info_outline_rounded,
                        color: added ? ds.success : ds.warning,
                      ),
                      const SizedBox(width: DsSpace.sm),
                      Expanded(
                        child: Text(
                          l10n.wishlistAlreadyInCartCount(result.alreadyInCart),
                          style: DsText.subtitle(ds),
                        ),
                      ),
                    ],
                  ),
                if (skipped.isNotEmpty) ...[
                  const SizedBox(height: DsSpace.lg),
                  Text(l10n.wishlistCouldNotAdd, style: DsText.cardTitle(ds)),
                  const SizedBox(height: DsSpace.xs),
                  for (final item in skipped) ...[
                    Divider(height: DsSpace.lg, color: ds.divider),
                    Text(item.title, style: DsText.body(ds).copyWith(fontWeight: FontWeight.w500, color: ds.textStrong)),
                    Text(item.reasonText(l10n), style: DsText.caption(ds).copyWith(color: ds.error)),
                  ],
                ],
              ],
            ),
          ),
        );
    }

    // Tablets: a centred dialog (DsSheet drops its handle there).
    if (dsSheetAsDialog(context)) {
      return showDsDialogSheet<void>(context, builder: sheet);
    }
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: sheet,
    );
  }

  static String _errorText(Object e, AppLocalizations l10n) {
    final text = e.toString().replaceFirst('Exception: ', '').trim();
    return (text.isEmpty || text == 'null' || text == 'no link') ? l10n.wishlistReasonUnavailable : text;
  }
}
