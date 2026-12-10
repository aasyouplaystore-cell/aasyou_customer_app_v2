import 'package:flutter/material.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/home_page/widgets/sections/home_top_address_section.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/bloc/user_cart_bloc/user_cart_bloc.dart';
import 'package:aasyou/bloc/user_cart_bloc/user_cart_state.dart';
import 'package:aasyou/config/helper.dart';
import 'package:aasyou/model/recent_product_model/recent_product_model.dart';
import 'package:aasyou/screens/cart_page/bloc/add_to_cart/add_to_cart_bloc.dart';
import 'package:aasyou/screens/cart_page/bloc/add_to_cart/add_to_cart_state.dart';
import 'package:aasyou/utils/widgets/custom_toast.dart';
import 'package:aasyou/screens/product_detail_page/bloc/product_detail_bloc/product_detail_bloc.dart';
import 'package:aasyou/screens/product_detail_page/bloc/product_detail_bloc/product_detail_event.dart';
import 'package:aasyou/screens/product_detail_page/bloc/product_detail_bloc/product_detail_state.dart';
import 'package:aasyou/screens/product_detail_page/bloc/product_faq_bloc/product_faq_bloc.dart';
import 'package:aasyou/screens/product_detail_page/bloc/product_review_bloc/product_review_bloc.dart';
import 'package:aasyou/screens/product_detail_page/bloc/similar_product_bloc/similar_product_bloc.dart';
import 'package:aasyou/screens/product_detail_page/model/product_detail_model.dart';
import 'package:aasyou/screens/product_detail_page/widgets/app_bar_widget.dart';
import 'package:aasyou/screens/product_detail_page/widgets/custom_product_feature_section_widget.dart';
import 'package:aasyou/screens/product_detail_page/widgets/product_bottom_cart_bar.dart';
import 'package:aasyou/screens/product_detail_page/widgets/product_description_section.dart';
import 'package:aasyou/screens/product_detail_page/widgets/product_detail_shimmer.dart';
import 'package:aasyou/screens/product_detail_page/widgets/product_faq_section.dart';
import 'package:aasyou/screens/product_detail_page/widgets/product_reviews_section.dart';
import 'package:aasyou/screens/product_detail_page/widgets/product_title_header.dart';
import 'package:aasyou/screens/product_detail_page/widgets/product_variant_selector.dart';
import 'package:aasyou/screens/product_detail_page/widgets/seller_store_name_card.dart';
import 'package:aasyou/screens/product_detail_page/widgets/similar_product_widget.dart';
import 'package:aasyou/services/recent_product/recent_product_service.dart';
import 'package:aasyou/utils/widgets/custom_circular_progress_indicator.dart';
import 'package:aasyou/utils/widgets/custom_scaffold/custom_scaffold.dart';
import 'package:aasyou/utils/widgets/empty_states_page.dart';
import '../model/product_initial_data.dart';
export 'package:aasyou/screens/product_detail_page/model/product_initial_data.dart';
export 'package:aasyou/screens/product_detail_page/widgets/rating_bar_widget.dart';

class ProductDetailPage extends StatefulWidget {
  final String productSlug;
  final ProductInitialData? initialData;
  final VoidCallback? closeContainer;

  const ProductDetailPage({
    super.key,
    required this.productSlug,
    this.initialData,
    this.closeContainer,
  });

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  Map<String, SwatchValues> selectedVariants = {};
  bool _showTitle = false;
  bool _hasLoggedView = false;

  ProductVariants? _currentVariant;


  ProductVariants _getActiveVariant(ProductData product) {
    if (selectedVariants.isEmpty) {
      return product.variants.firstWhere(
        (v) => v.isDefault,
        orElse: () => product.variants.first,
      );
    }

    return product.variants.firstWhere(
      (v) {
        // Match ALL selected attributes using their slugs
        for (var attr in product.attributes) {
          final selected = selectedVariants[attr.name];
          if (selected != null) {
            final variantValue = v.attributes[attr.slug];
            if (variantValue?.toString().toLowerCase().trim() !=
                selected.value.toString().toLowerCase().trim()) {
              return false;
            }
          }
        }
        return true;
      },
      orElse: () => product.variants.firstWhere(
        (v) => v.isDefault,
        orElse: () => product.variants.first,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Attach once when the tree is built
    PrimaryScrollController.of(context).addListener(_onScroll);
  }

  void _onScroll() {
    final offset = PrimaryScrollController.of(context).offset;
    final show = offset > 200;
    if (_showTitle != show) {
      setState(() => _showTitle = show);
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _onProductViewed(
    String id,
    String name,
    String imageUrl,
    String slug,
  ) async {
    final product = RecentProduct(
      id: id,
      name: name,
      imageUrl: imageUrl,
      productSlug: slug,
    );
    await RecentlyViewedService.addProduct(product);
  }

  Widget _variantSelector(ProductData product, ProductAttributes attribute) {
    return ProductVariantSelector(
      label: attribute.name,
      attributeSlug: attribute.slug,
      variantType: attribute.swatcheType,
      selectedValue: selectedVariants[attribute.name],
      onSelected: (SwatchValues value) {
        setState(() {
          selectedVariants[attribute.name] = value;
        });
      },
      productAttributes: attribute.swatchValues,
      variants: product.variants,
      // Every axis' current pick, so each
      // option prices the real combination
      // instead of the first colour's row.
      selectedBySlug: {
        for (final a in product.attributes)
          if (selectedVariants[a.name] != null)
            a.slug: selectedVariants[a.name]!.value.toString(),
      },
    );
  }

  void _hydrateSelectedVariantsIfEmpty(ProductData product) {
    if (selectedVariants.isNotEmpty || _currentVariant == null) return;
    for (var attr in product.attributes) {
      final variantAttrValue = _currentVariant!.attributes[attr.slug];
      if (variantAttrValue == null) continue;
      try {
        final sw = attr.swatchValues.firstWhere(
          (s) =>
              s.value.toString().toLowerCase().trim() ==
              variantAttrValue.toString().toLowerCase().trim(),
        );
        selectedVariants[attr.name] = sw;
      } catch (_) {
        selectedVariants[attr.name] =
            SwatchValues(value: variantAttrValue.toString(), swatch: '');
      }
    }
  }

  /// Title, price, variants, description, store, sections, reviews, FAQ and similar products. On a
  /// landscape tablet ([panel]) it is the right column beside the gallery: the title card gets all
  /// four corners rounded instead of flowing out of the photo above it.
  Widget _info(BuildContext context, ProductData product, ProductVariants activeVariant, {bool? panel}) {
    final ds = context.ds;
    final isPanel = panel ?? context.isExpanded;
    return Column(
      children: [
        // Browse-only banner: shared link opened outside
        // the product's delivery zones — page stays fully
        // viewable, ordering is disabled below.
        if (!product.isDeliverable)
          _DeliveryUnavailableBanner(),

        // Title + rating + pricing: white, flowing out of the photo.
        Container(
          width: double.infinity,
          margin: isPanel ? const EdgeInsets.symmetric(horizontal: DsSpace.md) : null,
          decoration: BoxDecoration(
            color: ds.surface,
            borderRadius: isPanel
                ? DsRadius.cardAll
                : const BorderRadius.vertical(
                    bottom: Radius.circular(DsRadius.sheet),
                  ),
          ),
          padding: EdgeInsets.fromLTRB(
            DsSpace.lg,
            isPanel ? DsSpace.lg : DsSpace.sm,
            DsSpace.lg,
            DsSpace.lg,
          ),
          child: ProductTitleHeader(
            product: product,
            activeVariant: activeVariant,
            currentVariant: _currentVariant!,
          ),
        ),

        Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: DsSpace.md),
          child: Column(
            children: [
              // Variant selector
              if (product.attributes.isNotEmpty) ...[
                const SizedBox(height: DsSpace.sm),
                DsCard(
                  child: SizedBox(
                    width: double.infinity,
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        for (var index = 0;
                            index <
                                product.attributes.length;
                            index++) ...[
                          if (index > 0)
                            const SizedBox(
                                height: DsSpace.lg),
                          _variantSelector(product,
                              product.attributes[index]),
                        ],
                      ],
                    ),
                  ),
                ),
              ],

              // Product description / details
              const SizedBox(height: DsSpace.sm),
              DsCard(
                padding: const EdgeInsets.symmetric(
                    horizontal: DsSpace.lg),
                child: SizedBox(
                  width: double.infinity,
                  child: ProductDescriptionSection(
                      product: product, variant: _currentVariant),
                ),
              ),

              // Store Name
              if (!AppHelpers.systemVendorTypeIsSingle) ...[
                const SizedBox(height: DsSpace.sm),
                DsCard(
                  padding: EdgeInsets.zero,
                  child: SizedBox(
                    width: double.infinity,
                    child: SellerStoreNameCard(
                      storeName:
                          product.variants.first.storeName,
                      storeSlug:
                          product.variants.first.storeSlug,
                      sellerName: product.seller,
                    ),
                  ),
                ),
              ],
              if (product.customProductFeaturedSections
                  .isNotEmpty) ...[
                CustomProductFeatureSectionWidget(
                  sections:
                      product.customProductFeaturedSections,
                ),
              ],
              ProductReviewsSection(product: product),
              ProductFaqSection(product: product),
              BlocBuilder<SimilarProductBloc,
                  SimilarProductState>(
                builder: (context, state) {
                  if (state is SimilarProductLoaded) {
                    return SimilarProductWidget(
                      product: state.similarProduct,
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
              // The sticky "View cart" bar floats over the bottom of the page: leave room
              // for it so the last section is never hidden under it.
              BlocBuilder<CartBloc, CartState>(
                builder: (context, cartState) {
                  final hasCart = cartState is CartLoaded &&
                      cartState.items.isNotEmpty;
                  return SizedBox(
                    height: hasCart
                        ? DsCartBar.reservedHeight
                        : DsSpace.lg,
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Portrait tablet: the single-column page capped at [DsSize.maxFormWidth] and centred (landscape:
  /// [DsSize.maxPageWidth]); phones: unchanged (no cap).
  Widget _capped(BuildContext context, Widget child) {
    if (!context.isTablet) return child;
    return DsContent(
      maxWidth: context.isExpanded ? DsSize.maxPageWidth : DsSize.maxFormWidth,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AddToCartBloc()),
        BlocProvider(
          create: (_) => ProductDetailBloc()
            ..add(FetchProductDetail(productSlug: widget.productSlug)),
        ),
        BlocProvider(
          create: (_) => ProductReviewBloc()
            ..add(FetchProductReview(productSlug: widget.productSlug)),
        ),
        BlocProvider(
          create: (_) => ProductFAQBloc()
            ..add(FetchProductFAQ(productSlug: widget.productSlug)),
        ),
        BlocProvider(
          create: (_) => SimilarProductBloc()
            ..add(FetchSimilarProduct(
              excludeProductSlug: [widget.productSlug],
            )),
        ),
      ],
      child: CustomScaffold(
        showViewCart: true,
        backgroundColor: context.ds.bg,
        body: MultiBlocListener(
          listeners: [
            // Pre-existing (kept as a no-op slot — some downstream code
            BlocListener<AddToCartBloc, AddToCartState>(
              listener: (_, __) {},
            ),
            // Catches server-side cart errors (e.g.
            BlocListener<CartBloc, CartState>(
              listenWhen: (prev, next) =>
                  next is CartLoaded && next.errorMessage != null,
              listener: (context, state) {
                if (state is CartLoaded && state.errorMessage != null) {
                  ToastManager.show(
                    context: context,
                    message: state.errorMessage!,
                    type: ToastType.error,
                  );
                }
              },
            ),
          ],
          child: BlocBuilder<ProductDetailBloc, ProductDetailState>(
            builder: (BuildContext context, ProductDetailState state) {
              if (state is ProductDetailLoading) {
                return _capped(context, NestedScrollView(
                  headerSliverBuilder:
                      (BuildContext context, bool innerBoxIsScrolled) {
                    return [
                      AppBarWidget(
                        showTitle: false,
                        productSlug: widget.productSlug,
                        initialData: widget.initialData,
                        loadedProduct: null,
                      ),
                    ];
                  },
                  body: const ProductDetailShimmer(),
                ));
              } else if (state is ProductDetailLoaded) {
                final product = state.productData[0];

                _currentVariant ??= product.variants.firstWhere(
                  (v) => v.isDefault,
                  orElse: () => product.variants.first,
                );

                _hydrateSelectedVariantsIfEmpty(product);

                final activeVariant = _getActiveVariant(product);

                if (!_hasLoggedView) {
                  _hasLoggedView = true;
                  _onProductViewed(
                    product.id.toString(),
                    product.title,
                    product.mainImage,
                    product.slug,
                  );
                }

                final info = _info(context, product, activeVariant);
                if (context.isExpanded) {
                  return _ExpandedProductLayout(
                    gallery: AppBarWidget.panel(
                      productSlug: widget.productSlug,
                      initialData: widget.initialData,
                      loadedProduct: product,
                      selectedVariant: activeVariant,
                    ),
                    info: info,
                  );
                }

                return _capped(
                  context,
                  NestedScrollView(
                  headerSliverBuilder:
                      (BuildContext context, bool innerBoxIsScrolled) {
                    return [
                      AppBarWidget(
                        showTitle: _showTitle,
                        productSlug: widget.productSlug,
                        initialData: widget.initialData,
                        loadedProduct: product,
                        selectedVariant: activeVariant,
                      ),
                    ];
                  },
                  body: CustomScrollView(
                    clipBehavior: Clip.antiAlias,
                    physics: const ClampingScrollPhysics(),
                    slivers: [
                      SliverToBoxAdapter(child: info),
                    ],
                  ),
                ),
                );
              }
              if (state is ProductDetailFailed) {
                return const NoProductPage();
              }
              return const CustomCircularProgressIndicator();
            },
          ),
        ),
        bottomNavigationBar: ProductBottomCartBar(
          selectedVariants: selectedVariants,
        ),
      ),
    );
  }
}

/// Landscape tablet product page: the gallery stays put on the left (45% of the capped width, about
/// square) while title, price, variants and the rest scroll on the right; the whole page is capped at
/// [DsSize.maxPageWidth] and centred.
class _ExpandedProductLayout extends StatelessWidget {
  const _ExpandedProductLayout({required this.gallery, required this.info});

  final Widget gallery;
  final Widget info;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: DsContent(
        maxWidth: DsSize.maxPageWidth,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final galleryWidth = (constraints.maxWidth - DsSpace.lg) * 0.45;
            final galleryHeight = constraints.maxHeight.isFinite
                ? (constraints.maxHeight - 2 * DsSpace.md).clamp(240.0, galleryWidth * 1.1)
                : galleryWidth;
            return Row(
              key: const Key('product-two-column'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(DsSpace.lg, DsSpace.md, 0, DsSpace.md),
                  child: SizedBox(width: galleryWidth, height: galleryHeight, child: gallery),
                ),
                Expanded(
                  child: CustomScrollView(
                    clipBehavior: Clip.antiAlias,
                    physics: const ClampingScrollPhysics(),
                    slivers: [
                      const SliverToBoxAdapter(child: SizedBox(height: DsSpace.md)),
                      SliverToBoxAdapter(child: info),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Non-blocking notice for browse-only shared links: the viewer's location is
/// outside this product's delivery zones. The page stays fully viewable;
/// ordering is disabled and the CTA opens the location picker.
class _DeliveryUnavailableBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ds = context.ds;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(DsSpace.md, DsSpace.sm, DsSpace.md, DsSpace.sm),
      padding: const EdgeInsetsDirectional.fromSTEB(DsSpace.md, DsSpace.xs, DsSpace.xs, DsSpace.xs),
      decoration: BoxDecoration(
        color: ds.errorSoft,
        borderRadius: DsRadius.cardAll,
      ),
      child: Row(
        children: [
          Icon(Icons.location_off_outlined, color: ds.error, size: 20),
          const SizedBox(width: DsSpace.sm),
          Expanded(
            child: Text(
              l10n.deliveryNotAvailableAtThisLocation,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: ds.error,
              ),
            ),
          ),
          TextButton(
            onPressed: () => showHomeLocationBottomSheet(context),
            child: Text(
              l10n.changeLocation,
              style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w700, color: ds.brandText),
            ),
          ),
        ],
      ),
    );
  }
}
