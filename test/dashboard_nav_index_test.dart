import 'package:aasyou/screens/dashboard/view/dashboard.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // The bottom nav has 4 items (0..3); My Orders is a 5th shell branch (index 4).
  group('dashboardNavIndex', () {
    test('multi-vendor My Orders (opened from Account) highlights Account, not an out-of-range item', () {
      final index = dashboardNavIndex(4, singleVendor: false);
      expect(index, 3);
      expect(index, lessThan(4));
    });

    test('single-vendor My Orders is the nav\'s third item', () {
      expect(dashboardNavIndex(4, singleVendor: true), 2);
    });

    test('the four tab branches map to themselves', () {
      for (final single in [true, false]) {
        for (var i = 0; i < 4; i++) {
          expect(dashboardNavIndex(i, singleVendor: single), i);
        }
      }
    });
  });
}
