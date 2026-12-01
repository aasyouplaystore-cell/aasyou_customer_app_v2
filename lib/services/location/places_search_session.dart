import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

/// One address search against Google Places API (New), billed the cheap way.
///
/// * Session token: every Autocomplete (New) request of one search sends the
///   same `sessionToken` (a UUID v4); the Place Details call that ends the
///   search sends it too, and the next search gets a new one. Google then
///   bills the search as one session instead of one charge per request.
/// * Debounce: typing only fires a request once the user pauses for
///   [debounce], not on every keystroke.
/// * Out-of-order replies: only the latest request's reply is applied.
///
/// Usage from a search field:
///   onChanged: (q) {
///     if (q.trim().length < PlacesSearchSession.minChars) {
///       session.cancel(); /* clear suggestions */ return;
///     }
///     session.debounced(() => fetch(q));
///   }
///   fetch: final ticket = session.startRequest();
///          body['sessionToken'] = session.autocompleteToken;
///          ... if (!session.isCurrent(ticket)) return; // stale reply
///   pick:  session.cancel();
///          params['sessionToken'] = session.takeDetailsToken();
class PlacesSearchSession {
  PlacesSearchSession({
    this.debounce = defaultDebounce,
    String Function()? newToken,
  }) : _newToken = newToken ?? uuidV4;

  static const Duration defaultDebounce = Duration(milliseconds: 350);

  /// Shortest query worth a request.
  static const int minChars = 3;

  final Duration debounce;
  final String Function() _newToken;

  String? _token;
  Timer? _timer;
  int _generation = 0;

  /// Token for an autocomplete request: the current session's, or a new
  /// session's when none is open.
  String get autocompleteToken => _token ??= _newToken();

  /// Token for the Place Details call that ends the session, or null when no
  /// autocomplete request was sent in it. The session closes: the next
  /// autocomplete request starts a new one.
  String? takeDetailsToken() {
    final token = _token;
    _token = null;
    return token;
  }

  /// Runs [search] once typing has paused for [debounce]. A newer call
  /// replaces a search that has not run yet.
  void debounced(VoidCallback search) {
    _timer?.cancel();
    _timer = Timer(debounce, search);
  }

  /// Drops a search that has not run yet and makes replies still in flight
  /// stale (field cleared, query too short, a suggestion picked).
  void cancel() {
    _timer?.cancel();
    _timer = null;
    _generation++;
  }

  /// Marks a request as sent; earlier replies become stale.
  int startRequest() => ++_generation;

  /// True while [ticket] is the latest request and nothing cancelled it.
  bool isCurrent(int ticket) => ticket == _generation;

  @visibleForTesting
  bool get hasPendingSearch => _timer?.isActive ?? false;

  void dispose() {
    _timer?.cancel();
    _timer = null;
  }

  /// Random (version 4) UUID, the token format Google recommends.
  static String uuidV4([Random? random]) {
    final Random rng = random ?? _secureRandom();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40; // version 4
    bytes[8] = (bytes[8] & 0x3f) | 0x80; // RFC 4122 variant
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }

  static Random _secureRandom() {
    try {
      return Random.secure();
    } catch (_) {
      return Random();
    }
  }
}
