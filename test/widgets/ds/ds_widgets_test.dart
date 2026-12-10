import 'package:aasyou/config/theme.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Vendor redesign design-system widgets (lib/widgets/ds): each renders in light and dark, exposes a
// semantics label, has tap targets of at least 48dp (Flutter's Android tap-target guideline), passes the
// text-contrast guideline and calls its callback.

Future<void> pumpDs(WidgetTester tester, Widget child, Brightness brightness, {Widget? fab}) async {
  tester.view.physicalSize = const Size(412 * 2, 915 * 2);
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
      home: Scaffold(
        floatingActionButton: fab,
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        body: SafeArea(
          child: SingleChildScrollView(padding: const EdgeInsets.all(16), child: child),
        ),
      ),
    ),
  );
  await tester.pump();
}

/// Flutter's accessibility guidelines on whatever is on screen.
Future<void> expectAccessible(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

void main() {
  for (final b in Brightness.values) {
    final mode = b.name;

    group('DsCard ($mode)', () {
      testWidgets('renders on the surface colour, tappable as a labelled button', (tester) async {
        final handle = tester.ensureSemantics();
        var taps = 0;
        await pumpDs(tester, DsCard(onTap: () => taps++, semanticLabel: 'Order 3021', child: const Text('Order #3021')), b);
        expect(find.text('Order #3021'), findsOneWidget);
        expect(tester.getSemantics(find.bySemanticsLabel(RegExp('Order 3021'))),
            containsSemantics(isButton: true, hasTapAction: true));
        final material = tester.widget<Material>(find.descendant(of: find.byType(DsCard), matching: find.byType(Material)));
        expect(material.color, DsPalette.of(b).surface);
        await tester.tap(find.text('Order #3021'));
        expect(taps, 1);
        await expectAccessible(tester);
        handle.dispose();
      });
    });

    group('DsSectionHeader ($mode)', () {
      testWidgets('title is a header; View All is a 48dp button named after the section', (tester) async {
        final handle = tester.ensureSemantics();
        var taps = 0;
        await pumpDs(tester, DsSectionHeader(title: 'Money', onViewAll: () => taps++), b);
        expect(tester.getSemantics(find.text('Money')), containsSemantics(isHeader: true));
        final link = find.bySemanticsLabel('View all, Money');
        expect(tester.getSemantics(link), containsSemantics(isButton: true, hasTapAction: true));
        expect(tester.getSize(link).height, greaterThanOrEqualTo(48));
        await tester.tap(find.text('View all'));
        expect(taps, 1);
        await expectAccessible(tester);
        handle.dispose();
      });

      testWidgets('no link without onViewAll', (tester) async {
        await pumpDs(tester, const DsSectionHeader(title: 'Money'), b);
        expect(find.text('View all'), findsNothing);
      });
    });

    group('DsActionCircle / DsActionRow ($mode)', () {
      testWidgets('four filled brand circles with white icons and 2-line labels, each a button', (tester) async {
        final handle = tester.ensureSemantics();
        final tapped = <String>[];
        final labels = ['New Bill', 'Scan / Receive', 'Add Product', 'Orders and returns with a long name'];
        await pumpDs(
          tester,
          DsActionRow(
            actions: [
              for (final l in labels) DsActionCircle(icon: Icons.receipt_long_outlined, label: l, onTap: () => tapped.add(l)),
            ],
          ),
          b,
        );
        expect(tester.takeException(), isNull);
        final ds = DsPalette.of(b);
        final circles = tester.widgetList<Container>(find.byWidgetPredicate(
          (w) => w is Container && w.decoration is BoxDecoration && (w.decoration as BoxDecoration).shape == BoxShape.circle,
        ));
        expect(circles.length, 4);
        expect(circles.every((c) => (c.decoration as BoxDecoration).color == ds.brand), isTrue);
        expect(tester.widget<Icon>(find.byIcon(Icons.receipt_long_outlined).first).color, ds.onBrand);
        for (final l in labels) {
          expect(tester.getSemantics(find.bySemanticsLabel(l)), containsSemantics(isButton: true, hasTapAction: true));
        }
        await tester.tap(find.text('Add Product'));
        expect(tapped, ['Add Product']);
        await expectAccessible(tester);
        handle.dispose();
      });
    });

    group('DsIconGrid ($mode)', () {
      testWidgets('4 per row in a card, brand line icons, title + View All', (tester) async {
        final handle = tester.ensureSemantics();
        final tapped = <String>[];
        final names = ['Wallet', 'Earnings', 'Settlements', 'Khata', 'Rider cash', 'Subscription'];
        await pumpDs(
          tester,
          DsIconGrid(
            title: 'Money',
            onViewAll: () => tapped.add('all'),
            items: [for (final n in names) DsGridItem(icon: Icons.account_balance_wallet_outlined, label: n, onTap: () => tapped.add(n))],
          ),
          b,
        );
        expect(find.byType(DsCard), findsOneWidget);
        // Two rows: 4 + 2 (padded with empty cells).
        final rowTops = {for (final n in names) tester.getTopLeft(find.text(n)).dy.round()};
        expect(rowTops.length, 2);
        expect(tester.widget<Icon>(find.byIcon(Icons.account_balance_wallet_outlined).first).color, DsPalette.of(b).brandText);
        expect(tester.getSemantics(find.bySemanticsLabel('Khata')), containsSemantics(isButton: true, hasTapAction: true));
        await tester.tap(find.text('Khata'));
        await tester.tap(find.text('View all'));
        expect(tapped, ['Khata', 'all']);
        await expectAccessible(tester);
        handle.dispose();
      });
    });

    group('DsPillChip ($mode)', () {
      testWidgets('outlined pill; selected = soft fill + tick + selected semantics; 48dp tap area', (tester) async {
        final handle = tester.ensureSemantics();
        var taps = 0;
        await pumpDs(
          tester,
          Wrap(
            spacing: 8,
            children: [
              DsPillChip(label: 'All', selected: true, onTap: () {}),
              DsPillChip(label: 'Pending', icon: Icons.schedule, onTap: () => taps++),
            ],
          ),
          b,
        );
        final ds = DsPalette.of(b);
        expect(tester.getSemantics(find.bySemanticsLabel('All')),
            containsSemantics(isButton: true, isSelected: true, hasSelectedState: true, hasTapAction: true));
        expect(tester.getSemantics(find.bySemanticsLabel('Pending')), containsSemantics(isSelected: false));
        expect(find.byIcon(Icons.check), findsOneWidget);
        final selectedPill = tester.widget<Material>(find.ancestor(of: find.text('All'), matching: find.byType(Material)).first);
        expect(selectedPill.color, ds.brandSoft);
        final pending = find.bySemanticsLabel('Pending');
        expect(tester.getSize(pending).height, greaterThanOrEqualTo(48));
        // A tap just above the 36dp pill, inside the 48dp area, still counts.
        final box = tester.getRect(pending);
        await tester.tapAt(Offset(box.center.dx, box.top + 2));
        await tester.tap(find.text('Pending'));
        expect(taps, 2);
        await expectAccessible(tester);
        handle.dispose();
      });
    });

    group('DsSearchField ($mode)', () {
      testWidgets('with only onTap it is a read-only button named by the hint', (tester) async {
        final handle = tester.ensureSemantics();
        var taps = 0;
        await pumpDs(tester, DsSearchField(hint: 'Search orders', onTap: () => taps++), b);
        expect(tester.getSemantics(find.bySemanticsLabel('Search orders')), containsSemantics(isButton: true));
        expect(tester.getSize(find.byType(TextField)).height, greaterThanOrEqualTo(48));
        await tester.tap(find.byType(TextField));
        expect(taps, 1);
        await expectAccessible(tester);
        handle.dispose();
      });

      testWidgets('as a field it takes text; the default hint is localised "Search"', (tester) async {
        final typed = <String>[];
        await pumpDs(tester, DsSearchField(onChanged: typed.add), b);
        expect(find.text('Search'), findsOneWidget);
        await tester.enterText(find.byType(TextField), 'atta');
        expect(typed.last, 'atta');
      });
    });

    group('DsTopBar ($mode)', () {
      testWidgets('avatar · search · bell with unread badge, all 48dp and labelled', (tester) async {
        final handle = tester.ensureSemantics();
        final tapped = <String>[];
        await pumpDs(
          tester,
          DsTopBar(
            avatarSemanticLabel: 'Shop QR',
            onAvatarTap: () => tapped.add('avatar'),
            searchHint: 'Search orders, products',
            onSearchTap: () => tapped.add('search'),
            notificationCount: 3,
            onNotificationsTap: () => tapped.add('bell'),
          ),
          b,
        );
        expect(find.text('3'), findsOneWidget);
        final bell = find.bySemanticsLabel('Notifications, 3 unread');
        expect(tester.getSemantics(bell), containsSemantics(isButton: true, hasTapAction: true));
        expect(tester.getSize(find.bySemanticsLabel('Shop QR')), const Size(48, 48));
        await tester.tap(find.bySemanticsLabel('Shop QR'));
        await tester.tap(find.byType(TextField));
        await tester.tap(bell);
        expect(tapped, ['avatar', 'search', 'bell']);
        await expectAccessible(tester);
        handle.dispose();
      });

      testWidgets('99+ above 99 unread; no badge at 0', (tester) async {
        await pumpDs(tester, DsTopBar(avatarSemanticLabel: 'Shop', notificationCount: 120, onNotificationsTap: () {}), b);
        expect(find.text('99+'), findsOneWidget);
        await pumpDs(tester, DsTopBar(avatarSemanticLabel: 'Shop', onNotificationsTap: () {}), b);
        expect(find.bySemanticsLabel('Notifications'), findsOneWidget);
        expect(find.text('0'), findsNothing);
      });
    });

    group('DsSettingsTile / DsSettingsGroup ($mode)', () {
      testWidgets('tiles in one card with inset dividers; title+subtitle read as one button', (tester) async {
        final handle = tester.ensureSemantics();
        final tapped = <String>[];
        await pumpDs(
          tester,
          DsSettingsGroup(
            title: 'Settings',
            children: [
              DsSettingsTile(icon: Icons.account_balance_wallet_outlined, title: 'Wallet', subtitle: 'Balance & withdrawals', onTap: () => tapped.add('wallet')),
              DsSettingsTile(icon: Icons.store_outlined, title: 'Stores', tag: 'New', onTap: () => tapped.add('stores')),
              DsSettingsTile(icon: Icons.logout, title: 'Logout', destructive: true, onTap: () => tapped.add('logout')),
            ],
          ),
          b,
        );
        final ds = DsPalette.of(b);
        expect(find.byType(DsCard), findsOneWidget);
        expect(find.byType(Divider), findsNWidgets(2));
        expect(tester.widget<Divider>(find.byType(Divider).first).indent, DsSettingsTile.textInset);
        expect(tester.getSemantics(find.text('Settings')), containsSemantics(isHeader: true));
        expect(tester.getSemantics(find.text('Wallet')),
            containsSemantics(label: 'Wallet\nBalance & withdrawals', isButton: true, hasTapAction: true));
        expect(tester.widget<Text>(find.text('Logout')).style!.color, ds.error);
        expect(find.byIcon(Icons.chevron_right_rounded), findsNWidgets(3));
        await tester.tap(find.text('Stores'));
        expect(tapped, ['stores']);
        await expectAccessible(tester);
        handle.dispose();
      });
    });

    group('DsStatusCard ($mode)', () {
      testWidgets('tinted by tone with a chevron; read as one button', (tester) async {
        final handle = tester.ensureSemantics();
        var taps = 0;
        await pumpDs(
          tester,
          Column(
            children: [
              DsStatusCard(icon: Icons.badge_outlined, title: 'Finish KYC', subtitle: 'Upload PAN to get payouts', tone: DsTone.warning, onTap: () => taps++),
              const SizedBox(height: 8),
              const DsStatusCard(icon: Icons.local_offer_outlined, title: 'Offer live', subtitle: '10% off on Atta'),
            ],
          ),
          b,
        );
        final ds = DsPalette.of(b);
        final material = tester.widget<Material>(find.ancestor(of: find.text('Finish KYC'), matching: find.byType(Material)).first);
        expect(material.color, ds.warningSoft);
        expect(tester.getSemantics(find.text('Finish KYC')),
            containsSemantics(label: 'Finish KYC\nUpload PAN to get payouts', isButton: true));
        expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
        await tester.tap(find.text('Finish KYC'));
        expect(taps, 1);
        await expectAccessible(tester);
        handle.dispose();
      });
    });

    group('DsEmptyState ($mode)', () {
      testWidgets('icon circle, one friendly line, optional action', (tester) async {
        final handle = tester.ensureSemantics();
        var taps = 0;
        await pumpDs(
          tester,
          DsEmptyState(title: 'No orders yet', message: 'New orders show up here.', actionLabel: 'Refresh', onAction: () => taps++),
          b,
        );
        expect(find.text('No orders yet'), findsOneWidget);
        expect(find.text('New orders show up here.'), findsOneWidget);
        await tester.tap(find.text('Refresh'));
        expect(taps, 1);
        await expectAccessible(tester);
        handle.dispose();
      });
    });

    group('DsStatTile ($mode)', () {
      testWidgets('label, value and coloured caption read as one item', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpDs(
          tester,
          const DsStatTile(label: "Today's sales", value: '₹4,820', caption: '+12% vs yesterday', captionTone: DsTone.success, icon: Icons.show_chart),
          b,
        );
        expect(tester.getSemantics(find.text('₹4,820')),
            containsSemantics(label: "Today's sales\n₹4,820\n+12% vs yesterday"));
        expect(tester.widget<Text>(find.text('+12% vs yesterday')).style!.color, DsPalette.of(b).success);
        await expectAccessible(tester);
        handle.dispose();
      });
    });

    group('DsFloatingPillButton ($mode)', () {
      testWidgets('bottom-centre brand pill, 56dp, labelled button', (tester) async {
        final handle = tester.ensureSemantics();
        var taps = 0;
        await pumpDs(
          tester,
          const Text('content'),
          b,
          fab: DsFloatingPillButton(icon: Icons.qr_code_scanner, label: 'New Bill', onPressed: () => taps++),
        );
        final pill = find.bySemanticsLabel('New Bill');
        expect(tester.getSemantics(pill), containsSemantics(isButton: true, hasTapAction: true));
        final rect = tester.getRect(pill);
        expect(rect.height, greaterThanOrEqualTo(56));
        expect(rect.center.dx, closeTo(412 / 2, 1));
        expect(rect.bottom, greaterThan(915 - 120));
        await tester.tap(pill);
        expect(taps, 1);
        expect(DsFloatingPillButton.reservedHeight, greaterThanOrEqualTo(56 + 16));
        await expectAccessible(tester);
        handle.dispose();
      });
    });

    group('DsAmountText ($mode)', () {
      testWidgets('credit green with +, debit dark with minus; semantics use a plain hyphen', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpDs(
          tester,
          const Column(children: [DsAmountText(amount: 1200), DsAmountText(amount: 500, isCredit: false)]),
          b,
        );
        final ds = DsPalette.of(b);
        expect(tester.widget<Text>(find.text('+₹1,200.00')).style!.color, ds.success);
        expect(tester.widget<Text>(find.text('−₹500.00')).style!.color, ds.textStrong);
        expect(find.bySemanticsLabel('-₹500.00'), findsOneWidget);
        await expectAccessible(tester);
        handle.dispose();
      });
    });
  }

  group('DsAmountText.format', () {
    test('Indian grouping, sign from the value or isCredit, optional sign and decimals', () {
      expect(DsAmountText.format(1234567.5), '+₹12,34,567.50');
      expect(DsAmountText.format(-500), '−₹500.00');
      expect(DsAmountText.format(500, isCredit: false), '−₹500.00');
      expect(DsAmountText.format(12450.5, showSign: false), '₹12,450.50');
      expect(DsAmountText.format(99, decimalDigits: 0), '+₹99');
      expect(DsAmountText.format(0), '+₹0.00');
    });
  });
}
