import 'package:aasyou/utils/widgets/custom_delivery_time_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

// The client has no fast-delivery service yet; the backend switch sends a null ETA and the app must
// show no "N min" chip at all (it used to render " min" / "null min").
void main() {
  Future<void> pump(WidgetTester tester, String time) => tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(800, 300),
          builder: (_, __) => MaterialApp(
            home: Scaffold(body: DeliveryTimeWidget(time: time)),
          ),
        ),
      );

  for (final time in ['null', '', ' ', '0', '0.0', '-5', 'abc']) {
    testWidgets('hides the chip for "$time"', (tester) async {
      await pump(tester, time);
      expect(find.byType(Image), findsNothing);
      expect(find.textContaining('min'), findsNothing);
    });
  }

  testWidgets('shows the chip for a real ETA', (tester) async {
    await pump(tester, '107');
    expect(find.text('107 min'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
  });

  test('isValidDeliveryTime', () {
    expect(isValidDeliveryTime(null), isFalse);
    expect(isValidDeliveryTime('null'), isFalse);
    expect(isValidDeliveryTime('0'), isFalse);
    expect(isValidDeliveryTime('15'), isTrue);
    expect(isValidDeliveryTime('15.0'), isTrue);
  });
}
