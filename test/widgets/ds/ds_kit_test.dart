import 'package:aasyou/widgets/ds/ds.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ds_test_support.dart';

// Batch A step 1 ds kit (lib/widgets/ds): every new component renders in light and dark, names itself for
// screen readers, keeps 48dp targets and AA text, and calls back.
void main() {
  test('fill colours keep white text at AA in both themes', () {
    double ratio(Color a, Color b) {
      final la = a.computeLuminance(), lb = b.computeLuminance();
      return ((la > lb ? la : lb) + 0.05) / ((la > lb ? lb : la) + 0.05);
    }

    for (final ds in [DsPalette.light, DsPalette.dark]) {
      for (final fill in [ds.successFill, ds.warningFill, ds.errorFill, ds.brand]) {
        expect(ratio(ds.onBrand, fill), greaterThanOrEqualTo(4.5));
      }
    }
  });

  for (final b in Brightness.values) {
    final mode = b.name;
    final ds = DsPalette.of(b);

    group('DsButton ($mode)', () {
      testWidgets('filled / outline / text / tonal pills are 48dp buttons that call back', (tester) async {
        final handle = tester.ensureSemantics();
        final taps = <String>[];
        await pumpKit(
          tester,
          b,
          child: Column(
            children: [
              DsButton(label: 'Save', onPressed: () => taps.add('save')),
              DsButton(label: 'Cancel', variant: DsButtonVariant.outline, onPressed: () => taps.add('cancel')),
              DsButton(label: 'Skip', variant: DsButtonVariant.text, expand: false, onPressed: () => taps.add('skip')),
              DsButton(label: 'Add', icon: Icons.add, variant: DsButtonVariant.tonal, onPressed: () => taps.add('add')),
              DsButton(label: 'Delete', destructive: true, onPressed: () => taps.add('delete')),
            ],
          ),
        );
        for (final label in ['Save', 'Cancel', 'Skip', 'Add', 'Delete']) {
          await tester.tap(find.text(label));
          expect(tester.getSize(find.ancestor(of: find.text(label), matching: find.byType(TextButton))).height,
              greaterThanOrEqualTo(48));
        }
        expect(taps, ['save', 'cancel', 'skip', 'add', 'delete']);
        final save = tester.widget<TextButton>(find.ancestor(of: find.text('Save'), matching: find.byType(TextButton)));
        expect(save.style!.backgroundColor!.resolve({}), ds.brand);
        final delete =
            tester.widget<TextButton>(find.ancestor(of: find.text('Delete'), matching: find.byType(TextButton)));
        expect(delete.style!.backgroundColor!.resolve({}), ds.errorFill);
        await expectKitAccessible(tester);
        handle.dispose();
      });

      testWidgets('loading shows a spinner, ignores taps and says "Loading"', (tester) async {
        final handle = tester.ensureSemantics();
        var taps = 0;
        await pumpKit(tester, b, child: DsButton(label: 'Save', loading: true, onPressed: () => taps++));
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.text('Save'), findsNothing);
        await tester.tap(find.byType(DsButton));
        expect(taps, 0);
        expect(find.bySemanticsLabel(RegExp(r'^Save, Loading')), findsOneWidget);
        handle.dispose();
      });
    });

    group('DsSubPageBar ($mode)', () {
      testWidgets('white bar, header title, 48dp back with a tooltip, search row below', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpKit(
          tester,
          b,
          home: LaunchPage(
            onPressed: (context) => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => Scaffold(
                  appBar: DsSubPageBar(
                    title: 'Brands',
                    subtitle: 'BRD Super Mart',
                    actions: [IconButton(tooltip: 'Filters', icon: const Icon(Icons.tune), onPressed: () {})],
                    bottom: DsSearchField(hint: 'Search brands', onChanged: (_) {}),
                  ),
                  body: const SizedBox.expand(),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        expect(tester.getSemantics(find.text('Brands')), containsSemantics(isHeader: true));
        expect(find.text('BRD Super Mart'), findsOneWidget);
        expect(find.text('Search brands'), findsOneWidget);
        final back = find.byTooltip('Back');
        expect(back, findsOneWidget);
        expect(tester.getSize(find.ancestor(of: back, matching: find.byType(IconButton))).height, 48);
        final bar = tester.widget<AppBar>(find.byType(AppBar));
        expect(bar.backgroundColor, ds.surface);
        expect(const DsSubPageBar(title: 'x', bottom: SizedBox()).preferredSize.height, 56 + 48 + 16);
        await expectKitAccessible(tester);
        await tester.tap(back);
        await tester.pumpAndSettle();
        expect(find.text('Brands'), findsNothing);
        handle.dispose();
      });
    });

    group('DsTextField ($mode)', () {
      testWidgets('label + required in words, brand 2dp focus outline, validator error', (tester) async {
        final handle = tester.ensureSemantics();
        final key = GlobalKey<FormState>();
        await pumpKit(
          tester,
          b,
          child: Form(
            key: key,
            child: DsTextField(
              label: 'Store name',
              hint: 'e.g. BRD Super Mart',
              helperText: 'Shown to customers',
              isRequired: true,
              validator: (v) => (v ?? '').isEmpty ? 'Enter the store name' : null,
            ),
          ),
        );
        expect(find.bySemanticsLabel(RegExp('Store name, required')), findsWidgets);
        expect(find.text('Shown to customers'), findsOneWidget);
        final field = tester.widget<TextField>(find.byType(TextField));
        final focused = field.decoration!.focusedBorder as OutlineInputBorder;
        expect(focused.borderSide.color, ds.brandText);
        expect(focused.borderSide.width, 2);
        expect(field.decoration!.fillColor, ds.surface);
        expect(key.currentState!.validate(), isFalse);
        await tester.pump();
        expect(find.text('Enter the store name'), findsOneWidget);
        await expectKitAccessible(tester);
        handle.dispose();
      });
    });

    group('DsSelectField / DsSwitchRow / DsFormCard ($mode)', () {
      testWidgets('select field reads "label, value"; switch row toggles; form card titles', (tester) async {
        final handle = tester.ensureSemantics();
        var picks = 0;
        var on = false;
        await pumpKit(
          tester,
          b,
          child: StatefulBuilder(
            builder: (context, setState) => DsFormCard(
              title: 'Basic details',
              subtitle: 'What customers see',
              icon: Icons.store_outlined,
              children: [
                const DsFieldLabel('Tax group', isRequired: true),
                DsSelectField(semanticLabel: 'Tax group', value: 'GST 5%', hint: 'Select', onTap: () => picks++),
                DsSelectField(semanticLabel: 'Unit', hint: 'Select unit', errorText: 'Pick a unit', onTap: () {}),
                DsSwitchGroup(
                  children: [
                    DsSwitchRow(
                      label: 'Self pickup',
                      subtitle: 'Customers collect at the shop',
                      value: on,
                      onChanged: (v) => setState(() => on = v),
                    ),
                  ],
                ),
                const DsHelperText('You can change this later'),
              ],
            ),
          ),
        );
        expect(tester.getSemantics(find.text('Basic details')), containsSemantics(isHeader: true));
        final select = find.bySemanticsLabel('Tax group');
        expect(tester.getSemantics(select), containsSemantics(isButton: true, value: 'GST 5%'));
        await tester.tap(find.text('GST 5%'));
        expect(picks, 1);
        expect(find.text('Pick a unit'), findsOneWidget);
        await tester.tap(find.text('Self pickup'));
        await tester.pump();
        expect(on, isTrue);
        expect(tester.getSize(find.byType(DsSwitchRow)).height, greaterThanOrEqualTo(56));
        await expectKitAccessible(tester);
        handle.dispose();
      });
    });

    group('DsStatusPill / DsEntityCard / DsListHeader ($mode)', () {
      testWidgets('tone pills, record card with a 48dp more menu, header with Add', (tester) async {
        final handle = tester.ensureSemantics();
        final events = <String>[];
        await pumpKit(
          tester,
          b,
          child: Column(
            children: [
              DsListHeader(title: 'Total brands (24)', addLabel: 'Add', onAdd: () => events.add('add')),
              DsEntityCard(
                icon: Icons.sell_outlined,
                title: 'Amul',
                subtitle: 'Dairy and milk products',
                pills: const [
                  DsInfoPill('Active', tone: DsTone.success, icon: Icons.check_circle_outline),
                  DsInfoPill('12 products'),
                  DsInfoPill('Pending', tone: DsTone.warning),
                  DsInfoPill('Rejected', tone: DsTone.error),
                  DsInfoPill('In review', tone: DsTone.brand),
                ],
                footer: 'Updated 2 Dec',
                onTap: () => events.add('open'),
                onEdit: () => events.add('edit'),
                onDelete: () => events.add('delete'),
              ),
              const DsEntitySkeleton(),
            ],
          ),
        );
        expect(tester.getSemantics(find.text('Total brands (24)')), containsSemantics(isHeader: true));
        final pill = tester.widget<Text>(find.text('Active'));
        expect(pill.style!.color, ds.success);
        await tester.tap(find.text('Add'));
        await tester.tap(find.text('Amul'));
        final more = find.byTooltip('More options');
        expect(tester.getSize(find.ancestor(of: more, matching: find.byType(IconButton))).height, 48);
        await tester.tap(more);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500)); // menu open (the skeleton animates forever)
        await tester.tap(find.text('Delete'));
        await tester.pump(const Duration(milliseconds: 400));
        expect(events, ['add', 'open', 'delete']);
        await expectKitAccessible(tester);
        handle.dispose();
      });
    });

    group('DsSheet / DsChoiceRow ($mode)', () {
      testWidgets('sheet has a header title, a 48dp close and choice rows with selected state', (tester) async {
        final handle = tester.ensureSemantics();
        String? picked;
        await pumpKit(
          tester,
          b,
          home: LaunchPage(
            onPressed: (context) => showDsSheet<void>(
              context,
              builder: (context) => DsSheet(
                title: 'Switch store',
                showClose: true,
                footer: DsButton(label: 'Apply', onPressed: () => Navigator.pop(context)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DsChoiceRow(title: 'BRD Super Mart', subtitle: 'Sector 5', selected: true, onTap: () {}),
                    DsChoiceRow(title: 'Kirana Corner', selected: false, onTap: () => picked = 'kirana'),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        expect(tester.getSemantics(find.text('Switch store')), containsSemantics(isHeader: true));
        expect(
          tester.getSemantics(find.text('BRD Super Mart')),
          containsSemantics(isSelected: true, isButton: true, isInMutuallyExclusiveGroup: true),
        );
        final sheet = tester.widget<Material>(
          find.descendant(of: find.byType(DsSheet), matching: find.byType(Material)).first,
        );
        expect(sheet.color, ds.surface);
        await tester.tap(find.text('Kirana Corner'));
        expect(picked, 'kirana');
        expect(tester.getSize(find.ancestor(of: find.byTooltip('Close'), matching: find.byType(IconButton))).height, 48);
        await expectKitAccessible(tester);
        await tester.tap(find.byTooltip('Close'));
        await tester.pumpAndSettle();
        expect(find.text('Switch store'), findsNothing);
        handle.dispose();
      });
    });

    group('DsDialog ($mode)', () {
      testWidgets('confirm dialog resolves true / false and runs the callbacks', (tester) async {
        final handle = tester.ensureSemantics();
        final results = <bool?>[];
        var confirmed = 0;
        await pumpKit(
          tester,
          b,
          home: LaunchPage(
            onPressed: (context) async => results.add(
              await showDsConfirmDialog(
                context,
                title: 'Delete product?',
                message: 'This removes it from your shop.',
                icon: Icons.delete_outline,
                destructive: true,
                confirmLabel: 'Delete',
                onConfirm: () => confirmed++,
              ),
            ),
          ),
        );
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        expect(tester.getSemantics(find.text('Delete product?')), containsSemantics(isHeader: true));
        await expectKitAccessible(tester);
        await tester.tap(find.text('Delete'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(results, [true, false]);
        expect(confirmed, 1);
        handle.dispose();
      });
    });

    group('DsSnackbar ($mode)', () {
      testWidgets('tone fills with white text, an icon per tone and an action', (tester) async {
        var retried = 0;
        await pumpKit(
          tester,
          b,
          home: LaunchPage(
            onPressed: (context) => DsSnackbar.show(
              context,
              message: 'Could not save',
              tone: DsTone.error,
              actionLabel: 'Retry',
              onAction: () => retried++,
            ),
          ),
        );
        await tester.tap(find.text('Open'));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1)); // entrance animation done
        final bar = tester.widget<SnackBar>(find.byType(SnackBar));
        expect(bar.backgroundColor, ds.errorFill);
        expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
        expect(tester.widget<Text>(find.text('Could not save')).style!.color, ds.onBrand);
        await tester.tap(find.text('Retry'));
        expect(retried, 1);
        expect(DsSnackbar.fill(ds, DsTone.success), ds.successFill);
        expect(DsSnackbar.fill(ds, DsTone.warning), ds.warningFill);
      });
    });

    group('DsLoader / DsSkeleton / DsUploadTile ($mode)', () {
      testWidgets('loader announces itself; skeleton is silent; upload tile is a named button', (tester) async {
        final handle = tester.ensureSemantics();
        var uploads = 0;
        var removed = 0;
        await pumpKit(
          tester,
          b,
          child: Column(
            children: [
              const DsLoader(),
              const DsLoader(value: 0.42, showPercentage: true, label: 'Uploading photo'),
              const DsSkeleton(width: 120, height: 16),
              DsUploadTile(hint: 'Upload store logo', onTap: () => uploads++),
              DsUploadTile(
                hint: 'Banner',
                fileName: '/no-such-dir/banner.jpg', // not on disk: the file chip
                onRemove: () => removed++,
              ),
              const DsUploadTile(hint: 'PAN card', fileName: '/docs/pan.pdf', height: 100),
            ],
          ),
        );
        expect(find.bySemanticsLabel('Loading...'), findsOneWidget);
        expect(find.text('42%'), findsOneWidget);
        final upload = find.bySemanticsLabel('Upload store logo, Upload');
        expect(tester.getSemantics(upload), containsSemantics(isButton: true, hasTapAction: true));
        await tester.tap(find.text('Upload store logo'));
        expect(uploads, 1);
        await tester.tap(find.byTooltip('Remove'));
        expect(removed, 1);
        expect(find.text('pan.pdf'), findsOneWidget);
        await expectKitAccessible(tester);
        handle.dispose();
      });
    });

    group('DsContent / DsLayout / DsPage ($mode)', () {
      testWidgets('phones use the full width; tablets get a centred 600dp column', (tester) async {
        Future<double> widthOn(Size size) async {
          await pumpKit(
            tester,
            b,
            size: size,
            home: DsPage(
              appBar: const DsSubPageBar(title: 'Form'),
              bottomBar: DsBottomBar(child: DsButton(label: 'Save', onPressed: () {})),
              body: const SizedBox(key: ValueKey('t'), width: double.infinity, height: 40),
            ),
          );
          expect(tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor, ds.bg);
          return tester.getSize(find.byKey(const ValueKey('t'))).width;
        }

        expect(await widthOn(const Size(412, 915)), 412);
        expect(await widthOn(const Size(1024, 768)), DsSize.maxContentWidth);
        expect(tester.getTopLeft(find.byKey(const ValueKey('t'))).dx, (1024 - 600) / 2);
        // The bottom bar keeps its own height, it does not fill the screen.
        expect(tester.getSize(find.byType(DsBottomBar)).height, lessThan(120));
        final context = tester.element(find.byType(DsPage));
        expect(DsLayout.sidePadding(context), (1024 - 600) / 2 + 16);
        expect(DsLayout.isWide(context), isTrue);
      });
    });
  }
}
