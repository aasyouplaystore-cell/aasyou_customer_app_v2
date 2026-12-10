// Before/after shots of the main customer-app screens (customer redesign, Dec 2026).
//
//   flutter test test/shots/screens_shots_test.dart --dart-define=AASYOU_SHOTS=true --dart-define=AASYOU_SHOTS_TAG=before
//
// writes reports/customer-redesign-2026-12/shots/before-<screen>-<light|dark>.png next to the worktree.
// Skipped without the define, so the normal `flutter test` run stays fast and green.
// Optional: --dart-define=AASYOU_SHOTS_ONLY=home,cart (just these), --dart-define=AASYOU_SHOTS_LOG=true
// (also writes _logs/<screen>.txt: every API request the screen made, unanswered ones, render errors).
//
// How it works: shot_app.dart (the real app around one screen, fake network + Hive + pictures) and
// fixtures.dart (canned API responses). Adding a screen = one ShotScreen value (+ fixtures for any new
// endpoint); this file needs no change.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../support/shot_harness.dart';
import 'shot_app.dart';

const bool _log = bool.fromEnvironment('AASYOU_SHOTS_LOG');

void main() {
  setUpAll(() async {
    if (kShotsEnabled) await ShotWorld.setUp();
  });
  tearDownAll(() async {
    if (kShotsEnabled) await ShotWorld.tearDown();
  });

  // Screens that need extra settling run first: a Hive write another screen started inside the fake-async
  // zone may never finish and would block their own write (user-profile).
  for (final screen in [
    ...ShotScreen.values.where((s) => s.settleRounds > 0),
    ...ShotScreen.values.where((s) => s.settleRounds == 0),
  ]) {
    testWidgets('shot: ${screen.shotName}', (tester) async {
      ShotWorld.backend.requests.clear();
      ShotWorld.backend.unmatched.clear();
      final result = await shootLightAndDark(
        tester,
        screen.shotName,
        (_) => ShotApp(screen: screen),
        before: ShotWorld.beforePump,
        size: screen.size,
        prepare: screen.settleRounds == 0 ? null : (t) => settleShot(t, rounds: screen.settleRounds),
      );
      if (_log) _writeLog(screen.shotName, result);
      for (final f in result.files) {
        expect(f.lengthSync(), greaterThan(10000), reason: f.path);
      }
    }, skip: !kShotsEnabled || !shotSelected(screen.shotName), timeout: const Timeout(Duration(minutes: 4)));
  }
}

void _writeLog(String name, ShotResult result) {
  final backend = ShotWorld.backend;
  final lines = [
    '# $name',
    '## requests (${backend.requests.length})',
    ...backend.requests.map((r) => '$r'),
    '## unanswered (${backend.unmatched.length})',
    ...backend.unmatched.map((r) => '$r'),
    '## missing pictures',
    ...ShotWorld.bundle.missing,
    '## render errors (${result.errors.length})',
    ...result.errors,
  ];
  final file = File('$shotsDir${Platform.pathSeparator}_logs${Platform.pathSeparator}$name.txt');
  file.parent.createSync(recursive: true);
  file.writeAsStringSync('${lines.join('\n')}\n');
}
