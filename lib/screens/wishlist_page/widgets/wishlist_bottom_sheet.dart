import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/utils/widgets/custom_circular_progress_indicator.dart';
import '../../../config/helper.dart';
import '../../../utils/widgets/custom_toast.dart';
import '../bloc/get_user_wishlist_bloc/get_user_wishlist_bloc.dart';
import '../bloc/get_user_wishlist_bloc/get_user_wishlist_state.dart';
import '../bloc/wishlist_product_bloc/wishlist_product_bloc.dart';
import 'create_wishlist_dialog.dart';
import 'package:aasyou/l10n/app_localizations.dart';

class AddToWishlistSheetBody extends StatelessWidget {
  final int productId;
  final int productVariantId;
  final int storeId;
  final int wishlistItemId;
  const AddToWishlistSheetBody({
    super.key,
    required this.productId,
    required this.productVariantId,
    required this.storeId,
    required this.wishlistItemId
  });

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context)!;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Column(
          children: [
            // Drag handle
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: DsSpace.sm),
              decoration: BoxDecoration(
                color: ds.fieldBorder,
                borderRadius: DsRadius.pillAll,
              ),
            ),

            // Title
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: DsSpace.lg),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Semantics(
                  header: true,
                  child: Text(l10n.addTo, style: DsText.sectionTitle(ds)),
                ),
              ),
            ),
            const SizedBox(height: DsSpace.sm),

            // Create new wishlist
            InkWell(
              onTap: () async {
                _showCreateWishlistDialog(context);
              },
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: DsSize.tapTarget),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: DsSpace.lg, vertical: DsSpace.sm),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.createNewWishlistTitle,
                          style: TextStyle(
                            fontSize: 15,
                            color: ds.brandText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(color: ds.brandSoft, shape: BoxShape.circle),
                        child: Icon(Icons.add, size: 20, color: ds.onBrandSoft),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            Divider(height: 1, color: ds.divider),

            // Wishlist list from Bloc
            Flexible(
              child: BlocBuilder<UserWishlistBloc, UserWishlistState>(
                builder: (context, state) {
                  if (state is UserWishlistLoading) {
                    return const SizedBox(
                      height: 150,
                      child: CustomCircularProgressIndicator(),
                    );
                  }
                  if (state is UserWishlistFailed) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      ToastManager.show(
                          context: context,
                          message: state.message
                      );
                      Navigator.pop(context);
                    } );
                  }
                  if (state is UserWishlistLoaded) {
                    final items = state.wishlistData;
                    if (items.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.all(DsSpace.xxl),
                        child: Text(AppLocalizations.of(context)!.noWishlistsYet, style: DsText.body(ds)),
                      );
                    }
                    return NotificationListener<ScrollNotification>(
                      onNotification: (scrollInfo){
                        if (scrollInfo is ScrollUpdateNotification &&
                            !state.hasReachedMax &&
                            scrollInfo.metrics.pixels >=
                                scrollInfo.metrics.maxScrollExtent - 50) {
                          context.read<UserWishlistBloc>().add(
                            GetMoreUserWishlistRequest(),
                          );
                        }
                        return false;
                      },
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        shrinkWrap: true,
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: state.hasReachedMax ? state.wishlistData.length : state.wishlistData.length + 1,
                        separatorBuilder: (_, __) => const SizedBox(height: 4),
                        itemBuilder: (context, index) {
                          if (index >= state.wishlistData.length) {
                            return const Padding(
                              padding: EdgeInsets.all(16.0),
                              child: Center(
                                child: CustomCircularProgressIndicator(),
                              ),
                            );
                          }
                          final item = items[index];
                          // final isFav = (item.items.first.isDefault ?? false); // or your field
                          final countText = l10n.itemsCount(item.itemsCount ?? 0);

                          // Check if product is wishlisted - check items array first
                          final bloc = context.read<UserWishlistBloc>();
                          final isWishListedInItems = item.items.any((wishlistItem) => wishlistItem.product!.id == productId);

                          // Check if there's a pending add operation for THIS specific wishlist
                          final isPendingAddForThisWishlist = bloc.isAddOperationPending(
                            productId,
                            productVariantId,
                            storeId,
                            item.title ?? ''
                          );

                          final isWishListedForIcon = isWishListedInItems || isPendingAddForThisWishlist;

                          // But isWishListed check for actual data (to find item ID) only checks items array
                          final isWishListed = isWishListedInItems;

                          // Find the actual wishlist item ID for this product in this wishlist
                          int? wishlistItemIdForThisWishlist;
                          if (isWishListed) {
                            try {
                              final matchingItem = item.items.firstWhere(
                                (wishlistItem) => wishlistItem.product!.id == productId,
                              );
                              wishlistItemIdForThisWishlist = matchingItem.id;
                            } catch (e) {
                              wishlistItemIdForThisWishlist = null;
                            }
                          }
                          // If optimistically added to this wishlist, use temporary ID from cache
                          if (wishlistItemIdForThisWishlist == null && isPendingAddForThisWishlist) {
                            final cachedId = bloc.getWishlistItemId(productId, productVariantId, storeId);
                            if (cachedId != null && cachedId == -1) {
                              wishlistItemIdForThisWishlist = -1; // Temporary ID for optimistic add
                            }
                          }

                          return InkWell(
                            onTap: () {
                              if(item.title!.isNotEmpty) {
                                // Use isWishListedForIcon to determine action (includes cache check)
                                if(isWishListedForIcon && wishlistItemIdForThisWishlist != null) {
                                  context.read<UserWishlistBloc>().add(
                                      RemoveItemFromWishlist(
                                          itemId: wishlistItemIdForThisWishlist
                                      )
                                  );
                                  context.read<WishlistProductBloc>().add(RemoveProductLocally(itemId: wishlistItemIdForThisWishlist));
                                  Navigator.of(context).pop();
                                }
                                else {
                                  // Add product to wishlist
                                  context.read<UserWishlistBloc>().add(
                                    AddItemInWishlist(
                                      wishlistTitle: item.title ?? '',
                                      productId: productId,
                                      productVariantId: productVariantId,
                                      storeId: storeId,
                                    ),
                                  );

                                  // Close the bottom sheet immediately after adding
                                  Navigator.of(context).pop();
                                }
                              } else {
                                Navigator.pop(context);
                                ToastManager.show(
                                    context: context,
                                    message: AppLocalizations.of(context)!.somethingWentWrong
                                );
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: DsSpace.lg, vertical: DsSpace.sm),
                              child: Row(
                                children: [
                                  item.items.isNotEmpty
                                      ? DsNetImage(
                                          path: item.items.first.product?.image ?? '',
                                          fallbackText: item.title ?? '',
                                          width: 48,
                                          height: 48,
                                          padding: const EdgeInsets.all(DsSpace.xs),
                                          memCacheWidth: 150,
                                        )
                                      : Container(
                                          width: 48,
                                          height: 48,
                                          decoration: BoxDecoration(color: ds.brandSoft, borderRadius: DsRadius.tileAll),
                                          child: Icon(AppHelpers.wishListedIcon, color: ds.onBrandSoft),
                                        ),
                                  const SizedBox(width: DsSpace.md),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(item.title ?? '-', style: DsText.cardTitle(ds)),
                                        const SizedBox(height: 2),
                                        Text(countText, style: DsText.subtitle(ds)),
                                      ],
                                    ),
                                  ),
                                  BlocBuilder<UserWishlistBloc, UserWishlistState>(
                                    builder: (context, blocState) {
                                      final bloc = context.read<UserWishlistBloc>();
                                      final isAdding = bloc.isAddOperationPending(
                                        productId,
                                        productVariantId,
                                        storeId,
                                        item.title ?? ''
                                      );
                                      final isRemoving = wishlistItemIdForThisWishlist != null
                                          ? bloc.isRemoveOperationPending(wishlistItemIdForThisWishlist)
                                          : false;
                                      final isLoading = isAdding || isRemoving;

                                      return IconButton(
                                        // customer-app-07: name the add/remove toggle.
                                        tooltip: isWishListedForIcon
                                            ? AppLocalizations.of(context)!
                                                .a11yRemoveFromWishlist(item.title ?? '')
                                            : AppLocalizations.of(context)!
                                                .a11yAddToWishlist(item.title ?? ''),
                                        onPressed: isLoading ? null : () {
                                          if(item.title!.isNotEmpty) {
                                            // Use isWishListedForIcon to determine action (includes cache check)
                                            if(isWishListedForIcon && wishlistItemIdForThisWishlist != null) {
                                              context.read<UserWishlistBloc>().add(
                                                  RemoveItemFromWishlist(
                                                    itemId: wishlistItemIdForThisWishlist
                                                  )
                                              );
                                              Navigator.of(context).pop();
                                            }
                                            else {
                                              // Add product to wishlist
                                              context.read<UserWishlistBloc>().add(
                                                AddItemInWishlist(
                                                  wishlistTitle: item.title ?? '',
                                                  productId: productId,
                                                  productVariantId: productVariantId,
                                                  storeId: storeId,
                                                ),
                                              );
                                              // Close the bottom sheet immediately after adding
                                              Navigator.of(context).pop();
                                            }
                                          } else {
                                            Navigator.pop(context);
                                            ToastManager.show(
                                              context: context,
                                              message: AppLocalizations.of(context)!.somethingWentWrong
                                            );
                                          }
                                        },
                                        icon: isLoading
                                          ? const SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CustomCircularProgressIndicator(),
                                            )
                                          : Icon(
                                              isWishListedForIcon ? AppHelpers.wishListedIcon : AppHelpers.notWishListedIcon,
                                              color: isWishListedForIcon ? ds.brandText : ds.textMuted,
                                            ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
            SizedBox(height: MediaQuery.of(context).padding.bottom),
          ],
        ),
      ),
    );
  }

  void _showCreateWishlistDialog(BuildContext context) async {
    final result = await CreateWishlistDialog.show(context);

    if (result != null && result.isNotEmpty) {
      if (context.mounted) {
        context.read<UserWishlistBloc>().add(CreateNewWishlist(title: result));
      }
    }
  }

}
