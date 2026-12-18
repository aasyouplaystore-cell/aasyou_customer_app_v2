import 'dart:convert';

import 'package:hive/hive.dart';

/// A store referral waiting for the customer to log in (or for a retry after
/// a failed send).
class PendingStoreRef {
  const PendingStoreRef({
    required this.code,
    required this.savedAt,
    this.attempts = 0,
  });

  /// Canonical `st{id}` code.
  final String code;

  /// When the link was opened; old ones expire (see StoreReferralService).
  final DateTime savedAt;

  /// Sends already tried and failed.
  final int attempts;

  PendingStoreRef withAttempts(int value) =>
      PendingStoreRef(code: code, savedAt: savedAt, attempts: value);

  Map<String, Object> toJson() => {
        'ref': code,
        'saved_at': savedAt.millisecondsSinceEpoch,
        'attempts': attempts,
      };

  /// Null for anything that is not a value this class wrote.
  static PendingStoreRef? fromJson(Object? json) {
    if (json is! Map) return null;
    final code = json['ref'];
    final savedAt = json['saved_at'];
    final attempts = json['attempts'];
    if (code is! String || savedAt is! int) return null;
    return PendingStoreRef(
      code: code,
      savedAt: DateTime.fromMillisecondsSinceEpoch(savedAt),
      attempts: attempts is int ? attempts : 0,
    );
  }
}

/// Device storage for the store referral flow. Every method swallows its own
/// errors: a broken box must never stop the app or the store page.
abstract class StoreReferralPrefs {
  Future<PendingStoreRef?> readPending();
  Future<void> writePending(PendingStoreRef value);
  Future<void> clearPending();

  /// True once the Play install referrer has been read on this install.
  Future<bool> isInstallReferrerChecked();
  Future<void> markInstallReferrerChecked();

  /// Install referrer reads tried so far that did not answer (#266).
  Future<int> installReferrerAttempts();
  Future<void> setInstallReferrerAttempts(int value);
}

/// Backed by the `AppPrefsBox` Hive box the app already uses for simple
/// device flags (opened at start-up by Global.initializePrefs).
class HiveStoreReferralPrefs implements StoreReferralPrefs {
  HiveStoreReferralPrefs({this.boxName = 'AppPrefsBox'});

  final String boxName;

  static const String _pendingKey = 'pendingStoreReferral';
  static const String _installReferrerCheckedKey =
      'storeInstallReferrerChecked';
  static const String _installReferrerAttemptsKey =
      'storeInstallReferrerAttempts';

  Future<Box> _box() => Hive.openBox(boxName);

  @override
  Future<PendingStoreRef?> readPending() async {
    try {
      final raw = (await _box()).get(_pendingKey);
      if (raw is! String) return null;
      return PendingStoreRef.fromJson(jsonDecode(raw));
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> writePending(PendingStoreRef value) async {
    try {
      await (await _box()).put(_pendingKey, jsonEncode(value.toJson()));
    } catch (_) {}
  }

  @override
  Future<void> clearPending() async {
    try {
      await (await _box()).delete(_pendingKey);
    } catch (_) {}
  }

  @override
  Future<bool> isInstallReferrerChecked() async {
    try {
      return (await _box()).get(_installReferrerCheckedKey) == true;
    } catch (_) {
      // Unknown: treat as checked so a broken box never re-reads forever.
      return true;
    }
  }

  @override
  Future<void> markInstallReferrerChecked() async {
    try {
      await (await _box()).put(_installReferrerCheckedKey, true);
    } catch (_) {}
  }

  @override
  Future<int> installReferrerAttempts() async {
    try {
      final value = (await _box()).get(_installReferrerAttemptsKey);
      return value is int && value >= 0 ? value : 0;
    } catch (_) {
      // Unknown: treat as used up so a broken box never re-reads forever.
      return StoreInstallReferrerLimits.maxReadAttempts;
    }
  }

  @override
  Future<void> setInstallReferrerAttempts(int value) async {
    try {
      await (await _box()).put(_installReferrerAttemptsKey, value);
    } catch (_) {}
  }
}

/// Shared with StoreInstallReferrer without importing the plugin here.
class StoreInstallReferrerLimits {
  StoreInstallReferrerLimits._();

  static const int maxReadAttempts = 3;
}
