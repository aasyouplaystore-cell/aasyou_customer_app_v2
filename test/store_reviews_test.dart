import 'package:flutter_test/flutter_test.dart';
import 'package:aasyou/screens/near_by_stores/widgets/store_reviews_sheet.dart';

void main() {
  test('store reviews parse from the paginated seller-feedback body', () {
    final list = StoreReview.listFrom({
      'success': true,
      'data': {
        'current_page': 1,
        'data': [
          {'rating': 5, 'title': 'Badhiya', 'description': 'Time pe aaya', 'user': {'id': 3, 'name': 'Guru'}, 'created_at': '2026-11-26 21:10:00'},
          {'rating': '4', 'title': null, 'description': '', 'user': {'id': 4, 'name': ''}},
          'junk',
        ],
      },
    });
    expect(list, hasLength(2));
    expect(list.first.rating, 5);
    expect(list.first.userName, 'Guru');
    expect(list.first.createdAt?.day, 26);
    expect(list[1].rating, 4);
    expect(list[1].userName, 'Customer');
    expect(list[1].title, isEmpty);
  });

  test('a body without a list gives no reviews', () {
    expect(StoreReview.listFrom(null), isEmpty);
    expect(StoreReview.listFrom({'data': null}), isEmpty);
  });
}
