import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:aasyou/config/helper.dart';
import 'package:aasyou/config/theme.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/utils/widgets/custom_circular_progress_indicator.dart';
import 'package:aasyou/utils/widgets/custom_refresh_indicator.dart';
import 'package:aasyou/utils/widgets/custom_shimmer.dart';
import 'package:aasyou/utils/widgets/empty_states_page.dart';
import '../../../bloc/user_cart_bloc/user_cart_bloc.dart';
import '../../../bloc/user_cart_bloc/user_cart_event.dart';
import '../../../model/user_cart_model/cart_sync_action.dart';
import '../../../model/user_cart_model/user_cart.dart';
import '../../../utils/widgets/custom_product_card.dart';
import '../../../utils/widgets/custom_scaffold/custom_scaffold.dart';
import '../bloc/wishlist_product_bloc/wishlist_product_bloc.dart';
import '../model/wishlist_product_model.dart';
import '../repo/wishlist_repo.dart';
import '../widgets/wishlist_cart_actions.dart';

class WishlistProductListingPage extends StatefulWidget {
  final int wishlistId;
  const WishlistProductListingPage({
    super.key,
    required this.wishlistId
  });

  @override
  State<WishlistProductListingPage> createState() => _WishlistProductListingPageState();
}

class _WishlistProductListingPageState extends State<WishlistProductListingPage> {
  bool _addingAll = false;

  /// #133 "Sab cart me daalo": every addable item in one tap, through the
  /// server cart's rules; the sheet says what was skipped and why.
  Future<void> _addAllToCart() async {
    if (_addingAll) return;
    setState(() => _addingAll = true);
    await WishlistCartActions.addAll(
      context,
      () => UserWishlistRepository().addAllToCart(wishlistId: widget.wishlistId),
    );
    if (mounted) setState(() => _addingAll = false);
  }
  @override
  void initState() {
    super.initState();

    context.read<WishlistProductBloc>().add(
      FetchWishlistProductData(
        wishlistId: widget.wishlistId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      showViewCart: true,
      backgroundColor: Theme.of(context).colorScheme.secondary,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        centerTitle: false,
        title: BlocBuilder<WishlistProductBloc, WishlistProductState>(
          builder: (BuildContext context, WishlistProductState state) {

            if (state is WishlistProductLoaded) {
              return Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        state.wishlistName,
                        style: TextStyle(
                          fontSize: isTablet(context) ? 24 : 20.sp,
                          fontFamily: AppTheme.fontFamily,
                         ),
                      ),
                      Text(
                        AppLocalizations.of(context)!.wishlistItemsCount(state.totalProducts),
                        style: TextStyle(
                          fontSize: isTablet(context) ? 14 : 10.sp,
                          color: Colors.grey,
                          fontFamily: AppTheme.fontFamily,
                        ),
                      )
                    ],
                  ),
                ],
              );
            }
            return const SizedBox.shrink();
          },
        ),
        actions: [
          BlocBuilder<WishlistProductBloc, WishlistProductState>(
            builder: (context, state) {
              if (state is! WishlistProductLoaded) return const SizedBox.shrink();
              final l10n = AppLocalizations.of(context)!;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: l10n.wishlistShareList,
                    icon: const Icon(Icons.share_outlined),
                    onPressed: () => WishlistCartActions.share(
                      context,
                      wishlistId: widget.wishlistId,
                      title: state.wishlistName,
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'stop') {
                        WishlistCartActions.stopSharing(context, wishlistId: widget.wishlistId);
                      }
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(value: 'stop', child: Text(l10n.wishlistStopSharing)),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: CustomRefreshIndicator(
        onRefresh: () async {
          context.read<WishlistProductBloc>().add(
            FetchWishlistProductData(
              wishlistId: widget.wishlistId,
            ),
          );
        },
        child: BlocConsumer<WishlistProductBloc, WishlistProductState>(
          listener: (BuildContext context, WishlistProductState state) {},
          builder: (BuildContext context, WishlistProductState state) {
            if (state is WishlistProductLoaded) {
              return NotificationListener<ScrollNotification>(
                onNotification: (scrollInfo) {
                  if (scrollInfo is ScrollUpdateNotification &&
                      !state.hasReachedMax &&
                      scrollInfo.metrics.pixels >=
                          scrollInfo.metrics.maxScrollExtent - 50) {}
                  return false;
                },
                child: Container(
                  color: Theme.of(context).colorScheme.primary,
                  child: Column(
                    children: [
                      Container(
                        height: 1,
                        color: Colors.grey.shade200,
                        width: double.infinity,
                      ),
                      if (state.wishlistProductItems.isNotEmpty) _addAllButton(),
                      productList(
                        productData: state.wishlistProductItems,
                        hasReachedMax: state.hasReachedMax,
                      ),
                    ],
                  ),
                ),
              );
            }
            if (state is WishlistProductLoading) {
              return const CustomCircularProgressIndicator();
            }
            return NoProductPage(
              onRetry: (){
                context.read<WishlistProductBloc>().add(
                  FetchWishlistProductData(
                    wishlistId: widget.wishlistId,
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _addAllButton() {
    return Padding(
      padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 0),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: _addingAll ? null : _addAllToCart,
          icon: _addingAll
              ? SizedBox(
                  width: 16.w,
                  height: 16.w,
                  child: const CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.add_shopping_cart),
          label: Text(AppLocalizations.of(context)!.wishlistAddAllToCart),
        ),
      ),
    );
  }

  Widget productList({
    required List<WishlistProductItems> productData,
    required bool hasReachedMax,
  }) {
    return Expanded(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _buildContent(productData, hasReachedMax),
      ),
    );
  }

  Widget _buildContent(
      List<WishlistProductItems> productData,
      bool hasReachedMax,
      ) {

    if (productData.isEmpty) {
      return NoProductPage(
        onRetry: (){
          context.read<WishlistProductBloc>().add(
            FetchWishlistProductData(
              wishlistId: widget.wishlistId,
            ),
          );
        },
      );
    }

    return _buildProductGrid(productData, hasReachedMax);
  }

  Widget _buildProductGrid(List<WishlistProductItems> productData, bool hasReachedMax) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      child: GridView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: isTablet(context) ? 4 : 3,
          crossAxisSpacing: 14.w,
          mainAxisSpacing: 10.h,
          // +22.h to leave room for the "Recommended" chip in the card.
          mainAxisExtent: 222.h,
        ),
        itemCount: productData.length,
        itemBuilder: (context, index) => _buildGridItem(productData, index),
      ),
    );
  }

  Widget _buildGridItem(List<WishlistProductItems> productData, int index) {

    final product = productData[index];
    return CustomProductCard(
      productId: product.product!.id!,
      productImage: product.product!.image!,
      productSlug: product.product!.slug!,
      productName: product.product!.title!,
      productPrice: product.variant!.price.toString(),
      specialPrice: product.variant!.specialPrice.toString(),
      productTags: const [],
      estimatedDeliveryTime: product.product!.estimatedDeliveryTime.toString(),
      assetImage: '',
      ratings: double.parse(product.product!.ratings.toString()),
      ratingCount: product.product!.ratingCount!,
      onAddToCart: (){
        final item = UserCart(
            productId: product.id.toString(),
            variantId: product.variant!.id.toString(),
            variantName: product.product!.title.toString(),
            vendorId: product.variant!.storeId.toString(),
            name: product.product!.title.toString(),
            image: product.product!.image!,
            price: product.variant!.specialPrice!.toDouble(),
            originalPrice: product.variant!.price!.toDouble(),
            quantity: product.product!.quantityStepSize!,
            serverCartItemId: null,
            syncAction: CartSyncAction.add,
            updatedAt: DateTime.now(),
            minQty: product.product!.minimumOrderQuantity!,
            maxQty: product.product!.totalAllowedQuantity!,
            isOutOfStock: product.variant!.stock! <= 0,
            isSynced: false
        );
        context.read<CartBloc>().add(AddToCart(item: item,context:  context));
      },
      isStoreOpen: product.product!.storeStatus!.isOpen ?? true,
      isWishListed: false,
      productVariantId: product.variant!.id!,
      storeId: product.variant!.storeId!,
      totalStocks: product.variant!.stock!,
      showWishlist: false,
      wishlistItemId: 0,
      imageFit: product.product!.imageFit ?? 'contain',
      quantityStepSize: product.product!.quantityStepSize!,
      minQty: product.product!.minimumOrderQuantity!,
      totalAllowedQuantity: product.product!.totalAllowedQuantity!,
      // TODO: wire to product.product!.isRecommended once the wishlist
      // product model exposes is_recommended from the backend.
      isRecommended: false,
    );
  }

  Widget productShimmer() {
    return Column(
      children: [
        ShimmerWidget.rectangular(
          isBorder: true,
          height: 130,
          width: 130,
          borderRadius: 15,
        ),
        const SizedBox(height: 10.0),
        ShimmerWidget.rectangular(
          isBorder: true,
          height: 15,
          width: 130,
          borderRadius: 15,
        ),
      ],
    );
  }

}