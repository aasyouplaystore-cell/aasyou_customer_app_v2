import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../../utils/widgets/custom_image_container.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// Server artwork shown whole ([BoxFit.contain]) over a blurred, zoomed copy of itself, so a picture whose
/// shape does not match its slot fills it without grey bands and without being cropped.
class HomeBlurFillImage extends StatelessWidget {
  const HomeBlurFillImage({super.key, required this.path, this.memCacheWidth = 600, this.errorWidget});

  final String path;
  final int memCacheWidth;
  final Widget? errorWidget;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: ds.surfaceMuted),
        // Zoomed so the blur's soft edges fall outside the clip.
        ClipRect(
          child: Transform.scale(
            scale: 1.35,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: CustomImageContainer(
                imagePath: path,
                fit: BoxFit.cover,
                memCacheWidth: 120,
                placeholder: const SizedBox.shrink(),
                errorWidget: const SizedBox.shrink(),
              ),
            ),
          ),
        ),
        CustomImageContainer(
          imagePath: path,
          fit: BoxFit.contain,
          memCacheWidth: memCacheWidth,
          placeholder: const SizedBox.shrink(),
          errorWidget: errorWidget ?? const SizedBox.shrink(),
        ),
      ],
    );
  }
}
