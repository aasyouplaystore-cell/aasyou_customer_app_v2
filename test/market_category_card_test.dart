import 'package:aasyou/screens/home_page/model/market_category_model.dart';
import 'package:aasyou/utils/widgets/custom_image_container.dart';
import 'package:aasyou/utils/widgets/custom_market_category_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// The market tile is 4:5 but admins upload square or wide photos; `cover` cut
// their sides off (client screenshot, 2026-11-17). The tile now shows the whole
// photo (`contain`) over a blurred copy of itself.
void main() {
  Future<void> pump(WidgetTester tester, String? image) => tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 200,
                child: CustomMarketCategoryCard(
                  data: MarketCategoryData(
                    title: 'Chomu Market',
                    slug: 'chomu-market',
                    // An asset path keeps the test off the network; the card
                    // treats it like any other image path.
                    image: image,
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  testWidgets('the photo is shown whole, never cropped', (tester) async {
    await pump(tester, 'assets/images/placeholder.png');
    final photo = tester.widget<CustomImageContainer>(
        find.byKey(const ValueKey('market-card-photo')));
    expect(photo.fit, BoxFit.contain);
  });

  testWidgets('a blurred copy of the photo fills the leftover space',
      (tester) async {
    await pump(tester, 'assets/images/placeholder.png');
    final backdrop = find.byKey(const ValueKey('market-card-backdrop'));
    expect(tester.widget<CustomImageContainer>(backdrop).fit, BoxFit.cover);
    expect(
      find.ancestor(of: backdrop, matching: find.byType(ImageFiltered)),
      findsOneWidget,
    );
  });

  testWidgets('tile stays 4:5 with the title, and works without a photo',
      (tester) async {
    await pump(tester, null);
    expect(find.text('Chomu Market'), findsOneWidget);
    expect(find.byKey(const ValueKey('market-card-photo')), findsNothing);
    final size = tester.getSize(find.byType(CustomMarketCategoryCard));
    expect(size.height / size.width, closeTo(1.25, 0.01));
    expect(tester.takeException(), isNull);
  });
}
