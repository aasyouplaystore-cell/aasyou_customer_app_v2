import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/banner/banner_bloc.dart';
import '../../bloc/banner/banner_state.dart';
import '../banner_slider.dart';
import 'home_section_frame.dart';

/// Home tab section that renders the middle/carousel banner as a standalone
/// slice of UI, decoupled from [HomeFeaturedSection].
///
/// Previously the middle banner was passed in as a `Widget middleBanner`
/// constructor param to `HomeFeaturedSection` and injected between the first
/// featured section and the rest. The new home tab ordering requires the
/// carousel to live between "Browse Stores" and "Featured Brands", so it has
/// been promoted to its own section widget that reads the same [BannerBloc]
/// state directly.
///
/// Behavior (web parity):
///   - [BannerLoaded] -> [AutoPlayCarouselSlider] fed with
///     `state.middleBannerData`. The slider itself returns
///     `SizedBox.shrink()` when its `banners` list is empty, so empty
///     middle-banner data auto-hides without bubbling up.
///   - [BannerLoading] -> [BannerSliderSkeleton] (the banner's own size).
///   - Any other state (initial / failed) -> `SizedBox.shrink()`. Banner
///     failures are silent here so they cannot interfere with the
///     `FeatureSectionProductFailed -> NoDeliveryLocationPage` cascade
///     owned by `home_tab_content_section.dart`.
///
/// Mounted as a `SliverToBoxAdapter(child: HomeMiddleBannerSection())`
/// inside `home_tab_content_section.dart`.
class HomeMiddleBannerSection extends StatelessWidget {
  const HomeMiddleBannerSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BannerBloc, BannerState>(
      builder: (context, state) {
        if (state is BannerLoaded) {
          // Empty middleBannerData hides the section, gap included.
          if (state.middleBannerData.isEmpty) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(top: kHomeSectionGap),
            child: AutoPlayCarouselSlider(banners: state.middleBannerData),
          );
        }

        if (state is BannerLoading) {
          return const Padding(
            padding: EdgeInsets.only(top: kHomeSectionGap),
            child: BannerSliderSkeleton(),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}
