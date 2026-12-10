import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:aasyou/config/theme.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/utils/widgets/custom_circular_progress_indicator.dart';
import 'package:aasyou/utils/widgets/custom_refresh_indicator.dart';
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
import '../../home_page/widgets/tablet_rows.dart';

class WishlistProductListingPage extends StatefulWidget {
  final int wishlistId;

  /// Shown in the right pane of the wishlist page (landscape tablet): no back arrow (the page itself is
  /// the left pane's), no cart bar of its own.
  final bool embedded;

  const WishlistProductListingPage({
    super.key,
    required this.wishlistId,
    this.embedded = false,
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
    final ds = context.ds;
    return CustomScaffold(
      showViewCart: !widget.embedded,
      backgroundColor: ds.bg,
      appBar: AppBar(
        backgroundColor: ds.surface,
        automaticallyImplyLeading: !widget.embedded,
        centerTitle: false,
        title: BlocBuilder<WishlistProductBloc, WishlistProductState>(
          builder: (BuildContext context, WishlistProductState state) {
            if (state is WishlistProductLoaded) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    state.wishlistName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: ds.textStrong,
                      fontFamily: AppTheme.fontFamily,
                    ),
                  ),
                  Text(
                    AppLocalizations.of(context)!.wishlistItemsCount(state.totalProducts),
                    style: TextStyle(
                      fontSize: 12,
                      color: ds.textMuted,
                      fontFamily: AppTheme.fontFamily,
                    ),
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
                    tooltip: MaterialLocalizations.of(context).showMenuTooltip,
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
                      scrollInfo.metrics.pixels >= scrollInfo.metrics.maxScrollExtent - 50) {}
                  return false;
                },
                // Tablets: a centred column of at most DsSize.maxPageWidth.
                child: DsContent(
                  maxWidth: DsLayout.capFor(context, tablet: DsSize.maxPageWidth),
                  child: Column(
                    children: [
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
              onRetry: () {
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

  /// "Add all to cart": one full-width brand pill above the list.
  Widget _addAllButton() {
    return Container(
      color: context.ds.surface,
      padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.sm, DsSpace.lg, DsSpace.md),
      // Tablets: a phone-wide pill at the start, not one across the page.
      alignment: context.isTablet ? AlignmentDirectional.centerStart : null,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: context.isTablet ? _tabletButtonWidth : double.infinity),
        child: DsButton(
          label: AppLocalizations.of(context)!.wishlistAddAllToCart,
          icon: Icons.add_shopping_cart_rounded,
          loading: _addingAll,
          onPressed: _addingAll ? null : _addAllToCart,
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
        onRetry: () {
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

  static const double _tabletButtonWidth = 420;

  Widget _buildProductGrid(List<WishlistProductItems> productData, bool hasReachedMax) {
    // Tablets: the list tiles in rows of as many ~340dp tiles as fit (2 or 3), equally tall per row.
    if (context.isTablet) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final columns = DsLayout.gridColumnsFor(constraints.maxWidth - 2 * DsSpace.lg, 340, min: 1, max: 3);
          final rows = TabletRows.rowCount(productData.length, columns);
          return ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
                DsSpace.lg, DsSpace.md, DsSpace.lg, widget.embedded ? DsSpace.xxl : DsCartBar.reservedHeight),
            itemCount: rows,
            separatorBuilder: (_, __) => const SizedBox(height: DsSpace.md),
            itemBuilder: (context, row) {
              final start = row * columns;
              return TabletRow(
                columns: columns,
                equalHeight: false,
                children: [
                  for (var i = start; i < start + columns && i < productData.length; i++)
                    _buildGridItem(productData, i),
                ],
              );
            },
          );
        },
      );
    }
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.md, DsSpace.lg, DsCartBar.reservedHeight),
      itemCount: productData.length,
      separatorBuilder: (_, __) => const SizedBox(height: DsSpace.md),
      itemBuilder: (context, index) => _buildGridItem(productData, index),
    );
  }

  Widget _buildGridItem(List<WishlistProductItems> productData, int index) {
    final product = productData[index];
    return CustomProductCard(
      variant: ProductCardVariant.horizontal,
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
      onAddToCart: () {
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
            isSynced: false);
        context.read<CartBloc>().add(AddToCart(item: item, context: context));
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
}
