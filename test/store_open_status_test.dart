import 'package:aasyou/screens/near_by_stores/widgets/store_open_status.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// The store page's open/closed status moved from a pill on top of the banner
// (it covered the shop's photo, client 2026-11-17) into the info card.
void main() {
  Future<void> pump(WidgetTester tester, bool isOpen) => tester.pumpWidget(
        MaterialApp(
            home:
                Scaffold(body: Center(child: StoreOpenStatus(isOpen: isOpen)))),
      );

  testWidgets('open store shows "Open Now" in green', (tester) async {
    await pump(tester, true);
    final text = tester.widget<Text>(find.text('Open Now'));
    expect(text.style?.color, StoreOpenStatus.openColor);
    expect(find.text('Closed'), findsNothing);
  });

  testWidgets('closed store shows "Closed" in red', (tester) async {
    await pump(tester, false);
    final text = tester.widget<Text>(find.text('Closed'));
    expect(text.style?.color, StoreOpenStatus.closedColor);
    expect(find.text('Open Now'), findsNothing);
  });

  testWidgets('fits a narrow card column without overflow', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: 120, child: StoreOpenStatus(isOpen: true)),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
