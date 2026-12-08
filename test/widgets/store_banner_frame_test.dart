import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// #207: every shop banner is uploaded 2:1 (ImageAspects.storeBanner). The home Featured Stores card
/// framed it 16:10 with BoxFit.cover, which cut ~10% off each side, so the shop name painted on the
/// signboard was chopped ("ozzy Inn Interio", "SWEETS & BAKE"). Every card that shows a store banner
/// must use the shared 2:1 frame.
void main() {
  const files = [
    'lib/screens/home_page/widgets/sections/home_featured_stores_section.dart',
    'lib/widgets/ds/ds_shop_parts.dart',
    'lib/screens/near_by_stores/widgets/store_banner_card.dart',
    'lib/screens/near_by_stores/view/nearyby_stores_page.dart',
    'lib/utils/widgets/popular_shop_card.dart',
  ];

  for (final path in files) {
    test('$path frames the store banner at the 2:1 store-banner shape', () {
      final src = File(path).readAsStringSync();
      expect(src.contains('16 / 10') || src.contains('16 / 9'), isFalse, reason: 'banner frame must not be 16:10 / 16:9');
      expect(
        src.contains('ImageAspects.storeBanner') || src.contains('kStoreBannerAspect'),
        isTrue,
        reason: 'banner frame must use ImageAspects.storeBanner',
      );
    });
  }
}
