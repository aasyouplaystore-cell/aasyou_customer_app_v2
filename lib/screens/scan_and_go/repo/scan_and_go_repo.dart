import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

import '../../../config/api_base_helper.dart';
import '../../../config/api_routes.dart';
import '../../../config/app_locales.dart';
import '../../../config/helper.dart';
import '../../../services/location/header_location.dart';
import '../../near_by_stores/model/near_by_store_model.dart';
import '../model/shop_code.dart';

/// Why a shop code could not be opened.
enum ShopLookupFailure { notFound, offline }

/// Result of [ScanAndGoRepo.lookup]: the store, or why not.
class ShopLookup {
  const ShopLookup.found(StoreData this.store) : failure = null;
  const ShopLookup.failed(ShopLookupFailure this.failure) : store = null;

  final StoreData? store;
  final ShopLookupFailure? failure;
}

/// Read-only lookups for Scan & Go: the store page's own `GET stores/{slug}` and, for a shop code that
/// carries only the store's number (`AY1023`), `GET stores/by-code/AY{id}` (same body), both with the
/// header location when one is chosen.
class ScanAndGoRepo {
  const ScanAndGoRepo();

  Future<ShopLookup> lookup(String slug) => _fetch('${ApiRoutes.storeDetailApi}${Uri.encodeComponent(slug)}');

  /// The store with this id, by its shop code `AY{id}`.
  Future<ShopLookup> lookupById(int storeId) =>
      _fetch('${ApiRoutes.storeByCodeApi}${Uri.encodeComponent(ShopCode.shopCodeFor(storeId))}');

  Future<ShopLookup> _fetch(String url) async {
    try {
      final location = HeaderLocation.current();
      final response = await AppHelpers.apiBaseHelper.getAPICall(
        url,
        location == null ? <String, dynamic>{} : Map<String, dynamic>.from(HeaderLocation.queryOf(location)),
      );
      final body = response?.data;
      if (body is Map && body['success'] == true && body['data'] is Map) {
        final store = StoreData.fromJson(Map<String, dynamic>.from(body['data'] as Map));
        if ((store.slug ?? '').isNotEmpty) return ShopLookup.found(store);
      }
      return const ShopLookup.failed(ShopLookupFailure.notFound);
    } on ApiException catch (e) {
      final offline = e.errorMessage == AppLocales.current.noInternetConnection ||
          e.errorMessage == AppLocales.current.cmnServerNotResponding ||
          e.errorMessage.startsWith(AppLocales.current.somethingWentWrong);
      return ShopLookup.failed(offline ? ShopLookupFailure.offline : ShopLookupFailure.notFound);
    } catch (_) {
      return const ShopLookup.failed(ShopLookupFailure.notFound);
    }
  }
}

/// The local scan history (this device only), in a small Hive box as one JSON list.
class ScanHistoryStore {
  ScanHistoryStore._();

  static const String boxName = 'scanAndGoHistoryBox';
  static const String _key = 'entries';

  static Future<Box<dynamic>> _box() => Hive.openBox<dynamic>(boxName);

  static Future<List<ScanHistoryEntry>> load() async {
    try {
      final raw = (await _box()).get(_key);
      if (raw is! String || raw.isEmpty) return const [];
      final list = jsonDecode(raw);
      if (list is! List) return const [];
      return list.map(ScanHistoryEntry.fromJson).whereType<ScanHistoryEntry>().toList();
    } catch (_) {
      return const [];
    }
  }

  /// Puts [store] on top of the history.
  static Future<void> add(StoreData store) async {
    final slug = store.slug ?? '';
    if (slug.isEmpty) return;
    try {
      final entry = ScanHistoryEntry(
        slug: slug,
        name: store.name ?? slug,
        logo: store.logo,
        scannedAt: DateTime.now(),
      );
      final next = addToScanHistory(await load(), entry);
      await (await _box()).put(_key, jsonEncode([for (final e in next) e.toJson()]));
    } catch (_) {
      // History is a convenience: a failed write never blocks opening the shop.
    }
  }

  static Future<void> clear() async {
    try {
      await (await _box()).delete(_key);
    } catch (_) {}
  }
}
