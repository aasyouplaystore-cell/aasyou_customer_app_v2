import 'dart:async';
import 'dart:io';

import 'package:aasyou/config/global.dart';
import 'package:aasyou/deep_link.dart';
import 'package:aasyou/model/user_data_model/user_data_model.dart';
import 'package:aasyou/screens/store_follow/bloc/store_follow_bloc.dart';
import 'package:aasyou/screens/store_follow/repo/store_follow_repo.dart';
import 'package:aasyou/services/store_referral/store_install_referrer.dart';
import 'package:aasyou/services/store_referral/store_referral_events.dart';
import 'package:aasyou/services/store_referral/store_referral_link.dart';
import 'package:aasyou/services/store_referral/store_referral_prefs.dart';
import 'package:aasyou/services/store_referral/store_referral_repository.dart';
import 'package:aasyou/services/store_referral/store_referral_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

// G3 (client group, 2 Dec 2026): a seller's QR opens
// aasyou.com/stores/{slug}/?ref=st{id}. The app opens the store, and sends the
// referral once the customer is logged in (now, or right after login/sign-up).
// Customers without the app arrive through Play's install referrer.

class _MemoryPrefs implements StoreReferralPrefs {
  PendingStoreRef? pending;
  bool installReferrerChecked = false;

  @override
  Future<PendingStoreRef?> readPending() async => pending;

  @override
  Future<void> writePending(PendingStoreRef value) async => pending = value;

  @override
  Future<void> clearPending() async => pending = null;

  @override
  Future<bool> isInstallReferrerChecked() async => installReferrerChecked;

  @override
  Future<void> markInstallReferrerChecked() async =>
      installReferrerChecked = true;

  int installReferrerReadAttempts = 0;

  @override
  Future<int> installReferrerAttempts() async => installReferrerReadAttempts;

  @override
  Future<void> setInstallReferrerAttempts(int value) async =>
      installReferrerReadAttempts = value;
}

class _Harness {
  _Harness({this.fail = false});

  final prefs = _MemoryPrefs();
  final session = ValueNotifier<String?>(null);
  final sent = <String>[];
  final referred = <StoreReferralResult>[];
  bool fail;
  DateTime now = DateTime(2026, 12, 2, 10);

  late final StoreReferralService service = StoreReferralService(
    prefs: prefs,
    isLoggedIn: () => (session.value ?? '').isNotEmpty,
    sessionChanges: session,
    clock: () => now,
    onReferred: referred.add,
    send: (code) async {
      sent.add(code);
      if (fail) throw Exception('offline');
      return StoreReferralResult(
        storeId: int.parse(code.substring(2)),
        followed: true,
        attributed: true,
      );
    },
  );

  /// Lets listener-triggered (unawaited) flushes finish.
  Future<void> settle() async {
    for (var i = 0; i < 10; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  }
}

class _NoNetworkFollowRepo extends StoreFollowRepository {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('StoreRef.tryParse', () {
    test('reads st + store id', () {
      expect(StoreRef.tryParse('st123')!.storeId, 123);
      expect(StoreRef.tryParse('ST7')!.code, 'st7');
      expect(StoreRef.tryParse(' st9 ')!.storeId, 9);
      expect(StoreRef.tryParse('st0042')!.code, 'st42');
    });

    test('anything else is ignored', () {
      for (final bad in [
        null,
        '',
        'st',
        'st0',
        'st-1',
        'st12x',
        'xst12',
        'st 12',
        's t12',
        'st12345678901', // 11 digits
        'REF-AB12CD34', // a customer referral code
        '12',
        'st1.5',
      ]) {
        expect(StoreRef.tryParse(bad), isNull, reason: '$bad');
      }
    });
  });

  group('store links', () {
    test('the QR link carries the store referral', () {
      final uri = Uri.parse('https://aasyou.com/stores/brd-super-mart/?ref=st6');
      expect(AppLinksDeepLink.storeRefFor(uri)!.storeId, 6);
      expect(StoreReferralLink.refFromStoreLink(uri)!.code, 'st6');
    });

    test('custom-scheme store links carry it too', () {
      final uri = Uri.parse('aasyou://stores?slug=brd-super-mart&ref=st6');
      expect(AppLinksDeepLink.storeRefFor(uri)!.storeId, 6);
    });

    test('a store link without a ref, or with a bad one, has none', () {
      for (final link in [
        'https://aasyou.com/stores/brd-super-mart/',
        'https://aasyou.com/stores/brd-super-mart/?ref=',
        'https://aasyou.com/stores/brd-super-mart/?ref=abc',
        'https://aasyou.com/stores/brd-super-mart/?ref=st0',
        'https://aasyou.com/stores/brd-super-mart/?ref=REF-AB12CD34',
      ]) {
        expect(AppLinksDeepLink.storeRefFor(Uri.parse(link)), isNull,
            reason: link);
      }
    });

    test('only store links carry a store referral', () {
      expect(
        AppLinksDeepLink.storeRefFor(
            Uri.parse('https://aasyou.com/products/rice/?ref=st6')),
        isNull,
      );
    });

    test('a store ref is never kept as the customer referral code', () {
      // Before G3 `ref=st6` was stored and pre-filled on the referral page.
      expect(
        AppLinksDeepLink.customerReferralCodeFor(
            Uri.parse('https://aasyou.com/stores/brd-super-mart/?ref=st6')),
        isNull,
      );
      expect(
        AppLinksDeepLink.customerReferralCodeFor(
            Uri.parse('https://aasyou.com/stores/brd-super-mart/?ref=garbage')),
        isNull,
      );
      expect(
        AppLinksDeepLink.customerReferralCodeFor(
            Uri.parse('https://aasyou.com/products/rice/?ref=st6')),
        isNull,
      );
    });

    test('customer invite links still work as before', () {
      expect(
        AppLinksDeepLink.customerReferralCodeFor(
            Uri.parse('https://aasyou.com/?ref=REF-AB12CD34')),
        'REF-AB12CD34',
      );
      expect(
        AppLinksDeepLink.customerReferralCodeFor(
            Uri.parse('https://aasyou.com/r/REF-AB12CD34')),
        'REF-AB12CD34',
      );
      expect(
        AppLinksDeepLink.customerReferralCodeFor(Uri.parse(
            'https://aasyou.com/stores/brd-super-mart/?ref=st6&friends_code=REF-X1')),
        'REF-X1',
      );
    });
  });

  group('Play install referrer', () {
    test('reads the store and its ref', () {
      final t = StoreReferralLink.parseInstallReferrer(
          'aasyou_ref=st6&store=brd-super-mart')!;
      expect(t.ref.storeId, 6);
      expect(t.storeSlug, 'brd-super-mart');
    });

    test('works next to Play / utm keys and when still encoded once', () {
      final mixed = StoreReferralLink.parseInstallReferrer(
          'utm_source=aasyou_web&aasyou_ref=st6&store=brd-super-mart&utm_medium=qr')!;
      expect(mixed.ref.storeId, 6);
      expect(mixed.storeSlug, 'brd-super-mart');

      final encoded = StoreReferralLink.parseInstallReferrer(
          'aasyou_ref%3Dst6%26store%3Dbrd-super-mart')!;
      expect(encoded.ref.storeId, 6);
      expect(encoded.storeSlug, 'brd-super-mart');
    });

    test('a missing or unsafe slug drops navigation, not the ref', () {
      expect(
          StoreReferralLink.parseInstallReferrer('aasyou_ref=st6')!.storeSlug,
          isNull);
      for (final slug in ['..%2F..%2Fapi', 'a/b', 'a.b', '', 'x' * 201]) {
        final t =
            StoreReferralLink.parseInstallReferrer('aasyou_ref=st6&store=$slug');
        expect(t!.ref.storeId, 6, reason: slug);
        expect(t.storeSlug, isNull, reason: slug);
      }
    });

    test('organic installs, other campaigns and bad refs give nothing', () {
      for (final raw in [
        null,
        '',
        '   ',
        'utm_source=google-play&utm_medium=organic',
        'aasyou_ref=abc&store=brd-super-mart',
        'aasyou_ref=st0&store=brd-super-mart',
        'aasyou_ref=&store=brd-super-mart',
        'store=brd-super-mart',
        '%E0%A4%A', // broken encoding must not throw
        '%%%',
        'aasyou_ref=st6&${'x' * 1100}',
      ]) {
        expect(StoreReferralLink.parseInstallReferrer(raw), isNull,
            reason: '$raw');
      }
    });
  });

  group('StoreReferralService', () {
    test('logged out: the ref waits, nothing is sent', () async {
      final h = _Harness();
      await h.service.capture(StoreRef.tryParse('st6')!);
      expect(h.sent, isEmpty);
      expect(h.prefs.pending!.code, 'st6');
    });

    test('login sends the pending ref once and clears it', () async {
      final h = _Harness();
      h.service.start();
      await h.service.capture(StoreRef.tryParse('st6')!);

      h.session.value = 'token-after-otp-login';
      await h.settle();

      expect(h.sent, ['st6']);
      expect(h.prefs.pending, isNull);
      expect(h.referred.single.storeId, 6);

      // A later session change (profile update, language) sends nothing more.
      h.session.value = 'token-after-profile-update';
      await h.settle();
      expect(h.sent, ['st6']);
      h.service.stop();
    });

    test('a pending ref left from an earlier run is sent on start', () async {
      final h = _Harness();
      h.session.value = 'token';
      h.prefs.pending = PendingStoreRef(code: 'st6', savedAt: h.now);
      h.service.start();
      await h.settle();
      expect(h.sent, ['st6']);
      expect(h.prefs.pending, isNull);
      h.service.stop();
    });

    test('logged in: sent right away, once per session', () async {
      final h = _Harness()..session.value = 'token';
      await h.service.capture(StoreRef.tryParse('st6')!);
      await h.service.capture(StoreRef.tryParse('st6')!);
      expect(h.sent, ['st6']);
      expect(h.prefs.pending, isNull);
    });

    test('the first store wins on the device, like on the server', () async {
      final h = _Harness();
      await h.service.capture(StoreRef.tryParse('st6')!);
      await h.service.capture(StoreRef.tryParse('st9')!);
      expect(h.prefs.pending!.code, 'st6');
    });

    test('a failed send stays pending and gives up after the last try',
        () async {
      final h = _Harness(fail: true)..session.value = 'token';
      await h.service.capture(StoreRef.tryParse('st6')!);
      expect(h.prefs.pending!.attempts, 1);

      await h.service.flushPending();
      expect(h.prefs.pending!.attempts, 2);

      await h.service.flushPending();
      expect(h.prefs.pending, isNull,
          reason: 'dropped after ${StoreReferralService.maxAttempts} tries');
      expect(h.sent, ['st6', 'st6', 'st6']);
    });

    test('a failure never escapes to the caller', () async {
      final h = _Harness(fail: true)..session.value = 'token';
      await expectLater(
          h.service.capture(StoreRef.tryParse('st6')!), completes);
      await expectLater(h.service.flushPending(), completes);
    });

    test('a stale or corrupt pending ref is dropped without a call', () async {
      final h = _Harness()..session.value = 'token';
      h.prefs.pending = PendingStoreRef(
        code: 'st6',
        savedAt: h.now.subtract(const Duration(days: 31)),
      );
      await h.service.flushPending();
      expect(h.sent, isEmpty);
      expect(h.prefs.pending, isNull);

      h.prefs.pending = PendingStoreRef(code: 'garbage', savedAt: h.now);
      await h.service.flushPending();
      expect(h.sent, isEmpty);
      expect(h.prefs.pending, isNull);
    });

    test('nothing is sent while logged out', () async {
      final h = _Harness();
      h.prefs.pending = PendingStoreRef(code: 'st6', savedAt: h.now);
      await h.service.flushPending();
      expect(h.sent, isEmpty);
      expect(h.prefs.pending!.code, 'st6');
    });
  });

  group('real login session', () {
    late Directory dir;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('store_ref_session');
      Hive.init(dir.path);
      await Global.initialize();
    });

    tearDown(() async {
      await Global.clearUserData();
      await Hive.close();
      await dir.delete(recursive: true);
    });

    test('every login path (Global.setUserData) sends the pending ref',
        () async {
      final prefs = _MemoryPrefs();
      final sent = <String>[];
      final service = StoreReferralService(
        prefs: prefs,
        onReferred: (_) {},
        send: (code) async {
          sent.add(code);
          return const StoreReferralResult(followed: true);
        },
      )..start();

      await service.capture(StoreRef.tryParse('st6')!);
      expect(sent, isEmpty, reason: 'logged out');

      await Global.setUserData(UserDataModel(
        token: 'sanctum-token',
        userId: '41',
        name: 'Test',
        email: '',
        mobile: '9999999999',
        country: 'India',
        iso2: 'IN',
        profileImage: '',
        referralCode: '',
        language: 'en',
      ));
      for (var i = 0; i < 10; i++) {
        await Future<void>.delayed(Duration.zero);
      }

      expect(sent, ['st6']);
      expect(prefs.pending, isNull);
      service.stop();
    });
  });

  group('StoreReferralResult.fromResponse', () {
    test('reads the endpoint contract', () {
      final r = StoreReferralResult.fromResponse({
        'success': true,
        'data': {
          'store_id': 6,
          'store_slug': 'brd-super-mart',
          'followed': true,
          'attributed': false,
        },
      })!;
      expect(r.storeId, 6);
      expect(r.storeSlug, 'brd-super-mart');
      expect(r.followed, isTrue);
      expect(r.attributed, isFalse);
    });

    test('a failed or odd body is not a success', () {
      expect(StoreReferralResult.fromResponse(null), isNull);
      expect(StoreReferralResult.fromResponse('<html>'), isNull);
      expect(
          StoreReferralResult.fromResponse({'success': false, 'message': 'x'}),
          isNull);
    });
  });

  group('StoreInstallReferrer.readOnce', () {
    test('reads the referrer once per install', () async {
      final prefs = _MemoryPrefs();
      var reads = 0;
      final reader = StoreInstallReferrer(
        prefs: prefs,
        reader: () async {
          reads++;
          return 'aasyou_ref=st6&store=brd-super-mart';
        },
      );
      final first = await reader.readOnce();
      expect(first!.ref.storeId, 6);
      expect(first.storeSlug, 'brd-super-mart');
      expect(await reader.readOnce(), isNull);
      expect(reads, 1);
    });

    test('a plugin error or a hang never blocks start-up', () async {
      final throwing = StoreInstallReferrer(
        prefs: _MemoryPrefs(),
        reader: () async => throw Exception('FEATURE_NOT_SUPPORTED'),
      );
      expect(await throwing.readOnce(), isNull);

      final prefs = _MemoryPrefs();
      var reads = 0;
      final hanging = StoreInstallReferrer(
        prefs: prefs,
        reader: () {
          reads++;
          return Completer<String?>().future;
        },
        timeout: const Duration(milliseconds: 20),
      );
      // #266: one read per launch, given up after maxReadAttempts launches.
      for (var launch = 0; launch < 5; launch++) {
        expect(await hanging.readOnce(), isNull);
      }
      expect(reads, StoreInstallReferrer.maxReadAttempts);
      expect(prefs.installReferrerChecked, isTrue,
          reason: 'a hanging service is not asked again on every launch');
    });

    test('#266: a busy Play service on the first launch is read again later',
        () async {
      final prefs = _MemoryPrefs();
      var reads = 0;
      final reader = StoreInstallReferrer(
        prefs: prefs,
        reader: () async {
          reads++;
          if (reads == 1) throw Exception('SERVICE_UNAVAILABLE');
          return 'aasyou_ref=st6&store=brd-super-mart-1';
        },
      );
      expect(await reader.readOnce(), isNull); // first launch: service busy
      expect(prefs.installReferrerChecked, isFalse);

      final second = await reader.readOnce(); // next launch
      expect(second!.ref.code, 'st6');
      expect(second.storeSlug, 'brd-super-mart-1');
      expect(prefs.installReferrerChecked, isTrue);
      expect(await reader.readOnce(), isNull);
      expect(reads, 2);
    });

    test('an answer without a store referrer is final', () async {
      final prefs = _MemoryPrefs();
      var reads = 0;
      final reader = StoreInstallReferrer(
        prefs: prefs,
        reader: () async {
          reads++;
          return null;
        },
      );
      expect(await reader.readOnce(), isNull);
      expect(await reader.readOnce(), isNull);
      expect(reads, 1);
      expect(prefs.installReferrerChecked, isTrue);
    });

    test('organic installs give nothing', () async {
      final reader = StoreInstallReferrer(
        prefs: _MemoryPrefs(),
        reader: () async => 'utm_source=google-play&utm_medium=organic',
      );
      expect(await reader.readOnce(), isNull);
    });
  });

  group('StoreReferralEvents (#266 shop QR funnel)', () {
    test('sends each step once per store per app session', () async {
      final sent = <String>[];
      final events = StoreReferralEvents(
        send: (code, event) async => sent.add('$event:$code'),
      );
      final st6 = StoreRef.tryParse('st6')!;
      await events.report(st6, StoreReferralEvents.appInstall);
      await events.report(st6, StoreReferralEvents.appOpen);
      await events.report(st6, StoreReferralEvents.appOpen);
      await events.report(StoreRef.tryParse('ST9')!, StoreReferralEvents.appOpen);
      await events.report(st6, 'web_open'); // not an app step
      expect(sent, ['app_install:st6', 'app_open:st6', 'app_open:st9']);
    });

    test('a failure or a hang never reaches the caller', () async {
      final failing = StoreReferralEvents(
        send: (code, event) async => throw Exception('offline'),
      );
      await failing.report(
          StoreRef.tryParse('st6')!, StoreReferralEvents.appInstall);
    });
  });

  group('HiveStoreReferralPrefs', () {
    late Directory dir;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('store_ref_prefs');
      Hive.init(dir.path);
    });

    tearDown(() async {
      await Hive.close();
      await dir.delete(recursive: true);
    });

    test('keeps the pending ref and the install referrer flag', () async {
      final prefs = HiveStoreReferralPrefs(boxName: 'storeRefTestBox');
      expect(await prefs.readPending(), isNull);
      expect(await prefs.isInstallReferrerChecked(), isFalse);

      final saved = DateTime(2026, 12, 2, 10);
      await prefs.writePending(
          PendingStoreRef(code: 'st6', savedAt: saved, attempts: 1));
      final read = await prefs.readPending();
      expect(read!.code, 'st6');
      expect(read.savedAt, saved);
      expect(read.attempts, 1);

      await prefs.clearPending();
      expect(await prefs.readPending(), isNull);

      await prefs.markInstallReferrerChecked();
      expect(await prefs.isInstallReferrerChecked(), isTrue);

      expect(await prefs.installReferrerAttempts(), 0);
      await prefs.setInstallReferrerAttempts(2);
      expect(await prefs.installReferrerAttempts(), 2);
    });

    test('a value it did not write reads as nothing', () async {
      final box = await Hive.openBox('storeRefTestBox');
      await box.put('pendingStoreReferral', 'not json');
      final prefs = HiveStoreReferralPrefs(boxName: 'storeRefTestBox');
      expect(await prefs.readPending(), isNull);
      await box.put('pendingStoreReferral', '{"ref": 6}');
      expect(await prefs.readPending(), isNull);
    });
  });

  group('StoreFollowController.markFollowedByServer', () {
    test('a store card showing Follow flips to Following', () {
      final c = StoreFollowController.withRepository(_NoNetworkFollowRepo());
      c.seedFromStore(storeId: 6, isFollowed: false, followersCount: 2);
      c.markFollowedByServer(6);
      expect(c.stateOf(6)!.isFollowed, isTrue);
      expect(c.stateOf(6)!.followersCount, 3);

      // A stale snapshot from an earlier load does not undo it.
      c.seedFromStore(storeId: 6, isFollowed: false, followersCount: 2);
      expect(c.stateOf(6)!.isFollowed, isTrue);
    });

    test('an already-followed or unseen store is left alone', () {
      final c = StoreFollowController.withRepository(_NoNetworkFollowRepo());
      c.seedFromStore(storeId: 6, isFollowed: true, followersCount: 4);
      c.markFollowedByServer(6);
      expect(c.stateOf(6)!.followersCount, 4);

      c.markFollowedByServer(9);
      expect(c.stateOf(9), isNull);
    });
  });
}
