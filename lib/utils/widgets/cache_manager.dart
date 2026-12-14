import 'package:flutter_cache_manager/flutter_cache_manager.dart';

final customCacheManager = CacheManager(
  Config(
    'categoryImagesCacheKey',
    stalePeriod: const Duration(days: 30),
    maxNrOfCacheObjects: 200,
    repo: JsonCacheInfoRepository(databaseName: 'categoryCache'),
  ),
);

/// Warms [customCacheManager] (or [cacheManager]) with [url] in the background, without waiting.
///
/// A failed download (no network, DNS, server down) is dropped on purpose: the widget that shows the image
/// fetches it again and shows its own error placeholder. A bare `downloadFile(url)` left that failed future
/// unhandled, it reached the zone handler in main.dart and Crashlytics logged every offline category icon
/// as a FATAL crash (SocketException / ClientException on .../category-*-icon.png).
void prefetchImage(String? url, {BaseCacheManager? cacheManager}) {
  if (url == null || url.isEmpty) return;
  (cacheManager ?? customCacheManager).downloadFile(url).ignore();
}
