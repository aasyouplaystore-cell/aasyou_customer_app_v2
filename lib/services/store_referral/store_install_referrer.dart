import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:play_install_referrer/play_install_referrer.dart';

import 'store_referral_link.dart';
import 'store_referral_prefs.dart';

/// Returns the raw Play install referrer string, or null.
typedef InstallReferrerReader = Future<String?> Function();

/// Reads the Google Play Install Referrer once per install to find a store QR
/// referral (`aasyou_ref=st{id}&store={slug}`) for a customer who did not have
/// the app when they scanned the code.
///
/// Android only (iOS has no install referrer: no-op). Never throws and never
/// waits longer than [timeout]: the Play service can hang, and the app start
/// must not.
class StoreInstallReferrer {
  StoreInstallReferrer({
    StoreReferralPrefs? prefs,
    InstallReferrerReader? reader,
    this.timeout = const Duration(seconds: 5),
  })  : _prefs = prefs ?? HiveStoreReferralPrefs(),
        _reader = reader ?? readPlayInstallReferrer;

  final StoreReferralPrefs _prefs;
  final InstallReferrerReader _reader;
  final Duration timeout;

  /// The store referral this install came from, the first time it is asked
  /// on this install; null afterwards and for every other install.
  Future<StoreReferrerTarget?> readOnce() async {
    try {
      if (await _prefs.isInstallReferrerChecked()) return null;
      // Marked before reading: a plugin that crashes or hangs must not be
      // retried on every launch.
      await _prefs.markInstallReferrerChecked();
      final raw = await _reader().timeout(timeout);
      return StoreReferralLink.parseInstallReferrer(raw);
    } catch (_) {
      return null;
    }
  }

  /// Play Install Referrer via the `play_install_referrer` plugin; null on
  /// anything but Android.
  static Future<String?> readPlayInstallReferrer() async {
    if (kIsWeb || !Platform.isAndroid) return null;
    final details = await PlayInstallReferrer.installReferrer;
    return details.installReferrer;
  }
}
