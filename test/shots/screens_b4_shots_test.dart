// Before/after shots of the B4 screens (stores, location, addresses), including the ones that need a tap
// (location sheet, address form, delete dialog, store reviews):
//
//   flutter test test/shots/screens_b4_shots_test.dart --dart-define=AASYOU_SHOTS=true --dart-define=AASYOU_SHOTS_TAG=before
//
// writes reports/customer-redesign-2026-12/shots/<tag>-<name>-<light|dark>.png. Skipped without the define.
// The Google map is replaced by a drawn stand-in (shots_b4.dart).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../support/shot_harness.dart';
import 'shot_app.dart';
import 'shots_b4.dart';

const bool _log = bool.fromEnvironment('AASYOU_SHOTS_LOG');

void main() {
  setUpAll(() async {
    if (!kShotsEnabled) return;
    await ShotWorld.setUp();
    installB4ShotPlatform();
  });
  tearDownAll(() async {
    if (kShotsEnabled) await ShotWorld.tearDown();
  });

  for (final shot in kB4Shots) {
    testWidgets('shot b4: ${shot.name}', (tester) async {
      ShotWorld.backend.requests.clear();
      ShotWorld.backend.unmatched.clear();
      final result = await shootLightAndDark(
        tester,
        shot.name,
        (_) => ShotApp(screen: shot.screen),
        before: ShotWorld.beforePump,
        prepare: shot.prepare,
        size: shot.screen.size,
      );
      if (_log) {
        final file = File('$shotsDir${Platform.pathSeparator}_logs${Platform.pathSeparator}b4-${shot.name}.txt');
        file.parent.createSync(recursive: true);
        file.writeAsStringSync([
          '# ${shot.name}',
          '## requests (${ShotWorld.backend.requests.length})',
          ...ShotWorld.backend.requests.map((r) => '$r'),
          '## unanswered',
          ...ShotWorld.backend.unmatched.map((r) => '$r'),
          '## render errors (${result.errors.length})',
          ...result.errors,
        ].join('\n'));
      }
      for (final f in result.files) {
        expect(f.lengthSync(), greaterThan(10000), reason: f.path);
      }
    }, skip: !kShotsEnabled || !shotSelected(shot.name), timeout: const Timeout(Duration(minutes: 4)));
  }
}
