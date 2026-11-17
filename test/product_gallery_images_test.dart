import 'package:flutter_test/flutter_test.dart';

import 'package:aasyou/screens/product_detail_page/model/product_detail_model.dart';
import 'package:aasyou/screens/product_detail_page/widgets/gallery_images.dart';

/// Owner decision (client complaint, 2026-08-10): the product gallery shows
/// the SELECTED variant's image only — a sibling variant's photo must never
/// sit in it ("merge ho jaye"), and a variant without its own photo falls
/// back to the product's images, not to another variant's.
///
/// The one case a device check could not reach (both imaged variants sit on a
/// product outside every delivery zone) is exactly the case pinned here.
void main() {
  ProductVariants variant(int id, String title, String image) =>
      ProductVariants(id: id, title: title, image: image, stock: 5);

  final red = variant(1, 'Red', 'https://cdn.test/red.jpg');
  final blue = variant(2, 'Blue', 'https://cdn.test/blue.jpg');
  final noImage = variant(3, 'Grey', '');

  ProductData product(List<ProductVariants> variants) => ProductData(
        id: 9,
        title: 'Test phone',
        mainImage: 'https://cdn.test/main.jpg',
        additionalImages: const [
          'https://cdn.test/g1.jpg',
          'https://cdn.test/g2.jpg',
        ],
        variants: variants,
      );

  test('selected variant image leads and the sibling is excluded', () {
    final images = buildGalleryImages(
      product: product([red, blue]),
      selectedVariant: red,
    );

    expect(images.first, red.image,
        reason: 'Picking a colour must show its photo at once.');
    expect(images, isNot(contains(blue.image)),
        reason: "A sibling variant's photo merged into the gallery — the "
            'exact complaint this change exists to fix.');
  });

  test(
      'a colour-wise product shows only the chosen colour, not the product '
      'images that hold the other colours (client 2026-11-18)', () {
    final images = buildGalleryImages(
      product: product([red, blue]),
      selectedVariant: red,
    );

    expect(images, [red.image],
        reason: 'Catalog phones keep the other colours in the product main '
            'image / gallery; showing them put every colour in one gallery.');
  });

  test('a single imaged variant keeps the product gallery (extra angles)', () {
    final images = buildGalleryImages(
      product: product([red, noImage]),
      selectedVariant: red,
    );

    expect(images.first, red.image);
    expect(
        images,
        containsAll([
          'https://cdn.test/main.jpg',
          'https://cdn.test/g1.jpg',
          'https://cdn.test/g2.jpg',
        ]));
  });

  test('switching the selection swaps which photo is shown', () {
    final images = buildGalleryImages(
      product: product([red, blue]),
      selectedVariant: blue,
    );

    expect(images.first, blue.image);
    expect(images, isNot(contains(red.image)));
  });

  test('a variant with no photo falls back to the product images only', () {
    final images = buildGalleryImages(
      product: product([red, noImage]),
      selectedVariant: noImage,
    );

    expect(images.first, 'https://cdn.test/main.jpg',
        reason: 'No variant photo -> the product main image leads.');
    expect(images, isNot(contains(red.image)),
        reason: "Another variant's photo must not fill the gap.");
  });

  test('no selection at all still shows the product gallery', () {
    final images = buildGalleryImages(product: product([red, blue]));

    expect(images.first, 'https://cdn.test/main.jpg');
    expect(images, isNot(contains(red.image)));
    expect(images, isNot(contains(blue.image)));
  });

  test('images never repeat even when the variant photo is also the main one',
      () {
    final dup = variant(4, 'Dup', 'https://cdn.test/main.jpg');
    final images = buildGalleryImages(
      product: product([dup, blue]),
      selectedVariant: dup,
    );

    expect(images.where((i) => i == 'https://cdn.test/main.jpg').length, 1);
  });
}
