import 'dart:math' as math;

import 'package:package_info_plus/package_info_plus.dart';

// #164: the version the app sends to `settings/check-version`. Before this the
// app sent the constant `AppHelpers.systemVersion` ("2.0.0"), so the server
// could never tell an old install from a new one.

/// The parts of a dotted app version: "2.0.56" -> [2, 0, 56].
/// A leading "v", build metadata ("+66") and pre-release tags ("-beta") are
/// ignored. Null when it is not a dotted number.
List<int>? parseAppVersion(String? raw) {
  if (raw == null) return null;
  var version = raw.trim();
  if (version.startsWith('v') || version.startsWith('V')) {
    version = version.substring(1);
  }
  version = version.split(RegExp(r'[+\-\s]')).first;
  if (!RegExp(r'^\d+(\.\d+)*$').hasMatch(version)) return null;
  final parts = <int>[];
  for (final part in version.split('.')) {
    final value = int.tryParse(part);
    if (value == null) return null;
    parts.add(value);
  }
  return parts;
}

/// Compares two app versions number by number ("2.0.56" > "2.0.6",
/// "2.1" == "2.1.0"): negative, zero or positive like [Comparable.compareTo].
/// Null when either side is not a dotted number.
int? compareAppVersions(String? a, String? b) {
  final left = parseAppVersion(a);
  final right = parseAppVersion(b);
  if (left == null || right == null) return null;
  final length = math.max(left.length, right.length);
  for (var i = 0; i < length; i++) {
    final x = i < left.length ? left[i] : 0;
    final y = i < right.length ? right[i] : 0;
    if (x != y) return x < y ? -1 : 1;
  }
  return 0;
}

/// A force update from the server is only honoured while the installed version
/// is really below the minimum the server names. An empty or unreadable
/// minimum leaves the server's word as it is. Never locks out an install that
/// is already new enough.
bool forceUpdateApplies({required String installed, String? minSupported}) {
  final min = (minSupported ?? '').trim();
  if (min.isEmpty) return true;
  final cmp = compareAppVersions(installed, min);
  return cmp == null || cmp < 0;
}

/// The installed app's version name, e.g. "2.0.41" (pubspec `version` before
/// the "+build"). Null when the platform cannot tell.
class InstalledAppVersion {
  InstalledAppVersion._();

  static Future<String?> read() async {
    try {
      final info = await PackageInfo.fromPlatform();
      final version = info.version.trim();
      return version.isEmpty ? null : version;
    } catch (_) {
      return null;
    }
  }
}
