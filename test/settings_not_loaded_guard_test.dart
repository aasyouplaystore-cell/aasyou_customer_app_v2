import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The splash screen moves on after its timeout even when /settings never answered (a network that
/// cannot reach the server), so SettingsData.instance.system can be null on the login page and later.
/// A `system!` there threw while building and the login form showed as a grey box (11 Dec 2026).
/// Only the splash listener may unwrap it, inside `SettingsLoaded`.
void main() {
  test('no screen force-unwraps SettingsData.instance.system outside the splash SettingsLoaded branch', () {
    final offenders = <String>[];
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart')) continue;
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (!lines[i].contains('SettingsData.instance.system!')) continue;
        final isSplashLoaded = f.path.replaceAll('\\', '/').endsWith('splash_screen/splash_screen.dart') &&
            lines.sublist((i - 3).clamp(0, i), i).any((l) => l.contains('SettingsLoaded'));
        if (!isSplashLoaded) offenders.add('${f.path}:${i + 1}');
      }
    }
    expect(offenders, isEmpty);
  });
}
