import 'dart:io';

import 'package:url_launcher/url_launcher.dart';

/// Android applicationId (android/app/build.gradle).
const String kAndroidPackageId = 'com.aasyou.user';

/// Opens one store address; true when something handled it.
typedef StoreUrlLauncher = Future<bool> Function(Uri uri);

/// The Play Store id in a store link (`...details?id=com.aasyou.user`), else
/// [fallback].
String playStorePackageFrom(String url, {String fallback = kAndroidPackageId}) {
  final uri = Uri.tryParse(url.trim());
  if (uri == null) return fallback;
  final isStoreLink = uri.host == 'play.google.com' || uri.scheme == 'market';
  final id = uri.queryParameters['id']?.trim() ?? '';
  return isStoreLink && id.isNotEmpty ? id : fallback;
}

/// Where the Update button goes, in order (#164). Android: the Play Store app
/// (`market://`), then the store link from the server, then the app's Play
/// Store page in a browser. iOS: the store link.
List<Uri> storeLaunchUris(
  String url, {
  required bool isAndroid,
  String androidPackage = kAndroidPackageId,
}) {
  final trimmed = url.trim();
  final parsed = trimmed.isEmpty ? null : Uri.tryParse(trimmed);
  final link = parsed != null && parsed.hasScheme ? parsed : null;
  if (!isAndroid) return [if (link != null) link];

  final package = playStorePackageFrom(trimmed, fallback: androidPackage);
  final seen = <String>{};
  return [
    Uri.parse('market://details?id=$package'),
    if (link != null) link,
    Uri.parse('https://play.google.com/store/apps/details?id=$package'),
  ].where((uri) => seen.add(uri.toString())).toList();
}

Future<bool> _launchExternally(Uri uri) =>
    launchUrl(uri, mode: LaunchMode.externalApplication);

/// Opens the store for an update; true when one of [storeLaunchUris] opened.
///
/// Calls [launchUrl] directly: `canLaunchUrl` answers false for https on
/// Android 11+ without a `<queries>` entry, which left the old Update button
/// doing nothing.
Future<bool> openAppStore(
  String url, {
  bool? isAndroid,
  StoreUrlLauncher? launcher,
}) async {
  final android = isAndroid ?? Platform.isAndroid;
  final launch = launcher ?? _launchExternally;
  for (final uri in storeLaunchUris(url, isAndroid: android)) {
    try {
      if (await launch(uri)) return true;
    } catch (_) {
      // No handler for this one (e.g. no Play Store): try the next.
    }
  }
  return false;
}
