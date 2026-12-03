import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:aasyou/config/api_routes.dart';
import 'package:aasyou/config/helper.dart';
import '../app_version.dart';
import '../model/app_version_model.dart';
import '../model/update_config.dart';
import 'package:aasyou/config/app_locales.dart';

/// GETs the version-check endpoint with the given query; returns the decoded body.
typedef VersionCheckFetcher = Future<Map<String, dynamic>> Function(
    String url, Map<String, dynamic> query);

/// The update check could not be answered (no version, network, server error).
/// The bloc fails open on it at launch.
class AppUpdateCheckException implements Exception {
  final String reason;
  const AppUpdateCheckException(this.reason);

  @override
  String toString() => 'AppUpdateCheckException: $reason';
}

class AppVersionRepository {
  final VersionCheckFetcher _fetch;
  final Future<String?> Function() _installedVersion;
  final bool? _isAndroid;

  AppVersionRepository({
    VersionCheckFetcher? fetch,
    Future<String?> Function()? installedVersion,
    bool? isAndroid,
  })  : _fetch = fetch ?? _fetchFromApi,
        _installedVersion = installedVersion ?? InstalledAppVersion.read,
        _isAndroid = isAndroid;

  static Future<Map<String, dynamic>> _fetchFromApi(
      String url, Map<String, dynamic> query) async {
    final response = await AppHelpers.apiBaseHelper.getAPICall(url, query);
    if (response.statusCode != 200) {
      throw AppUpdateCheckException('HTTP ${response.statusCode}');
    }
    final data = response.data;
    if (data is String) return jsonDecode(data) as Map<String, dynamic>;
    return Map<String, dynamic>.from(data as Map);
  }

  /// Throws [AppUpdateCheckException] (or the transport error) when there is
  /// no answer; returns "up to date" only when the server says so.
  Future<UpdateConfig> fetchUpdateConfig() async {
    // #164: the REAL installed version, not the old "2.0.0" constant.
    final installed = await _installedVersion();
    if (installed == null || installed.isEmpty) {
      throw const AppUpdateCheckException('installed version unknown');
    }
    final platform = (_isAndroid ?? Platform.isAndroid) ? 'android' : 'ios';

    final jsonResponse = await _fetch(ApiRoutes.versionCheckApi, {
      'platform': platform,
      'current_version': installed,
      'app': 'customer',
    });

    // The server's failure envelope carries `data: []`.
    if (jsonResponse['success'] == false) {
      throw AppUpdateCheckException(
          'server said no: ${jsonResponse['message'] ?? ''}');
    }
    final data = jsonResponse['data'];
    if (data != null && data is! Map) {
      throw const AppUpdateCheckException('unexpected answer');
    }

    final model = AppVersionModel.fromJson(jsonResponse).data;
    if (model != null) {
      log('[AppVersionRepo] installed: $installed, '
          'update_available: ${model.updateAvailable}, '
          'update_type: ${model.updateType}, '
          'min_supported: ${model.minSupportedVersion}, '
          'latest: ${model.latestVersion}');

      if (model.updateAvailable == true) {
        var isForce = model.updateType == 'force' ||
            model.updateType == 'force_update';
        if (isForce &&
            !forceUpdateApplies(
                installed: installed,
                minSupported: model.minSupportedVersion)) {
          // Already at or above the server's own minimum: never block.
          isForce = false;
          final vsLatest =
              compareAppVersions(installed, model.latestVersion);
          if (vsLatest != null && vsLatest >= 0) return _upToDate();
        }
        return UpdateConfig(
          status: isForce ? UpdateStatus.forceUpdate : UpdateStatus.optionalUpdate,
          title: isForce
              ? AppLocales.current.cmnUpdateRequired
              : AppLocales.current.updateAvailable,
          message: model.message?.isNotEmpty == true
              ? model.message!
              : isForce
                  ? AppLocales.current.cmnUpdateRequiredMessage
                  : AppLocales.current.cmnUpdateAvailableMessage,
          iosStoreUrl: model.updateUrl ?? '',
          androidStoreUrl: model.updateUrl ?? '',
          updateAvailable: true,
          updateType: model.updateType ?? '',
          minSupportedVersion: model.minSupportedVersion ?? '',
          latestVersion: model.latestVersion,
        );
      }
    }
    return _upToDate();
  }

  static UpdateConfig _upToDate() => const UpdateConfig(
    status: UpdateStatus.upToDate,
    title: '',
    message: '',
    iosStoreUrl: '',
    androidStoreUrl: '',
  );
}
