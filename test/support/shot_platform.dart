// Platform-channel answers for the screenshot harness: the plugins the customer app touches while its pages
// build (Firebase, notifications, deep links, connectivity, location, SMS autofill, url_launcher ...) get
// harmless canned replies instead of MissingPluginException. `flutter test` registers no plugin
// implementations, so every plugin here talks over its MethodChannel / EventChannel.
//
// Call [installShotPlatformMocks] from setUpAll, then `await Firebase.initializeApp()`.
// ignore_for_file: depend_on_referenced_packages
import 'dart:io';

import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

/// Jaipur (C-Scheme), where every shot "is".
const double kShotLatitude = 26.9124;
const double kShotLongitude = 75.7873;

TestDefaultBinaryMessenger get _messenger =>
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

void _method(String channel, Object? Function(MethodCall call) answer) {
  _messenger.setMockMethodCallHandler(MethodChannel(channel), (call) async => answer(call));
}

/// An event channel whose stream emits [events] once on listen and stays open.
void _events(String channel, [List<Object?> events = const []]) {
  _messenger.setMockStreamHandler(
    EventChannel(channel),
    MockStreamHandler.inline(onListen: (arguments, sink) {
      for (final e in events) {
        sink.success(e);
      }
    }),
  );
}

/// Installs every mock. [tempDir] answers path_provider (documents, support, temp, cache).
void installShotPlatformMocks(Directory tempDir) {
  setupFirebaseCoreMocks();
  _method('plugins.flutter.io/firebase_messaging', (call) => switch (call.method) {
        'Messaging#getToken' => {'token': 'shot-fcm-token'},
        'Messaging#requestPermission' || 'Messaging#getNotificationSettings' => {
            'authorizationStatus': 1,
          },
        _ => null,
      });
  _method('plugins.flutter.io/firebase_messaging_background', (_) => null);
  _method('plugins.flutter.io/firebase_crashlytics', (_) => null);

  // Dashboard initialises local notifications; give it the Android implementation (the test default
  // target platform) and a channel that accepts everything.
  AndroidFlutterLocalNotificationsPlugin.registerWith();
  _method('dexterous.com/flutter/local_notifications', (call) => switch (call.method) {
        'initialize' => true,
        'getNotificationAppLaunchDetails' => null,
        _ => null,
      });

  // Online, without a real probe: ConnectivityService then GETs generate_204, which the fake HTTP
  // backend answers.
  _method('dev.fluttercommunity.plus/connectivity', (_) => <String>['wifi']);
  _events('dev.fluttercommunity.plus/connectivity_status', [
    <String>['wifi'],
  ]);

  _method('com.llfbandit.app_links/messages', (_) => null);
  _events('com.llfbandit.app_links/events');
  _method('com.chunkytofustudios.play_install_referrer', (_) => null);
  _method('sms_autofill', (_) => null);
  _method('tc_method_channel', (_) => false); // Truecaller: not installed
  _events('tc_event_channel');
  _method('plugins.flutter.io/url_launcher', (_) => false);
  _method('dev.fluttercommunity.plus/share', (_) => null);
  _method('plugin.csdcorp.com/speech_to_text', (call) => switch (call.method) {
        'has_permission' || 'initialize' => false,
        _ => null,
      });

  _method('flutter.baseflow.com/geolocator', (call) => switch (call.method) {
        'isLocationServiceEnabled' => true,
        'checkPermission' || 'requestPermission' => 2, // whileInUse
        'getCurrentPosition' || 'getLastKnownPosition' => {
            'latitude': kShotLatitude,
            'longitude': kShotLongitude,
            'timestamp': DateTime(2026, 12, 2, 10).millisecondsSinceEpoch,
            'accuracy': 12.0,
            'altitude': 431.0,
            'altitude_accuracy': 3.0,
            'heading': 0.0,
            'heading_accuracy': 0.0,
            'speed': 0.0,
            'speed_accuracy': 0.0,
            'is_mocked': false,
          },
        _ => null,
      });
  _events('flutter.baseflow.com/geolocator_updates');
  _events('flutter.baseflow.com/geolocator_service_updates');
  _method('flutter.baseflow.com/permissions/methods', (call) => switch (call.method) {
        'checkPermissionStatus' => 1, // granted
        'checkServiceStatus' => 1, // enabled
        'requestPermissions' => {
            for (final p in (call.arguments as List<dynamic>? ?? const [])) p: 1,
          },
        'shouldShowRequestPermissionRationale' => false,
        _ => null,
      });
  _method('flutter.baseflow.com/geocoding', (_) => <Object?>[]);

  _method('plugins.flutter.io/path_provider', (_) => tempDir.path);
  // flutter_cache_manager's default store (CachedNetworkImage without a cacheManager) keeps its index in
  // sqflite. An always-empty database is enough: every image is a cache miss, fetched over the fake
  // network and written to the temp dir. `user_version` 3 = the schema already exists.
  _method('com.tekartik.sqflite', (call) {
    final args = call.arguments is Map ? call.arguments as Map : const {};
    final sql = '${args['sql'] ?? ''}'.toLowerCase();
    return switch (call.method) {
      'getDatabasesPath' => tempDir.path,
      'openDatabase' => {'id': 1},
      'query' when sql.contains('user_version') => {
          'columns': ['user_version'],
          'rows': [
            [3],
          ],
        },
      'query' => {'columns': <String>[], 'rows': <Object?>[]},
      'insert' || 'update' => 1,
      'delete' => 0,
      'batch' => [for (final _ in (args['operations'] as List<dynamic>? ?? const [])) null],
      _ => null,
    };
  });
}
