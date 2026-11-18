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

    // A colour that has its OWN set of photos (2 or more, uploaded per
    // variant) shows only those, like Amazon (client 2026-11-18, #56) — the
    // product photos would mix in the other colours. A colour with just one
    // photo still shows the product's photos after it: those are the
    // "multiple images" the vendor uploaded (client 2026-11-19: "Multiple
    // image hai lekin aa nhi rhi hai"); hiding them left one photo in all.
    final imagedVariants = product.variants
        .where((v) => v.image.isNotEmpty || v.images.isNotEmpty)
        .length;
    if (imagedVariants > 1 && variantPhotos.length > 1) {
      return images.toSet().toList();
    }
  }

  // Never a sibling variant's own photo (owner decision 2026-08-10, "merge ho
  // jaye"): a product photo that IS another variant's photo is left out.
  // Only with a selection: without one there is no "sibling", and filtering
  // every variant's photo could empty the gallery.
  final siblingPhotos = <String>{
    if (selectedVariant != null)
      for (final v in product.variants)
        if (v.id != selectedVariant.id) ...[
          if (v.image.isNotEmpty) v.image,
          ...v.images,
        ],
  }..removeAll(variantPhotos);

  if (product.mainImage.isNotEmpty) {
    images.add(product.mainImage);
  }

  // The product's own gallery. A variant with no image of its own falls back
  // to exactly these — never to a sibling variant's photo.
  images.addAll(product.additionalImages);

  // Deduplicate while preserving order.
  return images
      .where((i) => variantPhotos.contains(i) || !siblingPhotos.contains(i))
      .toSet()
      .toList();
}
