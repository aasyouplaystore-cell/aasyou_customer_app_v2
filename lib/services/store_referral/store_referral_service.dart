import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../config/global.dart';
import '../../screens/store_follow/bloc/store_follow_bloc.dart';
import 'store_referral_link.dart';
import 'store_referral_prefs.dart';
import 'store_referral_repository.dart';

typedef StoreReferralSender = Future<StoreReferralResult> Function(String code);

/// Store QR referral for the customer app (G3).
///
/// * A store link with `?ref=st{id}` (or the Play install referrer) calls
///   [capture]. Logged in: the referral is sent right away, once per app
///   session. Logged out: it is kept on the device as the pending referral.
/// * When the customer logs in or signs up (any method: every one stores the
///   session through Global.setUserData) the pending referral is sent and
///   then cleared. A send that fails stays pending and is retried on the next
///   login / app start, at most [maxAttempts] times and for [pendingTtl].
/// * The first referral wins on the device, matching the server, which never
///   overwrites a customer's referring store.
///
/// Nothing here throws or blocks: failures are swallowed and never logged
/// (refs are tied to the customer).
class StoreReferralService {
  StoreReferralService({
    StoreReferralPrefs? prefs,
    StoreReferralSender? send,
    bool Function()? isLoggedIn,
    Listenable? sessionChanges,
    DateTime Function()? clock,
    void Function(StoreReferralResult result)? onReferred,
  })  : _prefs = prefs ?? HiveStoreReferralPrefs(),
        _send = send ?? StoreReferralRepository().submit,
        _isLoggedIn = isLoggedIn ?? _hasSession,
        _sessionChanges = sessionChanges ?? Global.userDataNotifier,
        _clock = clock ?? DateTime.now,
        _onReferred = onReferred ?? _showFollowed;

  static const int maxAttempts = 3;
  static const Duration pendingTtl = Duration(days: 30);
  static const Duration sendTimeout = Duration(seconds: 15);

  final StoreReferralPrefs _prefs;
  final StoreReferralSender _send;
  final bool Function() _isLoggedIn;
  final Listenable _sessionChanges;
  final DateTime Function() _clock;
  final void Function(StoreReferralResult result) _onReferred;

  /// Codes the server accepted during this app session.
  final Set<String> _sent = <String>{};
  Future<void>? _flushing;
  bool _started = false;

  static bool _hasSession() => (Global.token ?? '').isNotEmpty;

  static void _showFollowed(StoreReferralResult result) {
    final id = result.storeId;
    if (result.followed && id != null) {
      StoreFollowController.instance.markFollowedByServer(id);
    }
  }

  /// Starts watching for logins and sends anything left pending from an
  /// earlier run. Safe to call more than once.
  void start() {
    if (_started) return;
    _started = true;
    _sessionChanges.addListener(_onSessionChanged);
    unawaited(flushPending());
  }

  @visibleForTesting
  void stop() {
    if (!_started) return;
    _started = false;
    _sessionChanges.removeListener(_onSessionChanged);
  }

  void _onSessionChanged() {
    if (_isLoggedIn()) unawaited(flushPending());
  }

  /// A store link or install referrer carried [ref].
  Future<void> capture(StoreRef ref) async {
    try {
      final code = ref.code;
      if (_isLoggedIn()) {
        if (_sent.contains(code)) return;
        if (!await _trySend(code)) {
          await _keepPending(code, attempts: 1);
        }
        return;
      }
      await _keepPending(code);
    } catch (_) {
      // Never let a referral break the link that carried it.
    }
  }

  Future<void> _keepPending(String code, {int attempts = 0}) async {
    final existing = await _prefs.readPending();
    if (existing != null && _isUsable(existing)) return; // first touch wins
    await _prefs.writePending(
      PendingStoreRef(code: code, savedAt: _clock(), attempts: attempts),
    );
  }

  bool _isUsable(PendingStoreRef pending) =>
      pending.attempts < maxAttempts &&
      _clock().difference(pending.savedAt) <= pendingTtl &&
      StoreRef.tryParse(pending.code) != null;

  /// Sends the pending referral if the customer is logged in. Concurrent
  /// calls share one run.
  Future<void> flushPending() {
    return _flushing ??= _flush().whenComplete(() => _flushing = null);
  }

  Future<void> _flush() async {
    try {
      if (!_isLoggedIn()) return;
      final pending = await _prefs.readPending();
      if (pending == null) return;
      if (!_isUsable(pending)) {
        await _prefs.clearPending();
        return;
      }
      final code = StoreRef.tryParse(pending.code)!.code;
      if (_sent.contains(code) || await _trySend(code)) {
        await _prefs.clearPending();
        return;
      }
      final attempts = pending.attempts + 1;
      if (attempts >= maxAttempts) {
        await _prefs.clearPending();
      } else {
        await _prefs.writePending(pending.withAttempts(attempts));
      }
    } catch (_) {
      // Kept for the next login / start.
    }
  }

  Future<bool> _trySend(String code) async {
    try {
      final result = await _send(code).timeout(sendTimeout);
      _sent.add(code);
      try {
        _onReferred(result);
      } catch (_) {}
      return true;
    } catch (_) {
      return false;
    }
  }
}
