import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart' hide Badge;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/config/settings_data_instance.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/screens/product_detail_page/widgets/gallery_images.dart';
import 'package:aasyou/screens/product_detail_page/widgets/image_slider_page.dart';
import 'package:aasyou/screens/product_detail_page/widgets/product_video_player.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/services/location/location_service.dart';
import 'package:aasyou/utils/widgets/animated_button.dart';
import 'package:aasyou/utils/widgets/hero_tags.dart';
import 'package:aasyou/utils/widgets/product_indicator.dart';
import 'package:share_plus/share_plus.dart';
import '../../../config/global.dart';
import '../../../config/helper.dart';
import '../../../services/auth_guard.dart';
import '../../wishlist_page/bloc/get_user_wishlist_bloc/get_user_wishlist_bloc.dart';
import '../../wishlist_page/bloc/get_user_wishlist_bloc/get_user_wishlist_state.dart';
import '../../wishlist_page/widgets/wishlist_bottom_sheet.dart';
import '../bloc/product_detail_bloc/product_detail_bloc.dart';
import '../bloc/product_detail_bloc/product_detail_state.dart';
import '../model/product_detail_model.dart';
import '../view/product_detail_page.dart';

class AppBarWidget extends StatefulWidget {
  final bool showTitle;
  final String productSlug;
  final ProductInitialData? initialData;
  final ProductData? loadedProduct;
  final ProductVariants? selectedVariant;

  /// Landscape tablet: a plain box (not a sliver) holding the photo gallery with the back and search
  /// buttons over it, for the sticky left column of the two-column product page.
  final bool panel;

  const AppBarWidget({
    super.key,
    required this.showTitle,
    required this.productSlug,
    this.initialData,
    this.loadedProduct,
    this.selectedVariant,
  }) : panel = false;

  /// The gallery as a sticky panel (landscape tablet); see [panel].
  const AppBarWidget.panel({
    super.key,
    required this.productSlug,
    this.initialData,
    this.loadedProduct,
    this.selectedVariant,
  })  : showTitle = false,
        panel = true;

  @override
  State<AppBarWidget> createState() => _AppBarWidgetState();
}

class _AppBarWidgetState extends State<AppBarWidget> {
  int _currentPage = 0;
  final CarouselSliderController _controller = CarouselSliderController();
  final GlobalKey<_DrawerOverlayState> _drawerKey =
      GlobalKey<_DrawerOverlayState>();

  @override
  void didUpdateWidget(AppBarWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedVariant != oldWidget.selectedVariant &&
        widget.selectedVariant != null) {
      // Selecting a variant REBUILDS the gallery (its image leads it; other
      // variants' images are not in it at all), so the right move is simply
      // "go to the front". That also covers a variant with no image of its
      // own: the front is then the product's main image, instead of the old
      // behaviour of silently staying on whichever sibling's photo the
      // carousel happened to be showing.
      final images = getDisplayedImages();
      final videoUrl = widget.loadedProduct?.videoLink ??
          widget.initialData?.videoUrl ??
          '';
      // Photos lead the gallery (the video is the last slide), so the front
      // is always page 0.
      const int firstImagePage = 0;
      final int total = images.length + (videoUrl.isNotEmpty ? 1 : 0);

      // The new list can be shorter than where the user had scrolled to;
      // an out-of-range page index would throw once the carousel rebuilds.
      if (_currentPage >= total) {
        setState(() => _currentPage = total > 0 ? total - 1 : 0);
      }
      if (images.isNotEmpty) {
        _controller.animateToPage(firstImagePage,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut);
      }
    }
  }

  void _toggleDrawer() {
    _drawerKey.currentState?.toggleDrawer();
  }

  /// Wishlist toggle, shown under the photo (moved from the app bar, #57).
  Widget _wishlistButton(BuildContext context) {
    return BlocBuilder<ProductDetailBloc, ProductDetailState>(
      builder: (context, state) {
        if (state is! ProductDetailLoaded) {
          return AnimatedButton(
            onTap: () {},
            child: _circle(
              context,
              Icon(AppHelpers.notWishListedIcon, color: context.ds.textStrong),
              AppLocalizations.of(context)!.wishlist,
            ),
          );
        }

        final product = state.productData[0];
        final bool isWishlisted =
            product.favorite.isNotEmpty;
        final wishlistItemId =
            isWishlisted ? product.favorite.first.id : 0;

        return BlocBuilder<UserWishlistBloc, UserWishlistState>(
          builder: (context, wishlistState) {
            final bloc = context.read<UserWishlistBloc>();
            final productId = product.id;
            final productVariantId = product.variants
                .firstWhere((variant) => variant.isDefault)
                .id;
            final storeId = product.variants
                .firstWhere((variant) => variant.isDefault)
                .storeId;

            final isWishListedFromBloc = bloc.isProductWishlisted(
                product.id,
                product.variants
                    .firstWhere((variant) => variant.isDefault)
                    .id,
                product.variants
                    .firstWhere((variant) => variant.isDefault)
                    .storeId);
            final currentWishlistItemId = bloc.getWishlistItemId(
                productId, productVariantId, storeId);

            final hasBlocData =
                bloc.hasProductData(productId, productVariantId, storeId);
            final finalIsWishListed =
                hasBlocData ? isWishListedFromBloc : isWishlisted;
            final finalWishlistItemId =
                currentWishlistItemId ?? wishlistItemId;

            return AnimatedButton(
              onTap: () async {
                if (Global.userData != null) {
                  context
                      .read<UserWishlistBloc>()
                      .add(GetUserWishlistRequest());
                  await (dsSheetAsDialog(context)
                      ? showDsDialogSheet<String>(
                    context,
                    builder: (_) => AddToWishlistSheetBody(
                        productId: productId,
                        productVariantId: productVariantId,
                        storeId: storeId,
                        wishlistItemId: finalWishlistItemId!),
                    useRootNavigator: true,
                  )
                      : showModalBottomSheet<String>(
                    context: context,
                    useSafeArea: true,
                    isScrollControlled: true,
                    useRootNavigator: true,
                    backgroundColor: Theme.of(context).colorScheme.surface,
                    constraints: BoxConstraints(maxHeight: 500.h),
                    shape: const RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(16)),
                    ),
                    builder: (_) => AddToWishlistSheetBody(
                        productId: productId,
                        productVariantId: productVariantId,
                        storeId: storeId,
                        wishlistItemId: finalWishlistItemId!),
                  ));
                } else {
                  await AuthGuard.ensureLoggedIn(context);
                }
              },
              child: _circle(
                context,
                Icon(
                  finalIsWishListed
                      ? AppHelpers.wishListedIcon
                      : AppHelpers.notWishListedIcon,
                  color: finalIsWishListed
                      ? context.ds.brandText
                      : context.ds.textStrong,
                ),
                AppLocalizations.of(context)!.wishlist,
              ),
            );
          },
        );
      },
    );
  }

  /// Share button, shown under the photo (moved from the app bar, #57).
  Widget _shareButton(BuildContext context) {
    return AnimatedButton(
      onTap: () async {
        final location = LocationService.getStoredLocation();
        final lat = location?.latitude ?? SettingsData.instance.web?.defaultLatitude ?? '23.2420';
        final lng = location?.longitude ?? SettingsData.instance.web?.defaultLongitude ?? '69.6669';
        final web = SettingsData.instance.web;
        final url = web?.customerWebUrl ?? '';

        if (url.isNotEmpty) {
          // Path template + domain BOTH dynamic. Backend can change
          // {slug}/{lat}/{lng} URL pattern without an app release.
          final base = url.endsWith('/') ? url.substring(0, url.length - 1) : url;
          final tpl = web?.productSharePath ?? '/share/products/{slug}?lat={lat}&lng={lng}';
          final filled = tpl
              .replaceAll('{slug}', widget.loadedProduct!.slug)
              .replaceAll('{lat}', '$lat')
              .replaceAll('{lng}', '$lng');
          final productLink = '$base$filled';

          final l10n = AppLocalizations.of(context)!;
          final shareText = '${l10n.checkOutThisProduct}\n$productLink';
          try {
            await SharePlus.instance.share(
              ShareParams(
                text: shareText,
                title: l10n.shopShareProduct,
              ),
            );
          } catch (e) {
            debugPrint('Error sharing link: $e');
          }
        } else {
          debugPrint('No URL to share');
        }
      },
      child: _circle(
        context,
        Icon(TablerIcons.share_2, color: context.ds.textStrong),
        AppLocalizations.of(context)!.shopShareProduct,
      ),
    );
  }

  /// The round white action button over the photo (back, search, wishlist, share): 48dp, soft shadow, with a
  /// spoken name since it only holds an icon.
  Widget _circle(BuildContext context, Widget icon, String label) {
    final ds = context.ds;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: ds.surface.withValues(alpha: 0.94),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: ds.isDark ? const Color(0x66000000) : const Color(0x24101828),
                blurRadius: 6,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: icon,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context)!;
    if (widget.panel) return _panel(context);
    return SliverAppBar(
      expandedHeight: 400,
      leadingWidth: 64,
      title: BlocBuilder<ProductDetailBloc, ProductDetailState>(
        builder: (BuildContext context, ProductDetailState state) {
          if (state is ProductDetailLoaded) {
            final product = state.productData[0];
            return AnimatedOpacity(
              opacity: widget.showTitle ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 200),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Text(
                  product.title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: ds.textStrong,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
      leading: Padding(
        padding: const EdgeInsetsDirectional.only(start: DsSpace.md),
        child: AnimatedButton(
          onTap: () {
            GoRouter.of(context).pop();
          },
          child: _circle(
            context,
            Icon(
              Directionality.of(context) == TextDirection.ltr
                  ? TablerIcons.chevron_left
                  : TablerIcons.chevron_right,
              size: 24,
              color: ds.textStrong,
            ),
            MaterialLocalizations.of(context).backButtonTooltip,
          ),
        ),
      ),
      pinned: true,
      backgroundColor: ds.surface,
      surfaceTintColor: Colors.transparent,
      elevation: widget.showTitle ? 1 : 0,
      shadowColor: Colors.black.withValues(alpha: 0.2),
      actions: [
        // Wishlist and share sit under the photo now, like Amazon (client
        // 2026-11-18, #57: "Amzon ka achha lag rha tha"); search stays here.
        AnimatedButton(
          onTap: () {
            GoRouter.of(context).push(AppRoutes.search);
          },
          child: _circle(
            context,
            Icon(TablerIcons.zoom, color: ds.textStrong),
            l10n.search,
          ),
        ),
        const SizedBox(width: DsSpace.md),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Builder(builder: _gallery),
      ),
    );
  }

  /// Landscape tablet: the gallery in a rounded white box with the same back and search buttons the
  /// sliver app bar shows, overlaid at its top corners.
  Widget _panel(BuildContext context) {
    final ds = context.ds;
    return Container(
      key: const Key('product-gallery-panel'),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: ds.surface, borderRadius: DsRadius.cardAll),
      child: Stack(
        children: [
          Positioned.fill(child: _gallery(context)),
          PositionedDirectional(
            top: DsSpace.md,
            start: DsSpace.md,
            child: AnimatedButton(
              onTap: () => GoRouter.of(context).pop(),
              child: _circle(
                context,
                Icon(
                  Directionality.of(context) == TextDirection.ltr
                      ? TablerIcons.chevron_left
                      : TablerIcons.chevron_right,
                  size: 24,
                  color: ds.textStrong,
                ),
                MaterialLocalizations.of(context).backButtonTooltip,
              ),
            ),
          ),
          PositionedDirectional(
            top: DsSpace.md,
            end: DsSpace.md,
            child: AnimatedButton(
              onTap: () => GoRouter.of(context).push(AppRoutes.search),
              child: _circle(
                context,
                Icon(TablerIcons.zoom, color: ds.textStrong),
                AppLocalizations.of(context)!.search,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The photo / video carousel with its dots, veg mark, info drawer and wishlist + share buttons.
  Widget _gallery(BuildContext context) {
    // Decide which data to use: loaded product first, then initialData
    final product = widget.loadedProduct;

    List<String> images = [];
    String videoUrl = '';
    final String heroTag = productHeroTag(widget.productSlug);

    if (product != null) {
      if (product.mainImage.isNotEmpty) images.add(product.mainImage);
      images.addAll(product.additionalImages);
      videoUrl = product.videoLink;
    } else if (widget.initialData != null) {
      images.add(widget.initialData!.mainImage);
      images.addAll(widget.initialData!.additionalImages);
      videoUrl = widget.initialData!.videoUrl;
    } else {
      return Container(color: Theme.of(context).colorScheme.surfaceContainerHighest);
    }

    final displayedImages = getDisplayedImages();
    final hasVideo = (widget.loadedProduct?.videoLink ??
            widget.initialData?.videoUrl ??
            '')
        .isNotEmpty;

    final int totalItems = videoUrl.isNotEmpty
        ? displayedImages.length + 1
        : displayedImages.length;

    return Stack(
      children: [
        CarouselSlider(
          carouselController: _controller,
          options: CarouselOptions(
            height: double.infinity,
            autoPlay: false,
            enableInfiniteScroll: false,
            enlargeCenterPage: false,
            viewportFraction: 1.0,
            onPageChanged: (index, reason) {
              setState(() {
                _currentPage = index;
              });
            },
          ),
          items: List.generate(totalItems, (index) {
            // Photos first; the video, if any, is the LAST slide
            // (client 2026-11-19: "Pahale Image dikhani chahiye ...
            // last me video aana chahiye"). It used to lead and
            // autoplay before any photo was seen.
            if (videoUrl.isNotEmpty &&
                hasVideo &&
                index == displayedImages.length) {
              return GestureDetector(
                onTap: () => _openFullScreenSlider(context,
                    displayedImages, videoUrl, displayedImages.length),
                child: Container(
                  color: Colors.black,
                  child: ProductVideoPlayer(
                    videoUrl: videoUrl,
                    isActive: _currentPage == index,
                  ),
                ),
              );
            }

            final int imageIndex = index;
            final imageUrl = displayedImages[imageIndex];

            return GestureDetector(
              onTap: () => _openFullScreenSlider(
                context,
                displayedImages,
                videoUrl,
                index,
              ),
              child: SizedBox(
                width: MediaQuery.of(context).size.width,
                child: Hero(
                  tag: (imageUrl == displayedImages.first)
                      ? heroTag
                      : productGalleryHeroTag(widget.productSlug, imageIndex),
                  // #208: DsNetImage loads the photo as before (contain) but draws the name tile, not the
                  // server's big grey stock picture, for an item that has no photo.
                  child: DsNetImage(
                    path: imageUrl,
                    fallbackText: widget.loadedProduct?.title ?? widget.initialData?.title ?? '',
                    fit: BoxFit.contain,
                    borderRadius: BorderRadius.zero,
                    background: Colors.transparent,
                  ),
                ),
              ),
            );
          }),
        ),
        if (totalItems > 1)
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Semantics(
              liveRegion: true,
              label: AppLocalizations.of(context)!
                  .pdpPhotoOf(_currentPage + 1, totalItems),
              excludeSemantics: true,
              child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(totalItems, (i) {
                final isActive = _currentPage == i;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  width: isActive ? 20 : 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: isActive
                        ? context.ds.brand
                        : context.ds.fieldBorder,
                  ),
                );
              }),
            ),
            ),
          ),
        if (product != null &&
            (product.indicator.isNotEmpty &&
                (product.indicator == 'veg' ||
                    product.indicator == 'non-veg')))
          PositionedDirectional(
            bottom: 20, // start side: the end corner holds wishlist + share
            start: 16,
            // customer-app-08: text alternative for the colour-only marker.
            child: Semantics(
              label: product.indicator == 'veg'
                  ? AppLocalizations.of(context)?.a11yVeg
                  : AppLocalizations.of(context)?.a11yNonVeg,
              child: Container(
              width: 24.sp,
              height: 24.sp,
              padding: EdgeInsets.all(4.sp),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: product.indicator == 'veg'
                        ? Colors.green
                        : Colors.red,
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: Center(
                  // customer-app-08: circle (veg) / triangle (non-veg).
                  child: SizedBox(
                    width: 10.sp,
                    height: 10.sp,
                    child: productIndicatorMark(
                      isVeg: product.indicator == 'veg',
                      color: product.indicator == 'veg'
                          ? Colors.green
                          : Colors.red,
                    ),
                  ),
                ),
              ),
            ),
            ),
          ),
        if (product != null &&
            (product.brand.isNotEmpty ||
                product.seller.isNotEmpty ||
                product.category.isNotEmpty ||
                product.indicator.isNotEmpty))
          DrawerOverlay(
            key: _drawerKey,
            onToggle: _toggleDrawer,
            customFields: product.customFields,
            brandName:
                capitalizeFirstLetter(removeUnderscores(product.brandName)),
            categoryName: capitalizeFirstLetter(
                removeUnderscores(product.categoryName)),
            indicator: capitalizeFirstLetter(
                removeUnderscores(product.indicator)),
            sellerName: capitalizeFirstLetter(
                removeUnderscores(product.seller)),
          ),
        // Wishlist + share under the photo, right side, like Amazon
        // (client 2026-11-18, #57). Only once the product is loaded:
        // both need its ids / slug.
        if (widget.loadedProduct != null)
          Positioned(
            right: 12,
            bottom: 12,
            child: Row(
              key: const Key('product-photo-actions'),
              mainAxisSize: MainAxisSize.min,
              children: [
                _wishlistButton(context),
                const SizedBox(width: 10),
                _shareButton(context),
              ],
            ),
          ),
      ],
    );
  }

  List<String> getDisplayedImages() {
    // Rule + tests live in gallery_images.dart.
    return buildGalleryImages(
      product: widget.loadedProduct,
      initialData: widget.initialData,
      selectedVariant: widget.selectedVariant,
    );
  }

  void _openFullScreenSlider(
    BuildContext context,
    List<String> images,
    String videoUrl,
    int initialIndex,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ImageSliderPage(
          images: images,
          videoUrl: videoUrl,
          initialIndex: initialIndex,
        ),
      ),
    );
  }
}

class DrawerOverlay extends StatefulWidget {
  final VoidCallback onToggle;
  final List<CustomField> customFields;
  final String brandName;
  final String categoryName;
  final String indicator;
  final String sellerName;

  const DrawerOverlay({
    super.key,
    required this.onToggle,
    required this.customFields,
    required this.brandName,
    required this.categoryName,
    required this.indicator,
    required this.sellerName,
  });

  @override
  State<DrawerOverlay> createState() => _DrawerOverlayState();
}

class _DrawerOverlayState extends State<DrawerOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _drawerController;
  late Animation<Offset> _drawerAnimation;
  late Animation<Offset> _buttonAnimation;
  bool _isDrawerOpen = false;

  @override
  void initState() {
    super.initState();
    _drawerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _drawerController.addStatusListener((status) {
      if (status == AnimationStatus.dismissed) {
        setState(() {
          _isDrawerOpen = false;
        });
      }
    });

    // Button slides out to left (0 to -1)
    _buttonAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(-2.0, 0.0),
    ).animate(CurvedAnimation(
      parent: _drawerController,
      curve: const Interval(0.0, 0.4, curve: Curves.easeInOut),
    ));

    // Drawer slides in from left (-1 to 0)
    _drawerAnimation = Tween<Offset>(
      begin: const Offset(-1.0, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _drawerController,
      curve: const Interval(0.3, 1.0, curve: Curves.easeInOut),
    ));
  }

  @override
  void dispose() {
    _drawerController.dispose();
    super.dispose();
  }

  void toggleDrawer() {
    if (_drawerController.isDismissed) {
      setState(() {
        _isDrawerOpen = true;
      });
      _drawerController.forward();
    } else {
      _drawerController.reverse();
    }
  }

  void _closeDrawer() {
    if (_drawerController.isCompleted || _drawerController.isAnimating) {
      _drawerController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final drawerWidth =
        isTablet(context) ? 250.0 : MediaQuery.of(context).size.width * 0.4;
    return Stack(
      children: [
        // Dark overlay - only visible when drawer is open
        if (_isDrawerOpen)
          Positioned.fill(
            child: GestureDetector(
              onTap: _closeDrawer,
              child: AnimatedBuilder(
                animation: _drawerController,
                builder: (context, child) {
                  return Opacity(
                    opacity: _drawerController.value.clamp(0.0, 1.0),
                    child: Container(
                      color: Colors.black.withValues(alpha: 0.2),
                    ),
                  );
                },
              ),
            ),
          ),

        if (_isDrawerOpen)
          PositionedDirectional(
            top: 0,
            bottom: 0,
            start: 0,
            child: SlideTransition(
              textDirection:
                  Localizations.localeOf(context).languageCode == 'ar'
                      ? TextDirection.rtl
                      : TextDirection.ltr,
              position: _drawerAnimation,
              child: Row(
                children: [
                  // Main drawer
                  Container(
                    width: drawerWidth,
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                    ),
                    child: SafeArea(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(
                            height: 70,
                          ),

                          // Menu content
                          Expanded(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppLocalizations.of(context)?.shopKeyFeatures ?? 'Key features',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),

                                  // ── Dynamic key features section ─────────────────────────────────────
                                  ..._buildDynamicKeyFeatures(),

                                  // ── Optional fallback items when we have very few custom fields ──────
                                  if (widget.customFields.length <= 2) ...[
                                    if (widget.brandName.isNotEmpty) ...[
                                      customDivider(),
                                      _buildMenuItem(AppLocalizations.of(context)?.brand ?? 'Brand', widget.brandName),
                                    ],
                                    if (widget.categoryName.isNotEmpty &&
                                        widget.customFields.length <= 1) ...[
                                      customDivider(),
                                      _buildMenuItem(
                                          AppLocalizations.of(context)?.category ?? 'Category', widget.categoryName),
                                    ],
                                    if (widget.indicator.isNotEmpty &&
                                        widget.customFields.length <= 1) ...[
                                      customDivider(),
                                      _buildMenuItem(
                                          AppLocalizations.of(context)?.indicator ?? 'Indicator', widget.indicator),
                                    ],
                                    if(!AppHelpers.systemVendorTypeIsSingle)
                                      if (widget.sellerName.isNotEmpty &&
                                          widget.customFields.length <= 1) ...[
                                        customDivider(),
                                        _buildMenuItem(
                                            AppLocalizations.of(context)?.shopSeller ?? 'Seller', widget.sellerName),
                                    ],
                                  ],

                                  // if(widget.brandName.isNotEmpty)...[
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    alignment: AlignmentDirectional.bottomEnd,
                    margin: const EdgeInsets.only(bottom: 60),
                    child: GestureDetector(
                      onTap: _closeDrawer,
                      child: Container(
                        height: 60,
                        width: 32,
                        decoration: const BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadiusDirectional.only(
                            topEnd: Radius.circular(10),
                            bottomEnd: Radius.circular(10),
                          ),
                        ),
                        child: const Icon(
                          TablerIcons.chevron_left,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

        // Trigger button - slides out when drawer opens
        PositionedDirectional(
          bottom: 60,
          start: 0,
          child: SlideTransition(
            textDirection: Localizations.localeOf(context).languageCode == 'ar'
                ? TextDirection.rtl
                : TextDirection.ltr,
            position: _buttonAnimation,
            child: Semantics(
              button: true,
              label: AppLocalizations.of(context)?.shopKeyFeatures ?? 'Key features',
              excludeSemantics: true,
              onTap: toggleDrawer,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: toggleDrawer,
                // 48dp-wide touch area, the visible tab is 28dp.
                child: SizedBox(
                  height: 64,
                  width: 48,
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Container(
                      height: 60,
                      width: 28,
                      decoration: BoxDecoration(
                        color: context.ds.surface.withValues(alpha: 0.94),
                        border: Border.all(color: context.ds.divider),
                        borderRadius: const BorderRadiusDirectional.only(
                          topEnd: Radius.circular(12),
                          bottomEnd: Radius.circular(12),
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          Directionality.of(context) == TextDirection.ltr
                              ? TablerIcons.chevron_right
                              : TablerIcons.chevron_left,
                          color: context.ds.textStrong,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildDynamicKeyFeatures() {
    final fields = widget.customFields;
    if (fields.isEmpty) return [];

    // Decide how many custom fields to show
    const maxCustom = 3;
    final showCount = fields.length >= maxCustom ? maxCustom : fields.length;

    final List<Widget> items = [];

    // Add the chosen number of custom fields
    for (int i = 0; i < showCount; i++) {
      final field = fields[i];
      final value = field.value?.toString() ?? '';
      if (value.isNotEmpty) {
        items.add(customDivider());
        items.add(_buildMenuItem(field.key, value));
      }
    }

    return items;
  }

  Widget _buildMenuItem(String label, String value) {
    return Material(
      color: Colors.transparent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 11,
            ),
          ),
          const SizedBox(width: 16),
          Text(
            value,
            style: const TextStyle(
                color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget customDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        height: 0.5,
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
        ),
        decoration: const BoxDecoration(
            gradient: LinearGradient(
                begin: AlignmentDirectional
                    .centerStart, // Starts fade from leading edge
                end: AlignmentDirectional.centerEnd,
                colors: [
              Colors.white54,
              Colors.white54,
              Colors.white38,
              Colors.white38,
              Colors.white24,
              Colors.white24,
              Colors.white12,
              Colors.white12,
              Colors.white10,
              Colors.transparent,
              Colors.transparent,
              Colors.transparent,
            ])),
      ),
    );
  }
}

