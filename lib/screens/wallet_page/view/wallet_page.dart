import 'package:flutter/material.dart';
import 'package:aasyou/screens/wallet_page/bloc/wallect_transactions/wallet_transactions_bloc.dart';
import 'package:aasyou/screens/wallet_page/view/transaction_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/config/helper.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/screens/wallet_page/bloc/user_wallet/user_wallet_bloc.dart';
import 'package:aasyou/utils/widgets/custom_scaffold/custom_scaffold.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/widgets/ds/ds_l10n.dart';
import 'dart:math' as math;

class WalletPage extends StatefulWidget {
  const WalletPage({super.key});

  @override
  State<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage> with TickerProviderStateMixin {
  late AnimationController _refreshController;
  late Animation<double> _spinAnimation;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    context.read<UserWalletBloc>().add(FetchUserWallet());

    // The refresh icon turns once while the balance is fetched again.
    _refreshController = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    );

    _spinAnimation = Tween<double>(begin: 0, end: 2 * math.pi).animate(
      CurvedAnimation(parent: _refreshController, curve: Curves.easeInOut),
    );

    _refreshController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _refreshController.reset();
        setState(() => _isRefreshing = false);
      }
    });
  }

  @override
  void dispose() {
    _refreshController.dispose();
    super.dispose();
  }

  void _refreshBalance() {
    if (_isRefreshing) return;

    setState(() => _isRefreshing = true);
    _refreshController.forward();

    // Call API to refresh balance
    context.read<UserWalletBloc>().add(FetchUserWallet());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ds = context.ds;

    return CustomScaffold(
      backgroundColor: ds.bg,
      showViewCart: false,
      appBar: DsSubPageBar(title: l10n.wallet),
      body: context.isExpanded
          ? _buildTwoPane(context)
          : ListView(
              padding: DsLayout.pageInsets(context,
                  top: DsSpace.lg, bottom: DsSpace.xxl),
              children: [
                _buildBalanceCard(context),
                const SizedBox(height: DsSpace.lg),
                _buildTransactionsRow(context),
              ],
            ),
    );
  }

  /// Landscape tablet: the balance card on the left, the transactions list on the right (the same
  /// page the "View transactions" row opens, with its own bloc like its route).
  Widget _buildTwoPane(BuildContext context) {
    return DsTwoPane(
      key: const Key('wallet-two-pane'),
      master: ListView(
        padding: const EdgeInsets.all(DsSpace.lg),
        children: [_buildBalanceCard(context)],
      ),
      detail: BlocProvider(
        create: (_) => WalletTransactionsBloc(),
        child: const TransactionPage(embedded: true),
      ),
    );
  }

  Widget _buildBalanceCard(BuildContext context) {
    final l10n = context.l10n;
    final ds = context.ds;

    return DsCard(
      padding: const EdgeInsets.all(DsSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration:
                    BoxDecoration(color: ds.brandSoft, shape: BoxShape.circle),
                child: Icon(TablerIcons.wallet, size: 22, color: ds.onBrandSoft),
              ),
              const SizedBox(width: DsSpace.md),
              Expanded(
                child: Text(l10n.balance, style: DsText.cardTitle(ds)),
              ),
              // Tap to refresh the balance.
              IconButton(
                tooltip: l10n.acctRefreshBalance,
                onPressed: _refreshBalance,
                icon: AnimatedBuilder(
                  animation: _spinAnimation,
                  builder: (context, child) => Transform.rotate(
                    angle: _spinAnimation.value,
                    child: child,
                  ),
                  child: Icon(Icons.refresh_rounded, color: ds.brandText),
                ),
              ),
            ],
          ),
          const SizedBox(height: DsSpace.md),
          BlocBuilder<UserWalletBloc, UserWalletState>(
            builder: (BuildContext context, UserWalletState state) {
              if (state is UserWalletLoaded) {
                final raw = state.userWallet.first.balance ?? '0.00';
                final value = double.tryParse(raw.replaceAll(',', ''));
                if (value == null) {
                  return Text(raw, style: _balanceStyle(ds));
                }
                return DsAmountText(
                  amount: value,
                  showSign: false,
                  currencySymbol: AppHelpers.currency,
                  style: _balanceStyle(ds),
                );
              }
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 6),
                child: DsSkeleton(width: 160, height: 36),
              );
            },
          ),
          const SizedBox(height: DsSpace.xs),
          Text(l10n.acctWalletBalanceHint, style: DsText.subtitle(ds)),
          const SizedBox(height: DsSpace.xl),
          DsButton(
            label: l10n.addMoney,
            icon: Icons.add_rounded,
            onPressed: () => GoRouter.of(context).push(AppRoutes.addMoney),
          ),
        ],
      ),
    );
  }

  TextStyle _balanceStyle(DsPalette ds) => DsText.stat(ds).copyWith(
        fontSize: 36,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
      );

  Widget _buildTransactionsRow(BuildContext context) {
    final l10n = context.l10n;
    return DsSettingsGroup(
      children: [
        DsSettingsTile(
          icon: TablerIcons.notebook,
          title: l10n.viewTransactions,
          // Navigate to transactions page
          onTap: () => GoRouter.of(context).push(AppRoutes.transactions),
        ),
      ],
    );
  }
}
