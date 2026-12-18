import 'dart:async';

import 'package:aasyou/config/api_base_helper.dart';
import 'package:aasyou/config/api_routes.dart';
import 'package:aasyou/config/helper.dart';

import 'store_referral_link.dart';

/// Sends one shop QR funnel step: `POST store-referral/event`
/// `{ ref: "st{id}", event }`. Throws on failure.
typedef StoreReferralEventSender = Future<void> Function(
    String code, String event);

/// #266 shop QR funnel: tells the server that a store QR opened the app
/// ([appOpen]) or that this install came from a store QR ([appInstall]), so
/// the shop sees it under "My shop QR". Stats only: no login needed, nothing
/// is attributed here (that is StoreReferralService after login).
///
/// Each step is sent at most once per app session per store; failures are
/// swallowed and never retried (a lost count never matters to the customer).
class StoreReferralEvents {
  StoreReferralEvents({StoreReferralEventSender? send})
      : _send = send ?? _post;

  static const String appOpen = 'app_open';
  static const String appInstall = 'app_install';
  static const Duration sendTimeout = Duration(seconds: 15);

  final StoreReferralEventSender _send;
  final Set<String> _reported = <String>{};

  Future<void> report(StoreRef ref, String event) async {
    if (event != appOpen && event != appInstall) return;
    if (!_reported.add('$event:${ref.code}')) return;
    try {
      await _send(ref.code, event).timeout(sendTimeout);
    } catch (_) {
      // Stats only: never surface or retry.
    }
  }

  static Future<void> _post(String code, String event) async {
    final response = await AppHelpers.apiBaseHelper.postAPICall(
      ApiRoutes.storeReferralEventApi,
      {'ref': code, 'event': event},
    );
    final body = response?.data;
    if (body is! Map || body['success'] != true) {
      throw ApiException('Store referral event not recorded');
    }
  }
}
