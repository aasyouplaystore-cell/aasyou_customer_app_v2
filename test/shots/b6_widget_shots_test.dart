// Shots of B6's widget-only screens that no route opens by itself: the app-update dialog (optional and
// forced) and the photo crop screen.
//
//   flutter test test/shots/b6_widget_shots_test.dart --dart-define=AASYOU_SHOTS=true --dart-define=AASYOU_SHOTS_TAG=after
//
// writes <tag>-update-dialog, <tag>-update-forced and <tag>-image-crop (light and dark). Skipped without the define.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:aasyou/config/app_locales.dart';
import 'package:aasyou/config/theme.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/utils/app_update/model/update_config.dart';
import 'package:aasyou/utils/app_update/widgets/app_update_dialog.dart';
import 'package:aasyou/utils/image_crop_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/shot_harness.dart';

Widget _app(Brightness brightness, Widget home) {
  return ScreenUtilInit(
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
      localizationsDelegates: AppLocales.delegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: home,
    ),
  );
}

UpdateConfig _config() => const UpdateConfig(
      status: UpdateStatus.optionalUpdate,
      title: '',
      message: '',
      iosStoreUrl: '',
      androidStoreUrl: '',
      updateAvailable: true,
    );

void main() {
  late Directory dir;
  late String photo;

  setUpAll(() async {
    if (!kShotsEnabled) return;
    await loadShotFonts();
    dir = Directory.systemTemp.createTempSync('aasyou_b6_shots_');
    // A drawn 1200 x 900 "photo" (sky, hills, sun) for the crop screen.
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawRect(const Rect.fromLTWH(0, 0, 1200, 900), Paint()..color = const Color(0xFFBFE3F5));
    canvas.drawCircle(const Offset(900, 220), 90, Paint()..color = const Color(0xFFFFC857));
    canvas.drawCircle(const Offset(300, 1000), 560, Paint()..color = const Color(0xFF7FB77E));
    canvas.drawCircle(const Offset(860, 1100), 600, Paint()..color = const Color(0xFF5E9E6A));
    final image = await recorder.endRecording().toImage(1200, 900);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    photo = '${dir.path}${Platform.pathSeparator}photo.png';
    File(photo).writeAsBytesSync(data!.buffer.asUint8List());
  });
  tearDownAll(() {
    if (kShotsEnabled) {
      try {
        dir.deleteSync(recursive: true);
      } catch (_) {}
    }
  });

  Future<void> shoot(WidgetTester tester, String name, Widget Function(Brightness) page,
      {Future<void> Function(WidgetTester)? prepare}) async {
    final result = await shootLightAndDark(tester, name, (b) => _app(b, page(b)), prepare: prepare);
    for (final f in result.files) {
      expect(f.lengthSync(), greaterThan(5000), reason: f.path);
    }
  }

  Future<void> openDialog(WidgetTester tester, bool forced) async {
    final context = tester.element(find.byType(Scaffold).first);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AppUpdateDialog(config: _config(), isForced: forced, onLater: () {}),
    );
  }

  testWidgets('shot: update-dialog', (tester) async {
    await shoot(tester, 'update-dialog', (_) => const Scaffold(body: Center(child: Text('AasYou'))),
        prepare: (t) => openDialog(t, false));
  }, skip: !kShotsEnabled || !shotSelected('update-dialog'));

  testWidgets('shot: update-forced', (tester) async {
    await shoot(tester, 'update-forced', (_) => const Scaffold(body: Center(child: Text('AasYou'))),
        prepare: (t) => openDialog(t, true));
  }, skip: !kShotsEnabled || !shotSelected('update-forced'));

  testWidgets('shot: image-crop', (tester) async {
    await shoot(
      tester,
      'image-crop',
      (_) => ImageCropScreen(imagePath: photo, aspectRatio: 1, circleGuide: true, title: 'Adjust photo'),
      prepare: (t) async {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 400)));
      },
    );
  }, skip: !kShotsEnabled || !shotSelected('image-crop'), timeout: const Timeout(Duration(minutes: 3)));
}
