import 'package:flutter_test/flutter_test.dart';

import 'package:aasyou/screens/store_follow/view/followed_shops_page.dart';

/// #240 (client, 10 Dec 2026): "Follow shop 4 se jyada nhi aati hai kya".
/// Home shows two rows; "View all" opens every followed shop from the API.
void main() {
  Map<String, dynamic> store(int id) => {'id': id, 'name': 'Shop $id', 'slug': 'shop-$id'};

  test('reads every shop from the paginated followed-stores body', () {
    final body = {
      'success': true,
      'data': {'current_page': 1, 'data': [for (var i = 1; i <= 7; i++) store(i)]},
    };
    final shops = FollowedShopsPage.parse(body);
    expect(shops.length, 7);
    expect(shops.map((s) => s.id), [1, 2, 3, 4, 5, 6, 7]);
  });

  test('a plain list or an odd body does not crash', () {
    expect(FollowedShopsPage.parse({'data': [store(1)]}).length, 1);
    expect(FollowedShopsPage.parse({}), isEmpty);
    expect(FollowedShopsPage.parse({'data': 'x'}), isEmpty);
  });
}
