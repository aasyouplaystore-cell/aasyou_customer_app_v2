import 'package:aasyou/config/api_base_helper.dart';
import 'package:aasyou/config/api_routes.dart';
import 'package:aasyou/config/helper.dart';

import '../model/khata_models.dart';

/// Mera Khata API (read-only).
class KhataRepository {
  Future<KhataSummary> fetchSummary() async {
    final data = await _get(ApiRoutes.khataApi);
    return KhataSummary.fromJson(data);
  }

  Future<KhataPassbook> fetchPassbook(int accountId) async {
    final data = await _get('${ApiRoutes.khataApi}/$accountId');
    return KhataPassbook.fromJson(data);
  }

  Future<Map<String, dynamic>> _get(String url) async {
    final response = await AppHelpers.apiBaseHelper.getAPICall(
      url,
      {},
      isUserApi: true,
    );
    final body = response.data;
    if (response.statusCode == 200 &&
        body is Map &&
        body['success'] == true &&
        body['data'] is Map) {
      return Map<String, dynamic>.from(body['data'] as Map);
    }
    throw ApiException(
      body is Map ? (body['message']?.toString() ?? '') : '',
    );
  }
}
