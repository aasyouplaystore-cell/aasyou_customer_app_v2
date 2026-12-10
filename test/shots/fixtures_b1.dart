// B1 (product details + add sheets) fixtures for the screenshot harness.
//
// - [kB1RichSlug]: the Aashirvaad atta with three pack sizes (one out of stock), highlight sections, custom
//   fields, Q&A cards (the product that used to blank the page in a debug build) and reviews.
// - [b1CafeNoodlesJson]: a product with two sizes and add-on groups for the variant / add-on sheets.
//
// Registered from registerShotFixtures in fixtures.dart (one line).
import 'fixtures.dart';
import 'fixtures_catalog.dart';
import '../support/shot_http.dart';

/// Atta with variants, FAQs and highlight sections (the "full" product page).
const String kB1RichSlug = 'aashirvaad-shudh-chakki-atta-5kg-rich';

Map<String, Object?> _variant(int id, String title, String pack, num mrp, num price, int stock, bool isDefault) => {
      ...variantJson(kAtta, stock: stock),
      'id': id,
      'title': title,
      'slug': 'aashirvaad-atta-${pack.replaceAll(' ', '')}',
      'price': mrp,
      'special_price': price,
      'is_default': isDefault,
      'stock': stock,
      'availability': stock > 0,
      'attributes': {'pack-size': pack},
    };

Map<String, Object?> b1RichProductJson() => {
      ...productJson(kAtta, detail: true),
      'slug': kB1RichSlug,
      'additional_images': [img(kAtta.image), img(kAtta.image)],
      'tags': ['atta', 'chakki', 'whole wheat'],
      'is_returnable': true,
      'item_count_in_cart': '1',
      'custom_fields': {'Shelf life': '6 months', 'Country of origin': 'India', 'FSSAI licence': '10019043001234'},
      'attributes': [
        {
          'id': 1,
          'name': 'Pack size',
          'slug': 'pack-size',
          'swatche_type': 'text',
          'values': ['1 kg', '5 kg', '10 kg'],
          'swatch_values': [
            {'value': '1 kg', 'swatch': ''},
            {'value': '5 kg', 'swatch': ''},
            {'value': '10 kg', 'swatch': ''},
          ],
        },
      ],
      'variants': [
        _variant(1012, '1 kg', '1 kg', 62, 58, 0, false),
        _variant(1011, '5 kg', '5 kg', 285, 265, 40, true),
        _variant(1013, '10 kg', '10 kg', 560, 499, 12, false),
      ],
      'custom_product_sections': [
        {
          'id': 1,
          'uuid': 'b1-sec-1',
          'title': 'Why you will love it',
          'description': 'Stone-ground the traditional way',
          'sort_order': 1,
          'fields': [
            {
              'id': 11,
              'uuid': 'b1-f-1',
              'title': 'Soft, fluffy rotis',
              'description': '100% whole wheat with the bran, so rotis stay soft for hours.',
              'image': img('atta'),
              'sort_order': 1,
            },
            {
              'id': 12,
              'uuid': 'b1-f-2',
              'title': 'No maida, no additives',
              'description': 'Just clean wheat, packed fresh and sealed for the kitchen.',
              'image': img('atta'),
              'sort_order': 2,
            },
          ],
        },
      ],
    };

/// A product with two sizes and add-on groups (spice level: required, pick one; extras: optional, pick any).
Map<String, Object?> b1CafeNoodlesJson() {
  Map<String, Object?> item(int id, String title, num price, {String indicator = 'veg', bool available = true}) => {
        'id': id,
        'uuid': 'b1-item-$id',
        'title': title,
        'slug': 'b1-item-$id',
        'indicator': indicator,
        'price': price,
        'cost': 0,
        'stock': 50,
        'is_available': available,
      };
  final groups = [
    {
      'id': 31,
      'uuid': 'b1-g-31',
      'title': 'Spice level',
      'slug': 'spice-level',
      'selection_type': 'single',
      'is_required': true,
      'sort_order': 1,
      'items': [item(311, 'Mild', 0), item(312, 'Medium', 0), item(313, 'Extra hot', 0)],
    },
    {
      'id': 32,
      'uuid': 'b1-g-32',
      'title': 'Add extras',
      'slug': 'add-extras',
      'selection_type': 'multiple',
      'is_required': false,
      'sort_order': 2,
      'items': [
        item(321, 'Extra cheese', 20),
        item(322, 'Boiled egg', 15, indicator: 'non_veg'),
        item(323, 'Mixed veggies', 10),
        item(324, 'Peri-peri masala', 5, available: false),
      ],
    },
  ];
  Map<String, Object?> variant(int id, String title, num mrp, num price, bool isDefault) => {
        ...variantJson(kMaggi),
        'id': id,
        'title': title,
        'slug': 'cafe-noodles-${title.toLowerCase()}',
        'price': mrp,
        'special_price': price,
        'is_default': isDefault,
        'addon_groups': groups,
      };
  return {
    ...productJson(kMaggi, detail: true),
    'title': 'Maggi Masala Noodles Bowl',
    'slug': 'maggi-masala-noodles-bowl',
    'variants': [variant(1061, 'Regular', 60, 54, true), variant(1062, 'Large', 95, 85, false)],
  };
}

void registerB1Fixtures(ShotBackend backend) {
  // Q&A cards only for the rich product (the plain product keeps "no FAQs", like the before shots).
  backend.on('GET', r'products/[^/]+/faqs', (r) {
    final slug = r.apiPath.split('/')[1];
    if (slug == kB1RichSlug) return ShotResponse.json(faqsFixture(kAtta.slug));
    return ShotResponse.json({
      'success': true,
      'message': 'Data retrieved successfully',
      'data': {'current_page': 1, 'data': <Object?>[], 'per_page': 10, 'total': 0, 'last_page': 1},
    });
  });
  backend.on('GET', r'products/' + kB1RichSlug, (_) {
    return ShotResponse.json({'success': true, 'message': 'Product retrieved successfully', 'data': b1RichProductJson()});
  });
}
