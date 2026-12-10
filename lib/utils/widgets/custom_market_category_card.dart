import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:aasyou/widgets/ds/ds.dart';

import '../../screens/home_page/model/market_category_model.dart';
import 'custom_image_container.dart';

/// Phase B card primitive for market categories.
///
/// The whole category photo (never cropped, over a blurred copy of itself)
/// with a bottom gradient scrim and a stacked title + subtitle (searchLabels
/// join) at the bottom-start. Aspect-locked to 4:5 and clipped with a 16dp
/// radius.
///
/// RTL-aware via [PositionedDirectional]. Backend customisation fields
/// (background_color / font_color / background_image) are intentionally not
/// honored in this variant — the design is a uniform image+scrim treatment.
class CustomMarketCategoryCard extends StatelessWidget {
  final MarketCategoryData data;
  final VoidCallback? onTap;

  const CustomMarketCategoryCard({
    super.key,
    required this.data,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final String title = data.title ?? '';
    final String? image = data.image;
    final String subtitle =
        (data.searchLabels?.take(3).join(' • ') ?? '');

    return AspectRatio(
      aspectRatio: 4 / 5,
      child: ClipRRect(
        borderRadius: DsRadius.cardAll,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Layer 1: the whole photo, never cropped. Admins upload
                // square or wide photos for this 4:5 tile and `cover` cut
                // their sides off (client, 2026-11-17). The photo is shown
                // with `contain` over a blurred, zoomed copy of itself that
                // fills the leftover bands; a 4:5 photo still fills the tile.
                ColoredBox(color: theme.colorScheme.surfaceContainerHigh),
                if (image != null && image.isNotEmpty) ...[
                  ImageFiltered(
                    imageFilter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                    child: CustomImageContainer(
                      key: const ValueKey('market-card-backdrop'),
                      imagePath: image,
                      fit: BoxFit.cover,
                      memCacheWidth: 120,
                      placeholder: const SizedBox.shrink(),
                      errorWidget: const SizedBox.shrink(),
                    ),
                  ),
                  ColoredBox(color: Colors.black.withValues(alpha: 0.12)),
                  CustomImageContainer(
                    key: const ValueKey('market-card-photo'),
                    imagePath: image,
                    fit: BoxFit.contain,
                    memCacheWidth: 600,
                    placeholder: const SizedBox.shrink(),
                    errorWidget: const SizedBox.shrink(),
                  ),
                ],

                // Layer 2: bottom gradient scrim for legibility (lower half
                // only, so the photo itself stays bright)
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0.4, 1.0],
                      colors: [
                        Colors.transparent,
                        Color(0xE6101418),
                      ],
                    ),
                  ),
                ),

                // Layer 3: bottom-start title + subtitle
                PositionedDirectional(
                  bottom: 10,
                  start: 10,
                  end: 10,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          height: 1.2,
                        ),
                      ),
                      if (subtitle.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xDEFFFFFF),
                              fontSize: 11,
                              height: 1.2,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
