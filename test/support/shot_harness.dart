// Screenshot harness for the customer-app redesign (port of seller-app/test/support/shot_harness.dart).
//
// Renders a widget tree at a phone size (412 x 915 dp, status-bar inset 24 dp) in widget tests and writes
// PNGs to reports/customer-redesign-2026-12/shots/<tag>-<name>-<light|dark>.png next to the worktree.
// Test-only: nothing here ships in the app.
//
// Run (writes files only with the define; without it the shot tests are skipped):
//   flutter test test/shots --dart-define=AASYOU_SHOTS=true [--dart-define=AASYOU_SHOTS_TAG=before]
// Optional defines:
//   AASYOU_SHOTS_DIR=<absolute dir>   write somewhere else
//   AASYOU_SHOTS_LIGHT_ONLY=true      skip the dark variant
//   AASYOU_SHOTS_ONLY=home,cart       shoot only these shot names (comma separated)
//
// Fonts: flutter_test draws every glyph as a box unless real fonts are loaded. [loadShotFonts] loads every
// family in the test bundle's FontManifest.json (the app's own LexendDeca in all weights, MaterialIcons,
// Tabler, Remix, Heroicons) plus Roboto from the Flutter SDK cache (bin/cache/artifacts/material_fonts),
// the Material default for text styles that name no family. English only: no Devanagari font is loaded.
// Limit: text whose style has no font family at all (a bare RichText/TextSpan outside a DefaultTextStyle)
// still shows as boxes, because the tester resolves an empty family to its box font first.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Shot tests write files only when run with `--dart-define=AASYOU_SHOTS=true`.
const bool kShotsEnabled = bool.fromEnvironment('AASYOU_SHOTS');

/// Prefix for screen shots, e.g. `before` -> `before-home-light.png`. Empty = no prefix.
const String kShotsTag = String.fromEnvironment('AASYOU_SHOTS_TAG');

/// Write only the light theme (`--dart-define=AASYOU_SHOTS_LIGHT_ONLY=true`).
const bool kShotsLightOnly = bool.fromEnvironment('AASYOU_SHOTS_LIGHT_ONLY');

/// Comma-separated shot names to run (`--dart-define=AASYOU_SHOTS_ONLY=home,cart`); empty = all.
const String kShotsOnly = String.fromEnvironment('AASYOU_SHOTS_ONLY');

/// True when [name] should be shot under [kShotsOnly].
bool shotSelected(String name) =>
    kShotsOnly.isEmpty || kShotsOnly.split(',').map((s) => s.trim()).contains(name);

const String _shotsDirOverride = String.fromEnvironment('AASYOU_SHOTS_DIR');

/// Logical phone size of every shot (a common 20:9 Android phone).
const Size kShotSize = Size(412, 915);

/// Twice the phone height, for long pages in one image (`home-full`, `cart-full`).
const Size kShotTallSize = Size(412, 1830);

/// Landscape tablet (DsBreakpoint.expanded: NavigationRail, two-pane screens).
const Size kShotTabletLandscape = Size(1280, 800);

/// Portrait tablet (DsBreakpoint.medium: bottom nav, capped content, more grid columns).
const Size kShotTabletPortrait = Size(800, 1280);

/// Both tablet sizes with their file-name suffix: `<name>-tablet-land` / `<name>-tablet-port`.
const Map<String, Size> kShotTabletSizes = {'tablet-land': kShotTabletLandscape, 'tablet-port': kShotTabletPortrait};

/// Device pixel ratio of the written PNGs (824 x 1830 px).
const double kShotPixelRatio = 2.0;

/// Status-bar height added as a top view padding, so SafeArea lays out like on a phone.
const double kShotStatusBar = 24;

/// Key of the RepaintBoundary that [pumpShot] wraps around the tree.
const ValueKey<String> kShotBoundaryKey = ValueKey<String>('shot-boundary');

/// `reports/customer-redesign-2026-12/shots`, next to the worktree (tests run with the package root as cwd).
String get shotsDir {
  if (_shotsDirOverride.isNotEmpty) return _shotsDirOverride;
  final sep = Platform.pathSeparator;
  return [Directory.current.parent.path, 'reports', 'customer-redesign-2026-12', 'shots'].join(sep);
}

/// Tablet shots: `reports/tablet-2026-12/customer` next to the worktree (AASYOU_SHOTS_DIR overrides).
/// Pass it as `dir:` to [shootLightAndDark].
String get tabletShotsDir {
  if (_shotsDirOverride.isNotEmpty) return _shotsDirOverride;
  final sep = Platform.pathSeparator;
  return [Directory.current.parent.path, 'reports', 'tablet-2026-12', 'customer'].join(sep);
}

/// File name for a shot: `<tag>-<name>-<light|dark>.png` (tag only when [kShotsTag] is set and [tagged]).
String shotFileName(String name, Brightness brightness, {bool tagged = true}) {
  final tag = kShotsTag.isEmpty || !tagged ? '' : '$kShotsTag-';
  return '$tag$name-${brightness == Brightness.dark ? 'dark' : 'light'}.png';
}

bool _fontsLoaded = false;

/// Loads real fonts once per test file (see the header comment). Safe to call from setUpAll.
Future<void> loadShotFonts() async {
  if (_fontsLoaded) return;
  final materialFonts = Directory('${_flutterRoot()}/bin/cache/artifacts/material_fonts');
  final roboto = materialFonts
      .listSync()
      .whereType<File>()
      .where((f) => RegExp(r'[\\/]roboto-[a-z]+\.ttf$').hasMatch(f.path))
      .toList();
  if (roboto.isEmpty) {
    throw StateError('Roboto not found in ${materialFonts.path}; run `flutter precache` once.');
  }
  // Text whose style names no family (an AppBar titleTextStyle without fontFamily, a bare RichText) asks
  // the engine for the host's default family (Segoe UI on Windows, Ubuntu/DejaVu on Linux, ...), which the
  // tester answers with its box font. Loading Roboto under those names makes that text draw like on an
  // Android phone, whose default family is Roboto.
  for (final family in [
    'Roboto',
    'FlutterTest',
    'Ahem',
    'Segoe UI',
    'Arial',
    'Ubuntu',
    'Cantarell',
    'DejaVu Sans',
    'Liberation Sans',
    'Helvetica',
    '.AppleSystemUIFont',
  ]) {
    final loader = FontLoader(family);
    for (final file in roboto) {
      loader.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
    }
    await loader.load();
  }

  final manifest = json.decode(await rootBundle.loadString('FontManifest.json')) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(entry['family'] as String);
    for (final font in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
  _fontsLoaded = true;
}

/// The Flutter SDK root: FLUTTER_ROOT when the tool sets it, else derived from the flutter_tester binary
/// (`<root>/bin/cache/artifacts/engine/<platform>/flutter_tester`).
String _flutterRoot() {
  final env = Platform.environment['FLUTTER_ROOT'];
  if (env != null && env.isNotEmpty) return env;
  var dir = File(Platform.resolvedExecutable).parent;
  while (dir.parent.path != dir.path) {
    if (Directory('${dir.path}/bin/cache/artifacts/material_fonts').existsSync()) return dir.path;
    dir = dir.parent;
  }
  throw StateError('Cannot find the Flutter SDK; set FLUTTER_ROOT.');
}

/// Sets the test view to the phone size (or [size]); reset automatically at the end of the test.
void setShotView(WidgetTester tester, {Size size = kShotSize}) {
  tester.view.physicalSize = size * kShotPixelRatio;
  tester.view.devicePixelRatio = kShotPixelRatio;
  tester.view.padding = const FakeViewPadding(top: kShotStatusBar * kShotPixelRatio);
  tester.view.viewPadding = const FakeViewPadding(top: kShotStatusBar * kShotPixelRatio);
  addTearDown(tester.view.reset);
}

/// Pumps [app] inside the capture boundary and lets frames, asset images and HTTP fakes settle without
/// `pumpAndSettle` (shimmers, carousels and spinners animate forever).
Future<void> pumpShot(WidgetTester tester, Widget app, {int frames = 6}) async {
  await tester.pumpWidget(RepaintBoundary(key: kShotBoundaryKey, child: app));
  await settleShot(tester, frames: frames);
}

/// Frames interleaved with short real-async windows. Hive writes, asset loads, the image cache (files in a
/// temp dir) and image decodes do real I/O: each step finishes on the real event loop (a [WidgetTester.runAsync]
/// window) and its continuation runs inside the fake-async zone at the next pump, so a chain of steps needs
/// [ioSteps] alternations per round. Zero-length pumps advance no fake time (page timers stay put).
Future<void> settleShot(WidgetTester tester, {int frames = 6, int rounds = 5, int ioSteps = 8}) async {
  for (var round = 0; round < rounds; round++) {
    for (var i = 0; i < frames; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    for (var i = 0; i < ioSteps; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
      await tester.pump();
    }
    await tester.runAsync(() async {
      // A load that started inside the fake-async zone finishes only after the next pump, so never wait
      // on one for long here: the time-out just hands control back to the frames.
      final loads = <Future<void>>[
        for (final element in find.byType(Image).evaluate())
          if (_precachable((element.widget as Image).image))
            precacheImage((element.widget as Image).image, element, onError: (_, __) {}),
      ];
      await Future.wait(loads).timeout(const Duration(milliseconds: 300), onTimeout: () => const []);
    });
  }
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

bool _precachable(ImageProvider provider) =>
    provider is AssetBundleImageProvider || provider is MemoryImage || provider is ResizeImage;

/// Writes the boundary pumped by [pumpShot] to `<dir ?? shotsDir>/<fileName>`. Returns the file.
Future<File> writeShot(WidgetTester tester, String fileName, {String? dir}) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(kShotBoundaryKey));
  final bytes = await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: kShotPixelRatio);
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return data!.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  });
  final file = File('${dir ?? shotsDir}${Platform.pathSeparator}$fileName');
  file.parent.createSync(recursive: true);
  file.writeAsBytesSync(bytes!);
  return file;
}

/// Pumps `build(brightness)` once light and once dark, writing `<name>-light.png` and `<name>-dark.png`
/// (with the [kShotsTag] prefix). [before] runs before each pump (e.g. to reset app singletons);
/// [prepare] runs after the first settle (e.g. to scroll or open a sheet). [size] defaults to the phone
/// size (tablets: [kShotTabletLandscape] / [kShotTabletPortrait]); a taller size shows a long page in one
/// image. [dir] overrides [shotsDir] (tablet shots: [tabletShotsDir]). Exceptions the page throws while rendering are
/// collected (not fatal: the shot still shows the current look) and returned in [ShotResult.errors].
Future<ShotResult> shootLightAndDark(
  WidgetTester tester,
  String name,
  Widget Function(Brightness brightness) build, {
  Future<void> Function(WidgetTester tester, Brightness brightness)? before,
  Future<void> Function(WidgetTester tester)? prepare,
  Size size = kShotSize,
  bool tagged = true,
  String? dir,
}) async {
  await loadShotFonts();
  setShotView(tester, size: size);
  final result = ShotResult();
  void collect() {
    for (var e = tester.takeException(); e != null; e = tester.takeException()) {
      result.errors.add(e.toString().split('\n').first);
    }
  }

  // Render errors are recorded instead of failing the test: the shot still shows the current look.
  final original = FlutterError.onError;
  FlutterError.onError = (details) => result.errors.add(_describe(details));
  try {
    for (final brightness in Brightness.values.reversed) {
      if (kShotsLightOnly && brightness == Brightness.dark) continue;
      if (before != null) await before(tester, brightness);
      await pumpShot(tester, build(brightness));
      collect();
      if (prepare != null) {
        await prepare(tester);
        await settleShot(tester);
        collect();
      }
      result.files.add(await writeShot(tester, shotFileName(name, brightness, tagged: tagged), dir: dir));
      // Dispose the tree (cancels page timers) before the next theme.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 5));
      collect();
    }
  } finally {
    FlutterError.onError = original;
  }
  return result;
}

/// One line per error: the message, plus where in the app it comes from (the first app stack frame, else
/// the "relevant error-causing widget" Flutter names for layout errors).
String _describe(FlutterErrorDetails details) {
  final message = details.exceptionAsString().split('\n').first;
  bool inApp(String l) => l.contains('package:aasyou/') || l.contains('/lib/screens/') || l.contains('/lib/utils/');
  var where = (details.stack?.toString().split('\n') ?? const <String>[])
      .firstWhere(inApp, orElse: () => '')
      .replaceFirst(RegExp(r'^#\d+\s+'), '');
  if (where.isEmpty) {
    where = details.toString().split('\n').firstWhere(inApp, orElse: () => '').trim();
  }
  return where.isEmpty ? message : '$message  @ $where';
}

/// Files written by [shootLightAndDark] and the first line of every exception caught while rendering.
class ShotResult {
  final List<File> files = [];
  final List<String> errors = [];
}
