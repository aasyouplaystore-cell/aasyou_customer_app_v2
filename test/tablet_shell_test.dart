// Tablet shell (docs/CUSTOMER-TABLET-2026-12.md): breakpoints, the adaptive Dashboard nav (rail on a
// landscape tablet, bottom nav elsewhere), grid-column helpers, DsTwoPane, adaptive sheets and the
// ScreenUtil design size. Phones must keep today's layout.
import 'package:aasyou/config/helper.dart';
import 'package:aasyou/config/theme.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/dashboard/view/dashboard.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

const _landTablet = Size(1280, 800);
const _portTablet = Size(800, 1280);
const _phone = Size(412, 915);
const _phoneLandscape = Size(915, 412);

void _setSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// The app themes + l10n + ScreenUtilInit (same design-size rule as lib/main.dart) around [home].
Future<void> _pumpApp(WidgetTester tester, Size size, Widget home, {Brightness brightness = Brightness.light}) async {
  _setSize(tester, size);
  await tester.pumpWidget(Builder(
    builder: (context) => ScreenUtilInit(
      designSize: screenUtilDesignSize(context),
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  ));
  await tester.pump();
}

Widget _shell({required int currentIndex, required bool singleVendor, ValueChanged<int>? onSelect}) =>
    DashboardNavScaffold(
      currentIndex: currentIndex,
      singleVendor: singleVendor,
      onDestinationSelected: onSelect ?? (_) {},
      body: ListView(children: [for (var i = 0; i < 40; i++) ListTile(title: Text('Row $i'))]),
    );

void main() {
  group('DsBreakpoint', () {
    test('phones are compact in any orientation; tablets are medium below 840 wide, else expanded', () {
      expect(DsBreakpoint.of(_phone), DsBreakpoint.compact);
      expect(DsBreakpoint.of(_phoneLandscape), DsBreakpoint.compact);
      expect(DsBreakpoint.of(const Size(599, 1000)), DsBreakpoint.compact);
      expect(DsBreakpoint.of(_portTablet), DsBreakpoint.medium);
      expect(DsBreakpoint.of(const Size(839, 1200)), DsBreakpoint.medium);
      expect(DsBreakpoint.of(const Size(840, 600)), DsBreakpoint.expanded);
      expect(DsBreakpoint.of(_landTablet), DsBreakpoint.expanded);
      expect(DsBreakpoint.compact.isTablet, isFalse);
      expect(DsBreakpoint.medium.isTablet, isTrue);
    });

    testWidgets('context helpers and helper.dart isTablet agree', (tester) async {
      for (final (size, tablet, expanded) in [
        (_phone, false, false),
        (_phoneLandscape, false, false),
        (_portTablet, true, false),
        (_landTablet, true, true),
      ]) {
        late BuildContext ctx;
        await _pumpApp(tester, size, Builder(builder: (c) {
          ctx = c;
          return const SizedBox();
        }));
        expect(ctx.isTablet, tablet, reason: '$size');
        expect(isTablet(ctx), tablet, reason: '$size');
        expect(ctx.isExpanded, expanded, reason: '$size');
      }
    });

    test('new DsSize tokens', () {
      expect(DsSize.maxContentWidth, 600);
      expect(DsSize.maxFormWidth, 720);
      expect(DsSize.maxPageWidth, 1200);
      expect(DsSize.railWidth, 80);
      expect(DsSize.masterPaneWidth, 380);
    });
  });

  group('Dashboard shell', () {
    testWidgets('landscape tablet: NavigationRail, no bottom nav', (tester) async {
      await _pumpApp(tester, _landTablet, _shell(currentIndex: 0, singleVendor: false));
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(DashboardBottomNav), findsNothing);
      // Scan & Go sits above the rail's four destinations.
      expect(find.byKey(const ValueKey('rail-scan-and-go')), findsOneWidget);
      // minWidth is DsSize.railWidth; the test font's square glyphs make long labels a bit wider.
      final railWidth = tester.getSize(find.byType(NavigationRail)).width;
      expect(railWidth, greaterThanOrEqualTo(DsSize.railWidth));
      expect(railWidth, lessThanOrEqualTo(DsSize.railWidth + 24));
      expect(tester.takeException(), isNull);
    });

    // Keyboard up on a short landscape tablet: the rail scrolls instead of overflowing.
    for (final (keyboard, scrolls) in [(0.0, false), (440.0, true), (540.0, true)]) {
      testWidgets('rail with a ${keyboard.toInt()}px keyboard: scrolls $scrolls, no overflow', (tester) async {
        tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
        addTearDown(tester.view.resetViewInsets);
        await _pumpApp(tester, _landTablet, _shell(currentIndex: 0, singleVendor: false));
        expect(tester.takeException(), isNull);
        expect(find.byKey(const ValueKey('dashboard-rail-scroll')), scrolls ? findsOneWidget : findsNothing);
        expect(find.byKey(const ValueKey('rail-scan-and-go')), findsOneWidget);
        final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
        expect(rail.labelType, NavigationRailLabelType.all);
        expect(rail.destinations, hasLength(4));
      });
    }

    for (final size in [_portTablet, _phone, _phoneLandscape]) {
      testWidgets('$size: bottom nav, no rail', (tester) async {
        await _pumpApp(tester, size, _shell(currentIndex: 1, singleVendor: false));
        expect(find.byType(DashboardBottomNav), findsOneWidget);
        expect(find.byType(NavigationRail), findsNothing);
        expect(tester.widget<DashboardBottomNav>(find.byType(DashboardBottomNav)).currentIndex, 1);
        expect(tester.takeException(), isNull);
      });
    }

    for (final single in [true, false]) {
      testWidgets('rail index mapping (${single ? 'single' : 'multi'} vendor)', (tester) async {
        final taps = <int>[];
        // My Orders is shell branch 4: single vendor highlights item 2 ("My Orders"), multi vendor Account (3).
        await _pumpApp(
          tester,
          _landTablet,
          _shell(currentIndex: dashboardNavIndex(4, singleVendor: single), singleVendor: single, onSelect: taps.add),
        );
        final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
        expect(rail.destinations, hasLength(4));
        expect(rail.selectedIndex, single ? 2 : 3);
        expect(find.text('Home'), findsOneWidget);
        expect(find.text('Markets'), findsOneWidget);
        expect(find.text(single ? 'My Orders' : 'Stores'), findsOneWidget);
        expect(find.text('Account'), findsOneWidget);
        for (var i = 0; i < 4; i++) {
          expect(dashboardNavIndex(i, singleVendor: single), i);
        }
        await tester.tap(find.text('Markets'));
        await tester.tap(find.text(single ? 'My Orders' : 'Stores'));
        expect(taps, [1, 2]);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('dark rail and bottom nav lay out without overflow', (tester) async {
      for (final size in [_landTablet, _portTablet, _phone]) {
        await _pumpApp(tester, size, _shell(currentIndex: 3, singleVendor: true), brightness: Brightness.dark);
        expect(tester.takeException(), isNull, reason: '$size');
      }
    });
  });

  group('DsLayout columns', () {
    testWidgets('columns(): phone count on phones, tablet below 840, wide from 840', (tester) async {
      for (final (size, expected) in [
        (_phone, 2),
        (_phoneLandscape, 2),
        (_portTablet, 3),
        (_landTablet, 4),
      ]) {
        late int cols;
        late int inPane;
        await _pumpApp(tester, size, Builder(builder: (c) {
          cols = DsLayout.columns(c, phone: 2, tablet: 3, wide: 4);
          inPane = DsLayout.columns(c, phone: 2, tablet: 3, wide: 4, width: 600);
          return const SizedBox();
        }));
        expect(cols, expected, reason: '$size');
        expect(inPane, size.shortestSide < 600 ? 2 : 3, reason: 'a 600dp pane on $size');
      }
    });

    testWidgets('columns() falls back to the next smaller count', (tester) async {
      late int cols;
      await _pumpApp(tester, _landTablet, Builder(builder: (c) {
        cols = DsLayout.columns(c, phone: 2, tablet: 3);
        return const SizedBox();
      }));
      expect(cols, 3);
    });

    test('gridColumnsFor() fits tiles in a width', () {
      expect(DsLayout.gridColumnsFor(380, 160), 2); // (380+12)/(160+12) = 2.28
      expect(DsLayout.gridColumnsFor(768, 160), 4);
      expect(DsLayout.gridColumnsFor(1168, 160), 6);
      expect(DsLayout.gridColumnsFor(1168, 160, max: 4), 4);
      expect(DsLayout.gridColumnsFor(100, 160), 1);
      expect(DsLayout.gridColumnsFor(100, 160, min: 2), 2);
      expect(DsLayout.gridColumnsFor(0, 160), 1);
    });

    testWidgets('capFor(): full width on phones, the cap on tablets', (tester) async {
      late double phone;
      late double tablet;
      await _pumpApp(tester, _phone, Builder(builder: (c) {
        phone = DsLayout.capFor(c, tablet: DsSize.maxPageWidth);
        return const SizedBox();
      }));
      await _pumpApp(tester, _portTablet, Builder(builder: (c) {
        tablet = DsLayout.capFor(c, tablet: DsSize.maxPageWidth);
        return const SizedBox();
      }));
      expect(phone, double.infinity);
      expect(tablet, DsSize.maxPageWidth);
    });
  });

  group('DsTwoPane', () {
    Widget twoPane({Widget? detail}) => Scaffold(
          body: DsTwoPane(
            master: const Center(child: Text('master')),
            detail: detail,
            placeholder: const Center(child: Text('pick one')),
          ),
        );

    testWidgets('landscape tablet: master (380dp) + divider + detail', (tester) async {
      await _pumpApp(tester, _landTablet, twoPane(detail: const Center(child: Text('detail'))));
      expect(find.text('master'), findsOneWidget);
      expect(find.text('detail'), findsOneWidget);
      expect(find.byType(VerticalDivider), findsOneWidget);
      final masterBox = find.ancestor(of: find.text('master'), matching: find.byType(SizedBox)).first;
      expect(tester.getSize(masterBox).width, DsSize.masterPaneWidth);
      expect(tester.takeException(), isNull);
    });

    testWidgets('landscape tablet with nothing selected shows the placeholder', (tester) async {
      await _pumpApp(tester, _landTablet, twoPane());
      expect(find.text('pick one'), findsOneWidget);
    });

    for (final size in [_portTablet, _phone, _phoneLandscape]) {
      testWidgets('$size: master only', (tester) async {
        await _pumpApp(tester, size, twoPane(detail: const Text('detail')));
        expect(find.text('master'), findsOneWidget);
        expect(find.text('detail'), findsNothing);
        expect(find.text('pick one'), findsNothing);
        expect(find.byType(VerticalDivider), findsNothing);
      });
    }
  });

  group('Adaptive sheets', () {
    Widget launcher() => Scaffold(
          body: Center(
            child: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showDsSheet<void>(
                  context,
                  builder: (_) => DsSheet(
                    title: 'Pick a slot',
                    showClose: true,
                    child: ListView(
                      shrinkWrap: true,
                      children: [for (var i = 0; i < 30; i++) ListTile(title: Text('Slot $i'))],
                    ),
                  ),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        );

    for (final size in [_landTablet, _portTablet]) {
      testWidgets('$size: showDsSheet opens a centred dialog (max 560 wide, 85% high)', (tester) async {
        await _pumpApp(tester, size, launcher());
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        expect(find.byType(DsSheetDialog), findsOneWidget);
        expect(find.byType(BottomSheet), findsNothing);
        expect(find.text('Pick a slot'), findsOneWidget);
        final sheet = tester.getSize(find.byType(DsSheet));
        expect(sheet.width, lessThanOrEqualTo(DsSheetDialog.centerMaxWidth));
        expect(sheet.height, lessThanOrEqualTo(size.height * DsSheetDialog.heightFactor + 0.5));
        final center = tester.getCenter(find.byType(DsSheet));
        expect((center.dx - size.width / 2).abs(), lessThan(1));
        expect(tester.takeException(), isNull);
        await tester.tap(find.byTooltip('Close'));
        await tester.pumpAndSettle();
        expect(find.byType(DsSheetDialog), findsNothing);
      });
    }

    for (final size in [_phone, _phoneLandscape]) {
      testWidgets('$size: showDsSheet stays a bottom sheet', (tester) async {
        await _pumpApp(tester, size, launcher());
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        expect(find.byType(BottomSheet), findsOneWidget);
        expect(find.byType(DsSheetDialog), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('side placement fills the height at the end edge', (tester) async {
      await _pumpApp(
        tester,
        _landTablet,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showDsDialogSheet<void>(
                context,
                placement: DsSheetPlacement.side,
                showClose: true,
                builder: (_) => const Column(children: [Text('Filters'), Expanded(child: Placeholder())]),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      final rect = tester.getRect(find.byType(DsSheetDialog).first);
      expect(find.text('Filters'), findsOneWidget);
      final panel = tester.getRect(find.byType(Placeholder));
      expect(panel.right, greaterThan(_landTablet.width - 40));
      expect(rect.height, greaterThan(700));
      expect(find.byTooltip('Close'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('content in the dialog sees a phone-sized MediaQuery and no drag handle', (tester) async {
      late Size seen;
      await _pumpApp(
        tester,
        _landTablet,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showDsSheet<void>(
                context,
                builder: (c) {
                  seen = MediaQuery.sizeOf(c);
                  return const DsSheet(title: 'T', child: SizedBox(height: 100));
                },
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(seen.width, lessThanOrEqualTo(DsSheetDialog.centerMaxWidth));
      // The 40x4 drag handle is phone-only.
      expect(
        find.byWidgetPredicate((w) => w is Container && w.constraints?.maxWidth == 40 && w.constraints?.maxHeight == 4),
        findsNothing,
      );
    });
  });

  group('ScreenUtil design size', () {
    testWidgets('phones keep 360x690; tablets use their real size (scale 1.0)', (tester) async {
      for (final (size, expected) in [
        (_phone, ScreenUtil.defaultSize),
        (_phoneLandscape, ScreenUtil.defaultSize),
        (_portTablet, _portTablet),
        (_landTablet, _landTablet),
      ]) {
        late Size design;
        late double w;
        await _pumpApp(tester, size, Builder(builder: (c) {
          design = screenUtilDesignSize(c);
          w = 100.w;
          return const SizedBox();
        }));
        expect(design, expected, reason: '$size');
        if (size.shortestSide >= 600) expect(w, closeTo(100, 0.01), reason: '.w is plain dp on $size');
      }
    });
  });
}
