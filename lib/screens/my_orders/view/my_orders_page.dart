import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/config/settings_data_instance.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/screens/my_orders/bloc/get_my_order/get_my_order_bloc.dart';
import 'package:aasyou/screens/my_orders/bloc/get_my_order/get_my_order_event.dart';
import 'package:aasyou/screens/my_orders/bloc/get_my_order/get_my_order_state.dart';
import 'package:aasyou/utils/widgets/custom_circular_progress_indicator.dart';
import 'package:aasyou/utils/widgets/custom_refresh_indicator.dart';
import 'package:aasyou/utils/widgets/custom_scaffold/custom_scaffold.dart';
import 'package:aasyou/utils/widgets/empty_states_page.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import '../../../config/helper.dart';
import '../../../l10n/app_localizations.dart';
import '../model/order_filter_model.dart';
import '../model/order_labels.dart';
import '../widgets/my_order_card.dart';
import '../widgets/order_filter_bottom_sheet.dart';
import '../bloc/order_detail/order_detail_bloc.dart';
import 'order_detail_page.dart';

class MyOrdersPage extends StatefulWidget {
  const MyOrdersPage({super.key});

  @override
  State<MyOrdersPage> createState() => _MyOrdersPageState();
}

class _MyOrdersPageState extends State<MyOrdersPage> {
  OrderFilter _filter = const OrderFilter();

  /// Landscape tablet: the order shown in the detail pane (null = the first one in the list).
  String? _selectedSlug;
  @override
  void initState() {
    super.initState();
    context.read<GetMyOrderBloc>().add(FetchMyOrder());
  }

  void _openFilterSheet() {
    OrderFilterSheet.show(
      context: context,
      dateOptions: SettingsData.instance.system?.dataFilterEnum ?? const [],
      sortOptions: SettingsData.instance.system?.orderStatusEnum ?? const [],
      currentFilter: _filter,
      onApply: (newFilter) {
        setState(() => _filter = newFilter);
        // Optionally re-fetch with filters:
        context.read<GetMyOrderBloc>().add(FetchMyOrder(
              dateFilter: _filter.selectedDateFilter,
              statusSort: _filter.selectedStatusSort,
              billing: _filter.selectedBilling,
            ));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CustomScaffold(
      showViewCart: false,
      title: l10n?.myOrders,
      showAppBar: true,
      backgroundColor: context.ds.bg,
      appBarActions: [
        Stack(
          alignment: Alignment.topRight,
          children: [
            IconButton(
              icon: const Icon(Icons.tune_rounded),
              onPressed: _openFilterSheet,
              tooltip: l10n?.filters ?? 'Filters',
            ),
            if (_filter.hasFilters)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: context.ds.brand,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '${_filter.activeCount}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
      body: BlocBuilder<GetMyOrderBloc, GetMyOrderState>(
        builder: (context, state) {
          final list = _buildList(context, state, l10n);
          // Landscape tablet: orders on the left, the selected order's details on the right (the first
          // order until one is tapped). Phones and portrait tablets keep pushing the detail route.
          if (!DsTwoPane.isActive(context)) {
            return context.isTablet ? DsContent(maxWidth: DsSize.maxFormWidth, child: list) : list;
          }
          final orders = state is GetMyOrderLoaded ? state.myOrderData : const [];
          if (orders.isEmpty) return list;
          final slugs = [for (final o in orders) o.slug];
          final slug = slugs.contains(_selectedSlug) ? _selectedSlug! : orders.first.slug!;
          return DsTwoPane(
            master: list,
            detail: BlocProvider(
              key: ValueKey('order-pane-$slug'),
              create: (_) => OrderDetailBloc(),
              child: OrderDetailPage(orderSlug: slug, embedded: true),
            ),
          );
        },
      ),
    );
  }

  Widget _buildList(BuildContext context, GetMyOrderState state, AppLocalizations? l10n) {
    return Builder(
        builder: (context) {
          if (state is GetMyOrderLoading) {
            return const Center(
              child: CustomCircularProgressIndicator(),
            );
          } else if (state is GetMyOrderLoaded) {
            log('Total Orders ${state.myOrderData.length}');
            if (state.myOrderData.isEmpty && !_filter.hasFilters) {
              return DsEmptyState(
                illustration: ExcludeSemantics(
                  child: Image.asset('assets/images/empty-states/no-product-found.png', height: 160),
                ),
                title: l10n?.noOrdersYet ?? 'No orders yet',
                message: l10n?.noOrdersYetDescription,
              );
            }
            return CustomRefreshIndicator(
              onRefresh: () async {
                context.read<GetMyOrderBloc>().add(FetchMyOrder(
                    dateFilter: _filter.selectedDateFilter,
                    statusSort: _filter.selectedStatusSort));
              },
              child: NotificationListener<ScrollNotification>(
                onNotification: (scrollInfo) {
                  if (scrollInfo is ScrollUpdateNotification &&
                      !state.hasReachedMax &&
                      !state.isLoadingMore &&
                      scrollInfo.metrics.pixels >=
                          scrollInfo.metrics.maxScrollExtent - 200) {
                    log('Selected Date  ${_filter.selectedDateFilter}');
                    log('Selected Sort  ${_filter.selectedStatusSort}');
                    context.read<GetMyOrderBloc>().add(
                          FetchMoreMyOrder(
                              dateFilter: _filter.selectedDateFilter,
                              statusSort: _filter.selectedStatusSort),
                        );
                  }
                  return false;
                },
                child: ListView.builder(
                  padding: const EdgeInsets.only(bottom: DsSpace.xl),
                  itemCount: 1 +
                      (state.myOrderData.isEmpty
                          ? 1
                          : (state.hasReachedMax
                              ? state.myOrderData.length
                              : state.myOrderData.length + 1)),
                  itemBuilder: (context, listIndex) {
                    if (listIndex == 0) return _buildFilterRow(context, l10n);
                    final index = listIndex - 1;
                    if (state.myOrderData.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.all(DsSpace.xxl),
                        child: Text(
                          l10n?.noOrdersYet ?? 'No orders yet',
                          textAlign: TextAlign.center,
                          style: DsText.body(context.ds),
                        ),
                      );
                    }
                    if (index == state.myOrderData.length) {
                      return state.isLoadingMore
                          ? const SizedBox(
                              height: 80,
                              child: CustomCircularProgressIndicator(),
                            )
                          : const SizedBox.shrink();
                    }
                    final order = state.myOrderData[index];
                    return OrderDeliveryCard(
                        selected: DsTwoPane.isActive(context) &&
                            order.slug == (_selectedSlug ?? state.myOrderData.first.slug),
                        onTap: () {
                          // Landscape tablet: show it in the detail pane instead of pushing a route.
                          if (DsTwoPane.isActive(context)) {
                            setState(() => _selectedSlug = order.slug);
                            return;
                          }
                          // Self pickup has nothing to track on a map (#92).
                          if (order.status == 'delivered' ||
                              (order.deliveryMode ?? '') == 'self_pickup') {
                            GoRouter.of(context).push(AppRoutes.orderDetail,
                                extra: {'order-slug': order.slug});
                          } else {
                            GoRouter.of(context).push(AppRoutes.deliveryTracking,
                                extra: {'order-slug': order.slug});
                          }
                        },
                        status: capitalizeFirstLetter(
                            removeUnderscores(order.status ?? 'Pending')),
                        statusLabel: orderStatusLabel(
                            l10n, order.status ?? 'pending'),
                        dateTime: formatDateTime(
                            DateTime.tryParse(order.createdAt.toString())),
                        productImages: _extractProductImages(order),
                        shops: [
                          for (final item in order.items)
                            if ((item.store?.name ?? '').trim().isNotEmpty) item.store!.name!,
                        ],
                        itemTitles: [
                          for (final item in order.items)
                            (item.product?.name ?? item.title ?? ''),
                        ],
                        total: _totalLabel(order.finalTotal),
                        orderId: order.id.toString(),
                        onRateOrder: () {
                          final storeMap = {
                            "orderSlug": order.slug,
                            "orderId": order.id,
                          };

                          GoRouter.of(context).push(
                            AppRoutes.rateYourExp,
                            extra: storeMap,
                          );
                        },
                        onTrackOrder: () {
                          GoRouter.of(context).push(AppRoutes.deliveryTracking,
                              extra: {'order-slug': order.slug});
                        },
                        isDelivered: order.status == 'delivered',
                        isDeliveryBoyAssigned: order.deliveryBoyId != null,
                        orderSlug: order.slug!,
                    );
                  },
                ),
              ),
            );
          } else if (state is GetMyOrderFailed) {
            return NoOrderPage(
              onRetry: () {
                context.read<GetMyOrderBloc>().add(FetchMyOrder());
              },
            );
          }

          return const SizedBox.shrink();
        },
    );
  }

  /// "₹284.00" for the card's total line; null when the order has no total.
  String? _totalLabel(String? raw) {
    final value = double.tryParse(raw ?? '');
    return value == null ? null : '${AppHelpers.currency}${value.toStringAsFixed(2)}';
  }

  /// "Filters" pill plus one selected pill per active filter; any of them opens the filter sheet.
  Widget _buildFilterRow(BuildContext context, AppLocalizations? l10n) {
    final labels = <String>[
      if (_filter.selectedDateFilter != null) orderDateRangeLabel(l10n, _filter.selectedDateFilter!),
      if (_filter.selectedStatusSort != null) orderStatusLabel(l10n, _filter.selectedStatusSort!),
      if (_filter.selectedBilling != null) orderBillingLabel(l10n, _filter.selectedBilling!),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: DsSpace.lg),
      child: Row(
        children: [
          DsPillChip(
            label: l10n?.filters ?? 'Filters',
            icon: Icons.tune_rounded,
            selected: false,
            onTap: _openFilterSheet,
          ),
          for (final label in labels) ...[
            const SizedBox(width: DsSpace.sm),
            DsPillChip(label: label, selected: true, onTap: _openFilterSheet),
          ],
        ],
      ),
    );
  }

  List<String> _extractProductImages(dynamic order) {
    List<String> images = [];

    try {
      if (order.items != null && order.items is List) {
        for (var item in order.items) {
          if (item.product?.image != null) {
            images.add(item.product.image);
          } else {
            images.add('');
          }
        }
      }
    } catch (e) {
      // Return empty list if extraction fails
    }

    return images;
  }
}
