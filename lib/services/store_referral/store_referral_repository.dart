import 'package:aasyou/config/api_base_helper.dart';
import 'package:aasyou/config/api_routes.dart';
import 'package:aasyou/config/helper.dart';

/// Server answer to `POST user/store-referral`:
/// `{ success, data: { store_id, store_slug, followed, attributed } }`.
class StoreReferralResult {
  const StoreReferralResult({
    this.storeId,
    this.storeSlug,
    this.followed = false,
    this.attributed = false,
  });

  final int? storeId;
  final String? storeSlug;

  /// The customer now follows the store (the endpoint follows it too).
  final bool followed;

  /// This call recorded the referral (false when one was already on file:
  /// the server keeps the first store only).
  final bool attributed;

  /// Null unless the body is a successful response.
  static StoreReferralResult? fromResponse(Object? body) {
    if (body is! Map || body['success'] != true) return null;
    final data = body['data'];
    if (data is! Map) return const StoreReferralResult();
    final id = data['store_id'];
    final slug = data['store_slug'];
    return StoreReferralResult(
      storeId: id is int ? id : int.tryParse('${id ?? ''}'),
      storeSlug: slug is String && slug.isNotEmpty ? slug : null,
      followed: data['followed'] == true,
      attributed: data['attributed'] == true,
    );
  }
}

/// Sends a store referral for the logged-in customer. The bearer token comes
/// from the shared ApiBaseHelper headers; identity is the server's call.
class StoreReferralRepository {
  /// Throws on any failure (network, 4xx/5xx, `success: false`).
  Future<StoreReferralResult> submit(String code) async {
    final response = await AppHelpers.apiBaseHelper.postAPICall(
      ApiRoutes.storeReferralApi,
      {'ref': code},
    );
    final result = StoreReferralResult.fromResponse(response?.data);
    if (result == null) {
      throw ApiException('Store referral not accepted');
    }
    return result;
  }
}
