import 'package:flutter/material.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/config/helper.dart';
import 'package:aasyou/utils/widgets/custom_image_container.dart';

/// Flat, edge-to-edge brand card.
///
/// Phase B (B4) restyle:
///  - No outer padding
///  - 12dp rounded ClipRRect on the outer surface
///  - Logo fills the entire card with BoxFit.cover
///  - Fixed size: 64x64 phone / 80x80 tablet
///  - InkWell tap ripple (caller wires routing via [onTap])
///  - Brand name text intentionally removed — logo speaks for itself.
class CustomBrandsCard extends StatelessWidget {
  final String brandName;
  final String brandImage;
  final VoidCallback? onTap;

  const CustomBrandsCard({
    super.key,
    required this.brandName,
    required this.brandImage,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final double size = isTablet(context) ? 80 : 64;
    final hasLogo = brandImage.trim().isNotEmpty && !isServerPlaceholderImage(brandImage);

    return SizedBox(
      width: size,
      height: size,
      child: Material(
        color: context.ds.surface,
        shape: RoundedRectangleBorder(
          borderRadius: DsRadius.tileAll,
          side: BorderSide(color: context.ds.divider),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(DsSpace.xs),
            // #221 (client, 9 Dec 2026): brands without a logo come back as the server's grey "LOGO"
            // picture (assets/images/brand-placeholder.png), so Top Brands was a row of identical
            // "LOGO" tiles. Such a brand shows its name instead.
            child: hasLogo
                ? CustomImageContainer(
                    imagePath: brandImage,
                    width: size,
                    height: size,
                    // Brand LOGO — never edge-crop a logo.
                    fit: BoxFit.contain,
                    memCacheWidth: 200,
                  )
                : Center(
                    child: Text(
                      brandName,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: size >= 80 ? 12.5 : 11,
                        fontWeight: FontWeight.w700,
                        height: 1.15,
                        color: context.ds.textStrong,
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
