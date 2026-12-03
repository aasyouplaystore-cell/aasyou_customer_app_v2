import 'dart:developer';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/screens/product_listing_page/model/product_listing_type.dart';

import '../../../utils/widgets/custom_shimmer.dart';
import '../bloc/banner/banner_bloc.dart';
import '../bloc/banner/banner_state.dart';
import '../model/banner_model.dart';
import 'home_blur_fill_image.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// Auto-playing carousel slider used for both the top hero banner and the
/// middle banner section on the home tab.
///
/// Responsive behavior (customer redesign, Dec 2026):
///   - Each slide keeps a predictable aspect across form factors:
///       * phone   (<600w)         -> 2:1 (the admin banner form crops to 2:1;
///                                    ideal artwork 1200 x 600 px)
///       * tablet  (600w - 1024w)  -> 3:1
///       * desktop (>=1024w)       -> 4:1
///   - Every banner is a full-width rounded card inside the page's 16dp margins
///     (owner's home reference, 2 Dec 2026: no neighbour peeking in); several
///     auto-play. Desktop shows two banners side by side.
///   - A small page indicator (max 5 dots, the current one a brand pill) sits
///     centred under the banner (hidden for a single banner).
///   - Rounded 16dp card, no border or shadow (a hairline in dark mode).
///   - On tap, [BannerData.customUrl] (the cta link) wins when present:
///     internal URLs are routed via [GoRouter] (path-only segment), and
///     external URLs are opened with `url_launcher`. When no cta link is set,
///     the original type-based switch (`brand` / `category` / `product`) is
///     used as the fallback.
class AutoPlayCarouselSlider extends StatefulWidget {
  final List<BannerData> banners;
  final Duration autoPlayInterval;

  const AutoPlayCarouselSlider({
    super.key,
    required this.banners,
    this.autoPlayInterval = const Duration(seconds: 4),
  });

  @override
  State<AutoPlayCarouselSlider> createState() => _AutoPlayCarouselSliderState();
}

class _AutoPlayCarouselSliderState extends State<AutoPlayCarouselSlider> {
  int _currentIndex = 0;
  final CarouselSliderController _carouselController =
      CarouselSliderController();

  // Responsive breakpoints (logical px, width-based to match web parity).
  static const double _tabletBreakpoint = 600;
  static const double _desktopBreakpoint = 1024;

  double _aspectRatioForWidth(double width) {
    if (width >= _desktopBreakpoint) return 4 / 1;
    if (width >= _tabletBreakpoint) return 3 / 1;
    return 2 / 1;
  }

  double _viewportFractionForWidth(double width, int count) {
    // Desktop: show 2 banners side-by-side.
    if (width >= _desktopBreakpoint) return 0.5;
    // Phone / tablet: one full-width card at a time (the dots under it say there is more).
    return 1.0;
  }

  /// Height of the dots row under the banner (8dp gap + 6dp dots + 4dp).
  static const double _dotsHeight = 18;

  /// Tallest banner on a tablet.
  static const double _tabletMaxHeight = 280;

  @override
  Widget build(BuildContext context) {
    if (widget.banners.isEmpty) {
      return const SizedBox.shrink();
    }
    final ds = context.ds;
    final int count = widget.banners.length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.of(context).size.width;
        final bool tablet = context.isTablet;
        final double aspect = _aspectRatioForWidth(width);
        double viewportFraction = _viewportFractionForWidth(width, count);
        // The page's 16dp margins (desktop: 8dp between the two side-by-side banners).
        double sidePad = width >= _desktopBreakpoint && count > 1 ? DsSpace.sm : DsSpace.lg;
        double sliderHeight = (width * viewportFraction - 2 * sidePad) / aspect;
        if (tablet) {
          // Tablets keep the admin art's 2:1 shape at most _tabletMaxHeight tall: two banners side by side
          // in landscape, one with a peek of the next in portrait (slides start on the page gutter).
          final bool two = context.isExpanded && count > 1;
          sidePad = two ? DsSpace.sm : DsSpace.lg;
          final double slot = two ? width / 2 : width;
          sliderHeight = math.min((slot - 2 * sidePad) / 2, _tabletMaxHeight);
          viewportFraction = count > 1 ? math.min(1.0, (sliderHeight * 2 + 2 * sidePad) / width) : 1.0;
        }

        // Max 5 pagination dots; if >5 banners only first 5 get dots.
        final int dotCount = count < 5 ? count : 5;

        // Customer redesign: a clean rounded card (no border / shadow; a hairline in dark mode), the
        // server artwork shown whole, and a small page indicator centred under it.
        return SizedBox(
          height: sliderHeight + (dotCount > 1 ? _dotsHeight : 0),
          child: Column(
            children: [
              SizedBox(
                height: sliderHeight,
                child: CarouselSlider.builder(
                  carouselController: _carouselController,
                  itemCount: count,
                  itemBuilder: (context, index, realIndex) {
                    final banner = widget.banners[index];
                    return Semantics(
                      button: true,
                      label: banner.title,
                      child: GestureDetector(
                        onTap: () => _handleBannerTap(banner, context),
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: sidePad),
                          child: Container(
                            decoration: BoxDecoration(
                              color: ds.surfaceMuted,
                              borderRadius: DsRadius.cardAll,
                              border: ds.isDark ? Border.all(color: ds.divider, width: 0.5) : null,
                            ),
                            clipBehavior: Clip.antiAlias,
                            // Admin banner: full art visible. The admin form crops it to 2:1, which fills
                            // the phone slot exactly; older art of another shape gets a blurred fill, never
                            // grey bands or a crop.
                            child: HomeBlurFillImage(
                              path: banner.bannerImage ?? '',
                              memCacheWidth: 1200,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                  options: CarouselOptions(
                    height: sliderHeight,
                    viewportFraction: viewportFraction,
                    padEnds: !tablet,
                    enlargeCenterPage: false,
                    // One banner stays still (auto-play would slide it onto itself).
                    autoPlay: count > 1,
                    enableInfiniteScroll: count > 1,
                    autoPlayInterval: widget.autoPlayInterval,
                    autoPlayAnimationDuration: const Duration(milliseconds: 600),
                    autoPlayCurve: Curves.easeInOut,
                    onPageChanged: (index, reason) {
                      setState(() {
                        _currentIndex = index;
                      });
                    },
                  ),
                ),
              ),
              if (dotCount > 1)
                ExcludeSemantics(
                  child: Padding(
                    padding: const EdgeInsets.only(top: DsSpace.sm),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(dotCount, (index) {
                        final bool isActive = _currentIndex == index;
                        return AnimatedContainer(
                          duration: DsMotion.fast,
                          margin: const EdgeInsets.symmetric(horizontal: 2.5),
                          height: 6,
                          width: isActive ? 18 : 6,
                          decoration: BoxDecoration(
                            color: isActive ? ds.brand : ds.divider,
                            borderRadius: DsRadius.pillAll,
                          ),
                        );
                      }),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Tap handling
  // ---------------------------------------------------------------------------

  void _handleBannerTap(BannerData banner, BuildContext context) {
    final String? cta = banner.customUrl?.trim();
    if (cta != null && cta.isNotEmpty) {
      _openCtaLink(cta, context);
      return;
    }
    _navigateByType(banner, context);
  }

  void _openCtaLink(String cta, BuildContext context) {
    Uri? uri;
    try {
      uri = Uri.parse(cta);
    } catch (_) {
      uri = null;
    }

    // Internal: relative path or empty scheme/host -> GoRouter push.
    final bool isInternal = uri == null ||
        !uri.hasScheme ||
        (uri.scheme != 'http' && uri.scheme != 'https');

    if (isInternal) {
      // Use only the path (+ query, if any) so GoRouter can resolve it.
      String internalPath;
      if (uri != null && uri.path.isNotEmpty) {
        internalPath = uri.path;
        if (uri.hasQuery) internalPath = '$internalPath?${uri.query}';
      } else {
        internalPath = cta.startsWith('/') ? cta : '/$cta';
      }
      try {
        GoRouter.of(context).push(internalPath);
      } catch (e) {
        log('Banner cta internal push failed for "$internalPath": $e');
      }
      return;
    }

    // External: hand off to url_launcher.
    launchUrl(uri, mode: LaunchMode.externalApplication).catchError((e) {
      log('Banner cta external launch failed for "$cta": $e');
      return false;
    });
  }

  void _navigateByType(BannerData banner, BuildContext context) {
    switch (banner.type) {
      case 'brand':
        GoRouter.of(context).push(
          AppRoutes.productListing,
          extra: {
            'isTheirMoreCategory': false,
            'title': banner.title,
            'logo': banner.bannerImage,
            'totalProduct': '',
            'type': ProductListingType.brand,
            'identifier': banner.brandSlug,
          },
        );
        break;

      case 'category':
        GoRouter.of(context).push(
          AppRoutes.productListing,
          extra: {
            'isTheirMoreCategory': false,
            'title': banner.title,
            'logo': banner.bannerImage,
            'totalProduct': '',
            'type': ProductListingType.category,
            'identifier': banner.categorySlug,
          },
        );
        break;

      case 'product':
        final slug = banner.productSlug?.toString() ?? '';
        if (slug.isEmpty) return;
        GoRouter.of(context).push(
          AppRoutes.productDetailPage,
          extra: {'productSlug': slug},
        );
        break;

      default:
        log('Unknown banner type: ${banner.type}');
        return;
    }
  }
}

Widget middleBannersWidget() {
  return BlocBuilder<BannerBloc, BannerState>(
    builder: (BuildContext context, BannerState state) {
      if (state is BannerLoaded) {
        return AutoPlayCarouselSlider(banners: state.middleBannerData);
      } else if (state is BannerLoading) {
        return const BannerSliderSkeleton();
      }
      return const SizedBox.shrink();
    },
  );
}

/// Loading stand-in with the banner's own size (16dp margins, 2:1 on phones), so nothing jumps when the
/// artwork arrives.
class BannerSliderSkeleton extends StatelessWidget {
  const BannerSliderSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: DsSpace.lg),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth.isFinite ? constraints.maxWidth : MediaQuery.of(context).size.width;
          return ShimmerWidget.rectangular(
            isBorder: true,
            height: context.isTablet ? math.min(width / 2, 280) : width / 2,
            borderRadius: DsRadius.card,
          );
        },
      ),
    );
  }
}
