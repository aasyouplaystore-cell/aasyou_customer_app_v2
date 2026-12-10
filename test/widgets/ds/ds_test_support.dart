// Shared helpers for the ds widget tests: mount a widget in the real app themes (light / dark) at the
// shot phone size and run Flutter's accessibility guidelines.
import 'package:aasyou/config/theme.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pumps [child] in a scrollable page (or [home] as the whole page) with the app themes.
Future<void> pumpKit(
  WidgetTester tester,
  Brightness brightness, {
  Widget? child,
  Widget? home,
  Size size = const Size(412, 915),
  bool scroll = true,
}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home ??
          Scaffold(
            body: SafeArea(
              child: scroll ? SingleChildScrollView(padding: const EdgeInsets.all(16), child: child) : child!,
            ),
          ),
    ),
  );
  await tester.pump();
}

/// Flutter's accessibility guidelines on whatever is on screen.
Future<void> expectKitAccessible(WidgetTester tester, {bool contrast = true}) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  if (contrast) await expectLater(tester, meetsGuideline(textContrastGuideline));
}

/// A page with one button that runs [onPressed] with a context under the MaterialApp (for sheets,
/// dialogs and snackbars).
class LaunchPage extends StatelessWidget {
  const LaunchPage({super.key, required this.onPressed, this.label = 'Open'});

  final void Function(BuildContext context) onPressed;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Builder(
          builder: (context) => ElevatedButton(onPressed: () => onPressed(context), child: Text(label)),
        ),
      ),
    );
  }
}
