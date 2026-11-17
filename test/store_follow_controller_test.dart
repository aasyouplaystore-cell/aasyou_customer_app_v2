import 'package:aasyou/screens/store_follow/bloc/store_follow_bloc.dart';
import 'package:aasyou/screens/store_follow/repo/store_follow_repo.dart';
import 'package:flutter_test/flutter_test.dart';

/// Server stand-in: follow/unfollow succeed and report the new state.
class _FakeRepo extends StoreFollowRepository {
  int follows = 0;
  int unfollows = 0;

  @override
  Future<Map<String, dynamic>> followStore({required int storeId}) async {
    follows++;
    return {'store_id': storeId, 'is_followed': true, 'followers_count': 3};
  }

  @override
  Future<Map<String, dynamic>> unfollowStore({required int storeId}) async {
    unfollows++;
    return {'store_id': storeId, 'is_followed': false, 'followers_count': 2};
  }
}

// Client 2026-11-18: Follow on a store page flipped straight back to
// "Follow". A confirmed toggle notifies every listener; the home "Popular
// shops" strip (loaded before the tap) rebuilt and re-seeded its stale
// `is_followed: false`, so every further tap sent another follow.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a stale card snapshot does not undo a confirmed follow', () async {
    final repo = _FakeRepo();
    final c = StoreFollowController.withRepository(repo);

    c.seedFromStore(storeId: 6, isFollowed: false, followersCount: 2);
    await c.toggle(6);
    expect(c.stateOf(6)!.isFollowed, isTrue);

    // The home strip rebuilds on the toggle's notify with its old snapshot.
    c.seedFromStore(storeId: 6, isFollowed: false, followersCount: 2);

    expect(c.stateOf(6)!.isFollowed, isTrue,
        reason: 'The old snapshot flipped Following back to Follow.');
    expect(c.stateOf(6)!.followersCount, 3);

    // So the next tap unfollows instead of sending another follow.
    await c.toggle(6);
    expect(repo.follows, 1);
    expect(repo.unfollows, 1);
    expect(c.stateOf(6)!.isFollowed, isFalse);
  });

  test('stores the user has not touched still follow the server snapshot', () {
    final c = StoreFollowController.withRepository(_FakeRepo());

    c.seedFromStore(storeId: 3, isFollowed: false, followersCount: 1);
    c.seedFromStore(storeId: 3, isFollowed: true, followersCount: 2);

    expect(c.stateOf(3)!.isFollowed, isTrue);
    expect(c.stateOf(3)!.followersCount, 2);
  });
}
