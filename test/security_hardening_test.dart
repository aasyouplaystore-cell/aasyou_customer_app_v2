import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:aasyou/l10n/app_localizations_en.dart';
import 'package:aasyou/utils/widgets/product_indicator.dart';

/// Phase 3 "invisible" hardening (audit/FIXLOG.md). Config and source checks
/// so the fixes are not silently reverted.
void main() {
  String read(String path) => File(path).readAsStringSync();

  group('customer-app-02: token box excluded from Android backup', () {
    test('manifest points at both backup rule files', () {
      final manifest = read('android/app/src/main/AndroidManifest.xml');
      expect(manifest, contains('android:fullBackupContent="@xml/backup_rules"'));
      expect(manifest,
          contains('android:dataExtractionRules="@xml/data_extraction_rules"'));
    });

    test('rules exclude the Hive user box (cloud backup + device transfer)', () {
      final legacy = read('android/app/src/main/res/xml/backup_rules.xml');
      expect(legacy, contains('path="app_flutter/userdatabox.hive"'));

      final modern =
          read('android/app/src/main/res/xml/data_extraction_rules.xml');
      expect(
          RegExp('app_flutter/userdatabox\\.hive').allMatches(modern).length, 2);
      expect(modern, contains('<cloud-backup>'));
      expect(modern, contains('<device-transfer>'));
    });
  });

  group('customer-app-11: no tokens / PII in developer logs', () {
    test('API helper does not log response bodies', () {
      final src = read('lib/config/api_base_helper.dart');
      expect(src.contains(RegExp(r'log\([^;]*response\.data')), isFalse);
    });

    test('auth code does not log ID tokens, auth codes or phone numbers', () {
      final bloc = read('lib/screens/auth/bloc/auth/auth_bloc.dart');
      final repo = read('lib/screens/auth/repo/auth_repo.dart');
      expect(bloc.contains(RegExp(r'log\([^;]*Token: \$token')), isFalse);
      expect(bloc.contains(RegExp(r'log\([^;]*\$fullNumber')), isFalse);
      expect(bloc.contains(RegExp(r'log\([^;]*\$firebaseUserToken')), isFalse);
      expect(repo.contains('Apple ID TOKEN'), isFalse);
      expect(repo.contains('Apple Auth Code'), isFalse);
    });

    test('FCM token is not logged', () {
      final src = read('lib/config/notification_service.dart');
      expect(src.contains(RegExp(r'log\([^;]*\$fcmToken')), isFalse);
      expect(src.contains(RegExp(r'log\([^;]*\$newToken')), isFalse);
    });

    // audit/CROSS-REVIEW.md #1: names, verification IDs, payment URLs and
    // notification payloads stay out of the logs too.
    test('no name, verification ID, payment URL or payload is logged', () {
      final bloc = read('lib/screens/auth/bloc/auth/auth_bloc.dart');
      expect(bloc.contains(RegExp(r"log\([^;]*\['name'\]")), isFalse);
      expect(bloc.contains(RegExp(r'log\([^;]*[vV]erificationId')), isFalse);

      final webview =
          read('lib/screens/payment_options/widgets/webview_payment.dart');
      expect(webview.contains(RegExp(r'log\([^;]*\burl\b')), isFalse);

      for (final path in [
        'lib/config/notification_service.dart',
        'lib/screens/dashboard/view/dashboard.dart',
      ]) {
        final src = read(path);
        expect(src.contains(RegExp(r'log\([^;]*\.payload')), isFalse,
            reason: path);
        // jsonDecode's FormatException message quotes the payload.
        expect(src.contains(RegExp(r"log\('Error parsing notification payload: \$e'")),
            isFalse,
            reason: path);
      }

      final mobile = read(
          'lib/screens/mobile_verification/view/mobile_verification_page.dart');
      expect(mobile.contains('Hello Hello'), isFalse);
    });
  });

  group('customer-app-12 / 13: iOS link handling', () {
    test('Flutter engine deep linking is off on iOS (matches Android)', () {
      final plist = read('ios/Runner/Info.plist');
      expect(
          RegExp(r'<key>FlutterDeepLinkingEnabled</key>\s*<false/>')
              .hasMatch(plist),
          isTrue);
    });

    test('no third-party associated domain', () {
      final entitlements = read('ios/Runner/Runner.entitlements');
      expect(entitlements.contains('hypermart.eshopweb.store'), isFalse);
    });
  });

  group('customer-app-08: veg / non-veg marker has a text alternative', () {
    final l10n = AppLocalizationsEn();

    test('both API spellings of non-veg get the non-veg label', () {
      expect(productIndicatorSemanticLabel('veg', l10n), l10n.a11yVeg);
      expect(productIndicatorSemanticLabel('non_veg', l10n), l10n.a11yNonVeg);
      expect(productIndicatorSemanticLabel('non-veg', l10n), l10n.a11yNonVeg);
    });

    test('unknown values announce nothing', () {
      expect(productIndicatorSemanticLabel('egg', l10n), isNull);
      expect(productIndicatorSemanticLabel('veg', null), isNull);
    });
  });
}
