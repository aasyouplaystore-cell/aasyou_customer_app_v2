import 'dart:async';
import 'dart:io';

import 'package:aasyou/utils/widgets/cache_manager.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';

/// Category / market icons are warmed into the cache in the background. Offline, that download fails; a bare
/// `downloadFile(url)` left the failed future unhandled and Crashlytics logged it as a FATAL crash
/// (SocketException / ClientException on .../category-*-icon.png, Dec 2026). prefetchImage must swallow it.
class _FakeCacheManager implements BaseCacheManager {
  _FakeCacheManager(this._result);

  final Future<FileInfo> Function() _result;
  final List<String> requested = [];

  @override
  Future<FileInfo> downloadFile(String url, {String? key, Map<String, String>? authHeaders, bool force = false}) {
    requested.add(url);
    return _result();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Runs [body] in a guarded zone and returns every error that escaped it uncaught.
Future<List<Object>> _uncaughtErrorsOf(void Function() body) async {
  final errors = <Object>[];
  runZonedGuarded(body, (error, _) => errors.add(error));
  // Let the failed future complete and any uncaught error reach the zone.
  await Future<void>.delayed(const Duration(milliseconds: 20));
  return errors;
}

void main() {
  test('a failed background download is not an uncaught error', () async {
    final manager = _FakeCacheManager(() => Future.error(const SocketException('Failed host lookup')));
    final errors = await _uncaughtErrorsOf(() {
      prefetchImage('https://seller.aasyou.com/storage/1/category-1-icon.png', cacheManager: manager);
    });
    expect(manager.requested, ['https://seller.aasyou.com/storage/1/category-1-icon.png']);
    expect(errors, isEmpty);
  });

  test('the harness does catch the old bare downloadFile failure', () async {
    final manager = _FakeCacheManager(() => Future.error(const SocketException('Failed host lookup')));
    final errors = await _uncaughtErrorsOf(() {
      // ignore: discarded_futures
      manager.downloadFile('https://seller.aasyou.com/storage/1/category-1-icon.png');
    });
    expect(errors, hasLength(1));
    expect(errors.single, isA<SocketException>());
  });

  test('null or empty urls are skipped', () async {
    final manager = _FakeCacheManager(() => Future.error(StateError('must not be called')));
    prefetchImage(null, cacheManager: manager);
    prefetchImage('', cacheManager: manager);
    expect(manager.requested, isEmpty);
  });
}
