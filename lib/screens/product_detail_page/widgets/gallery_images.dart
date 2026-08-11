import '../model/product_detail_model.dart';
import '../model/product_initial_data.dart';

/// The images the product gallery shows, in order.
///
/// Owner decision (client complaint, 2026-08-10): the gallery carries the
/// SELECTED variant's image only — a sibling variant's photo must never sit
/// in it ("merge ho jaye"), and a variant without its own photo falls back to
/// the product's images, never to another variant's.
///
/// Pure function so the rule is testable without pumping the whole app-bar
/// widget (which needs blocs, screen-util and a network stack).
List<String> buildGalleryImages({
  ProductData? product,
  ProductInitialData? initialData,
  ProductVariants? selectedVariant,
}) {
  if (product == null) {
    return ([
      if (initialData?.mainImage != null && initialData!.mainImage.isNotEmpty)
        initialData.mainImage,
      ...?initialData?.additionalImages,
    ]).toSet().toList();
  }

  final List<String> images = [];

  if (selectedVariant != null && selectedVariant.image.isNotEmpty) {
    // The variant's own photo leads, so picking a colour shows it at once.
    images.add(selectedVariant.image);
  }

  if (product.mainImage.isNotEmpty) {
    images.add(product.mainImage);
  }

  // The product's own gallery. A variant with no image of its own falls back
  // to exactly these — never to a sibling variant's photo.
  images.addAll(product.additionalImages);

  // Deduplicate while preserving order.
  return images.toSet().toList();
}
