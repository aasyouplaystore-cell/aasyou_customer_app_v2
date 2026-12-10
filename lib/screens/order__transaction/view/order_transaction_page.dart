//



// order_transaction_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:aasyou/utils/widgets/custom_circular_progress_indicator.dart';
import 'package:aasyou/utils/widgets/custom_refresh_indicator.dart';
import 'package:aasyou/utils/widgets/custom_scaffold/custom_scaffold.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import '../../wallet_page/widgets/empty_transaction_widget.dart';
import '../bloc/order_transactions/order_transactions_bloc.dart';
import '../widgets/order_transaction_card.dart';

class OrderTransactionPage extends StatefulWidget {
  const OrderTransactionPage({super.key});

  @override
  State<OrderTransactionPage> createState() => _OrderTransactionPageState();
}

class _OrderTransactionPageState extends State<OrderTransactionPage> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedPaymentStatus;

  final List<String> paymentStatuses = [
    '', // All
    'completed',
    'pending',
    'failed',
  ];

  @override
  void initState() {
    super.initState();
    context.read<OrderTransactionsBloc>().add(FetchOrderTransactions());
  }

  void _applyFilter() {
    context.read<OrderTransactionsBloc>().add(UpdateFilter(
      search: _searchController.text.trim().isEmpty ? null : _searchController.text.trim(),
      paymentStatus: _selectedPaymentStatus?.isEmpty == true ? null : _selectedPaymentStatus,
    ));
  }

  String _statusLabel(AppLocalizations l10n, String status) {
    switch (status) {
      case 'completed':
        return l10n.ordPayStatusCompleted;
      case 'pending':
        return l10n.ordStatusPending;
      case 'failed':
        return l10n.failed;
      default:
        return status;
    }
  }

  /// Widest the search pill gets on a tablet: the card column of the list below
  /// ([DsLayout.pageInsets] = a centred [DsSize.maxContentWidth] column with 16dp padding).
  static const double tabletSearchMaxWidth = DsSize.maxContentWidth - 2 * DsSpace.lg;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tablet = context.isTablet;
    final search = DsSearchField(
      controller: _searchController,
      hint: l10n.ordSearchTransactionsHint,
      fillColor: context.ds.bg,
      onSubmitted: (_) => _applyFilter(),
    );
    // Phones: the chips start at the 16dp page edge as before. Tablets: the search pill and the chips
    // line up with the centred card column instead of running edge to edge.
    final chipsSide = tablet ? DsLayout.sidePadding(context) : DsSpace.lg;
    return CustomScaffold(
      showViewCart: false,
      backgroundColor: context.ds.bg,
      appBar: DsSubPageBar(
        title: l10n.transactions,
        bottom: tablet
            ? Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: tabletSearchMaxWidth),
                  child: search,
                ),
              )
            : search,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Status filter
          SizedBox(
            height: 52,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(
                  horizontal: chipsSide, vertical: DsSpace.sm + 2),
              itemCount: paymentStatuses.length,
              separatorBuilder: (_, __) => const SizedBox(width: DsSpace.sm),
              itemBuilder: (context, index) {
                final status = paymentStatuses[index];
                final value = status.isEmpty ? null : status;
                return DsPillChip(
                  label: status.isEmpty ? l10n.all : _statusLabel(l10n, status),
                  selected: _selectedPaymentStatus == value,
                  onTap: () {
                    setState(() {
                      _selectedPaymentStatus = value;
                    });
                    _applyFilter();
                  },
                );
              },
            ),
          ),

          // Main Content
          Expanded(
            child: BlocBuilder<OrderTransactionsBloc, OrderTransactionsState>(
              builder: (context, state) {
                if (state is OrderTransactionsLoading) {
                  return const Center(child: DsLoader());
                }

                if (state is OrderTransactionsFailure) {
                  return EmptyTransactionsState(
                    onRetry: () => context.read<OrderTransactionsBloc>().add(
                      FetchOrderTransactions(
                        search: _searchController.text.trim(),
                        paymentStatus: _selectedPaymentStatus,
                      ),
                    ),
                  );
                }

                if (state is OrderTransactionsLoaded) {
                  if (state.transactions.isEmpty) {
                    return EmptyTransactionsState(
                      onRetry: _applyFilter,
                    );
                  }

                  return CustomRefreshIndicator(
                    onRefresh: () async => _applyFilter(),
                    child: NotificationListener<ScrollNotification>(
                      onNotification: (scrollInfo) {
                        if (scrollInfo is ScrollUpdateNotification &&
                            !state.hasReachedMax &&
                            scrollInfo.metrics.pixels >= scrollInfo.metrics.maxScrollExtent - 50) {
                          context.read<OrderTransactionsBloc>().add(FetchMoreOrderTransactions());
                        }
                        return false;
                      },
                      child: ListView.builder(
                        padding: DsLayout.pageInsets(context, top: DsSpace.sm, bottom: DsSpace.xxl),
                        itemCount: state.hasReachedMax
                            ? state.transactions.length
                            : state.transactions.length + 1,
                        itemBuilder: (context, index) {
                          if (index >= state.transactions.length) {
                            return const SizedBox(
                              height: 50,
                              child: Center(child: CustomCircularProgressIndicator()),
                            );
                          }

                          return OrderTransactionCard(
                            transaction: state.transactions[index],
                          );
                        },
                      ),
                    ),
                  );
                }

                return const SizedBox();
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}