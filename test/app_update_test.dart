import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'package:aasyou/config/app_locales.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/l10n/app_localizations_en.dart';
import 'package:aasyou/utils/app_update/app_version.dart';
import 'package:aasyou/utils/app_update/bloc/app_update_bloc.dart';
import 'package:aasyou/utils/app_update/bloc/app_update_event.dart';
import 'package:aasyou/utils/app_update/bloc/app_update_state.dart';
import 'package:aasyou/utils/app_update/model/update_config.dart';
import 'package:aasyou/utils/app_update/repo/app_version_repository.dart';
import 'package:aasyou/utils/app_update/store_launcher.dart';
import 'package:aasyou/utils/app_update/widgets/app_update_dialog.dart';
import 'package:aasyou/utils/app_update/widgets/app_update_gate.dart';

/// #164: "App update aane par open hone se pahale play store jana chahiye".
/// The app sends its real version, waits for the answer before routing, blocks
/// the whole app on a force update, offers a dismissible prompt on a soft one,
/// and fails open when the check cannot be answered.

Map<String, dynamic> _answer({
  required bool available,
  String type = '',
  String min = '',
  String latest = '',
  String url = 'https://play.google.com/store/apps/details?id=com.aasyou.user',
}) =>
    {
      'success': true,
      'message': 'labels.version_check_successful',
      'data': {
        'update_available': available,
        'update_type': type,
        'min_supported_version': min,
        'latest_version': latest,
        'message': '',
        'update_url': url,
      },
    };

AppVersionRepository _repo(
  List<Map<String, dynamic>> answers, {
  String installed = '2.0.41',
  List<Map<String, dynamic>>? queries,
}) {
  var call = 0;
  return AppVersionRepository(
    isAndroid: true,
    installedVersion: () async => installed,
    fetch: (url, query) async {
      queries?.add(query);
      final answer = answers[call < answers.length ? call : answers.length - 1];
      call++;
      if (answer.containsKey('throw')) throw Exception('network down');
      return answer;
    },
  );
}

final _force = _answer(available: true, type: 'force_update', min: '2.0.50', latest: '2.0.50');
final _soft = _answer(available: true, type: 'soft_update', latest: '2.0.50');
final _none = _answer(available: false);
const _down = {'throw': true};

void main() {
  final l10n = AppLocalizationsEn();

  group('version comparison', () {
    test('compares number by number, not as text', () {
      expect(compareAppVersions('2.0.56', '2.0.6'), 1);
      expect(compareAppVersions('2.0.9', '2.0.10'), -1);
      expect(compareAppVersions('2.1', '2.1.0'), 0);
      expect(compareAppVersions('2.0.41+56', '2.0.41'), 0);
      expect(compareAppVersions('v2.0.41', '2.0.40'), 1);
      expect(compareAppVersions('2.0.41-beta', '2.0.41'), 0);
      expect(compareAppVersions('', '2.0.0'), isNull);
      expect(compareAppVersions('abc', '2.0.0'), isNull);
      expect(parseAppVersion('2.0.41'), [2, 0, 41]);
    });

    test('a force update only applies below the server minimum', () {
      expect(forceUpdateApplies(installed: '2.0.0', minSupported: '2.0.41'), isTrue);
      expect(forceUpdateApplies(installed: '2.0.41', minSupported: '2.0.41'), isFalse);
      expect(forceUpdateApplies(installed: '2.0.50', minSupported: '2.0.41'), isFalse);
      // No (or an unreadable) minimum: the server's word stands.
      expect(forceUpdateApplies(installed: '2.0.41', minSupported: ''), isTrue);
      expect(forceUpdateApplies(installed: '2.0.41', minSupported: 'x'), isTrue);
    });
  });

  group('store link', () {
    test('Play Store app first, then the link, then the store page', () {
      expect(
        storeLaunchUris('https://play.google.com/store/apps/details?id=com.aasyou.user&hl=en', isAndroid: true)
            .map((u) => u.toString()),
        [
          'market://details?id=com.aasyou.user',
          'https://play.google.com/store/apps/details?id=com.aasyou.user&hl=en',
          'https://play.google.com/store/apps/details?id=com.aasyou.user',
        ],
      );
      // An empty link still reaches the store.
      expect(storeLaunchUris('', isAndroid: true).map((u) => u.toString()), [
        'market://details?id=com.aasyou.user',
        'https://play.google.com/store/apps/details?id=com.aasyou.user',
      ]);
      expect(storeLaunchUris('https://apps.apple.com/app/id1', isAndroid: false).single.host, 'apps.apple.com');
      expect(storeLaunchUris('', isAndroid: false), isEmpty);
    });

    test('falls back when the Play Store app cannot open', () async {
      final tried = <String>[];
      final opened = await openAppStore('', isAndroid: true, launcher: (uri) async {
        tried.add(uri.scheme);
        if (uri.scheme == 'market') throw Exception('no Play Store');
        return true;
      });
      expect(opened, isTrue);
      expect(tried, ['market', 'https']);
    });
  });

  group('repository', () {
    test('sends the real installed version, not 2.0.0', () async {
      PackageInfo.setMockInitialValues(
        appName: 'AasYou',
        packageName: 'com.aasyou.user',
        version: '2.0.41',
        buildNumber: '56',
        buildSignature: '',
      );
      final queries = <Map<String, dynamic>>[];
      final repo = AppVersionRepository(
        isAndroid: true,
        fetch: (url, query) async {
          queries.add(query);
          return _none;
        },
      );

      final config = await repo.fetchUpdateConfig();

      expect(config.status, UpdateStatus.upToDate);
      expect(queries.single, {'platform': 'android', 'current_version': '2.0.41', 'app': 'customer'});
    });

    test('maps force and soft answers', () async {
      expect((await _repo([_force], installed: '2.0.0').fetchUpdateConfig()).status, UpdateStatus.forceUpdate);
      expect((await _repo([_soft]).fetchUpdateConfig()).status, UpdateStatus.optionalUpdate);
      final force = await _repo([_force], installed: '2.0.0').fetchUpdateConfig();
      expect(force.title, AppLocales.current.cmnUpdateRequired);
      expect(force.androidStoreUrl, contains('com.aasyou.user'));
    });

    test('never blocks an install already at the server minimum', () async {
      final atMin = await _repo([_force], installed: '2.0.50').fetchUpdateConfig();
      expect(atMin.status, UpdateStatus.upToDate);
      final inconsistent = _answer(available: true, type: 'force_update', min: '2.0.40', latest: '2.0.60');
      expect((await _repo([inconsistent]).fetchUpdateConfig()).status, UpdateStatus.optionalUpdate);
    });

    test('a failed check throws so the bloc can fail open', () async {
      await expectLater(_repo([_down]).fetchUpdateConfig(), throwsA(isA<Exception>()));
      await expectLater(
        _repo([{'success': false, 'message': 'labels.something_went_wrong', 'data': []}]).fetchUpdateConfig(),
        throwsA(isA<AppUpdateCheckException>()),
      );
      final noVersion = AppVersionRepository(isAndroid: true, installedVersion: () async => null, fetch: (_, __) async => _force);
      await expectLater(noVersion.fetchUpdateConfig(), throwsA(isA<AppUpdateCheckException>()));
    });
  });

  group('bloc', () {
    test('failure and timeout fail open', () async {
      final bloc = AppUpdateBloc(repository: _repo([_down]));
      bloc.add(CheckAppUpdate());
      await expectLater(bloc.stream, emitsThrough(isA<AppUpdateFailed>()));
      await bloc.close();

      final slow = AppUpdateBloc(
        timeout: const Duration(milliseconds: 20),
        repository: AppVersionRepository(
          isAndroid: true,
          installedVersion: () async => '2.0.41',
          fetch: (_, __) => Completer<Map<String, dynamic>>().future,
        ),
      );
      slow.add(CheckAppUpdate());
      await expectLater(slow.stream, emitsThrough(isA<AppUpdateFailed>()));
      await slow.close();
    });

    test('a re-check keeps a force update when it cannot be answered, lifts it when the server says so', () async {
      final bloc = AppUpdateBloc(repository: _repo([_force, _down, _none], installed: '2.0.0'));
      bloc.add(CheckAppUpdate());
      await expectLater(bloc.stream, emitsThrough(predicate(isForcedUpdateState)));

      bloc.add(CheckAppUpdate()); // network down on resume
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(isForcedUpdateState(bloc.state), isTrue);

      bloc.add(CheckAppUpdate()); // updated / minimum lowered
      await expectLater(bloc.stream, emitsThrough(isA<AppUpdateConfigLoaded>()));
      expect(isForcedUpdateState(bloc.state), isFalse);
      await bloc.close();
    });
  });

  group('splash decision', () {
    final config = UpdateConfig.upToDate();
    test('force holds, soft prompts once, none and failure proceed, loading waits', () {
      expect(launchUpdateActionFor(AppUpdateInitial(), softUpdateShown: false), LaunchUpdateAction.wait);
      expect(launchUpdateActionFor(AppUpdateLoading(), softUpdateShown: false), LaunchUpdateAction.wait);
      expect(
        launchUpdateActionFor(AppUpdateConfigLoaded(config: config, isForced: true, isUpdateAvailable: true), softUpdateShown: false),
        LaunchUpdateAction.holdForForcedUpdate,
      );
      expect(
        launchUpdateActionFor(AppUpdateConfigLoaded(config: config, isForced: false, isUpdateAvailable: true), softUpdateShown: false),
        LaunchUpdateAction.showSoftUpdate,
      );
      expect(
        launchUpdateActionFor(AppUpdateConfigLoaded(config: config, isForced: false, isUpdateAvailable: true), softUpdateShown: true),
        LaunchUpdateAction.proceed,
      );
      expect(
        launchUpdateActionFor(AppUpdateConfigLoaded(config: config, isForced: false, isUpdateAvailable: false), softUpdateShown: false),
        LaunchUpdateAction.proceed,
      );
      expect(launchUpdateActionFor(AppUpdateFailed(error: 'x'), softUpdateShown: false), LaunchUpdateAction.proceed);
    });
  });

  group('widgets', () {
    void phoneSize(WidgetTester tester) {
      tester.view.physicalSize = const Size(1080, 2160);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
    }

    Future<(AppUpdateBloc, GoRouter, List<String>)> pumpApp(WidgetTester tester, AppVersionRepository repo) async {
      phoneSize(tester);
      final taps = <String>[];
      final router = GoRouter(routes: [
        GoRoute(
          path: '/',
          builder: (_, __) => Scaffold(body: Center(child: ElevatedButton(onPressed: () => taps.add('splash'), child: const Text('underneath')))),
        ),
        GoRoute(
          path: '/home',
          builder: (_, __) => Scaffold(body: Center(child: ElevatedButton(onPressed: () => taps.add('home'), child: const Text('home page')))),
        ),
      ]);
      final bloc = AppUpdateBloc(repository: repo);
      addTearDown(bloc.close);
      await tester.pumpWidget(BlocProvider<AppUpdateBloc>.value(
        value: bloc,
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocales.delegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => AppUpdateGate(child: child!),
        ),
      ));
      return (bloc, router, taps);
    }

    testWidgets('force update blocks the app, Back and navigation; resume lets an updated install in', (tester) async {
      final (bloc, router, taps) = await pumpApp(tester, _repo([_force, _none], installed: '2.0.0'));
      bloc.add(CheckAppUpdate());
      await tester.pumpAndSettle();

      expect(find.byType(ForceUpdateBlocker), findsOneWidget);
      expect(find.text(l10n.cmnUpdateRequired), findsOneWidget);
      expect(find.text(l10n.doItLater), findsNothing);

      await tester.tap(find.text('underneath'), warnIfMissed: false);
      expect(taps, isEmpty);

      // Back does not lift the block.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(ForceUpdateBlocker), findsOneWidget);

      // A route change underneath (deep link, notification) stays behind it.
      router.go('/home');
      await tester.pumpAndSettle();
      expect(find.byType(ForceUpdateBlocker), findsOneWidget);
      await tester.tap(find.text('home page'), warnIfMissed: false);
      expect(taps, isEmpty);

      // Back from the store: asks again; now up to date => the app opens.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.byType(ForceUpdateBlocker), findsNothing);
      await tester.tap(find.text('home page'));
      expect(taps, ['home']);
    });

    testWidgets('soft update and a failed check never block', (tester) async {
      final (bloc, _, taps) = await pumpApp(tester, _repo([_soft, _down]));
      bloc.add(CheckAppUpdate());
      await tester.pumpAndSettle();
      expect(find.byType(ForceUpdateBlocker), findsNothing);
      await tester.tap(find.text('underneath'));
      expect(taps, ['splash']);

      bloc.add(CheckAppUpdate());
      await tester.pumpAndSettle();
      expect(bloc.state, isA<AppUpdateFailed>());
      expect(find.byType(ForceUpdateBlocker), findsNothing);
    });

    testWidgets('the soft dialog can be dismissed with Later; the forced one has no Later', (tester) async {
      phoneSize(tester);
      var later = 0;
      const config = UpdateConfig(
        status: UpdateStatus.optionalUpdate,
        title: 'Update Available',
        message: 'A new version is available.',
        iosStoreUrl: '',
        androidStoreUrl: '',
      );
      Widget host(bool forced) => MaterialApp(
            localizationsDelegates: AppLocales.delegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: AppUpdateDialog(config: config, isForced: forced, onLater: () => later++),
            ),
          );

      await tester.pumpWidget(host(false));
      expect(find.text(l10n.update), findsOneWidget);
      await tester.tap(find.text(l10n.doItLater));
      expect(later, 1);

      await tester.pumpWidget(host(true));
      expect(find.text(l10n.doItLater), findsNothing);
      expect(find.text(l10n.update), findsOneWidget);
    });
  });
}
