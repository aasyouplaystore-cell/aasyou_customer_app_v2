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

  // The variant's own photos: all of them (several per variant since
  // 2026-11-18), else its single main photo.
  final variantPhotos = selectedVariant == null
      ? const <String>[]
      : (selectedVariant.images.isNotEmpty
          ? selectedVariant.images
          : (selectedVariant.image.isNotEmpty
              ? [selectedVariant.image]
              : const <String>[]));

  if (selectedVariant != null && variantPhotos.isNotEmpty) {
    // The variant's own photos lead, so picking a colour shows them at once.
    images.addAll(variantPhotos);

    // Two or more variants with their own photos = a colour-wise product. Its
    // product images are then the other colours' photos (catalog phones: the
    // main image is one colour, the gallery the rest), so showing them next to
    // the chosen colour put every variant's photo in one gallery (client,
    // 2026-11-18: "All veriyant ki photo ek sath aa rhi hai"). Only the chosen
    // variant's photo is shown. A product with a single imaged variant keeps
    // its gallery below, since those are extra angles of the same item.
    final imagedVariants = product.variants
        .where((v) => v.image.isNotEmpty || v.images.isNotEmpty)
        .length;
    if (imagedVariants > 1) return images.toSet().toList();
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
