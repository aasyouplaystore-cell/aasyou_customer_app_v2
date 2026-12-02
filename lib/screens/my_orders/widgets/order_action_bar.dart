import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/screens/my_orders/bloc/re_order/re_order_bloc.dart';
import 'package:aasyou/screens/my_orders/model/order_detail_model.dart';
import 'package:aasyou/screens/my_orders/model/order_status.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// Sticky actions under the order detail: Reorder + Return once delivered, Reorder for finished orders,
/// Retry payment for failed ones.
class OrderActionBar extends StatelessWidget {
  final OrderDetailData order;
  final OrderStatus status;
  final VoidCallback onReturnTap;

  const OrderActionBar({
    super.key,
    required this.order,
    required this.status,
    required this.onReturnTap,
  });

  @override
  Widget build(BuildContext context) {
    final actions = _resolveActions();
    if (actions.isEmpty) return const SizedBox.shrink();
    final ds = context.ds;

    return Container(
      padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.md, DsSpace.lg, DsSpace.md),
      decoration: BoxDecoration(
        color: ds.surface,
        border: Border(top: BorderSide(color: ds.divider)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: _layoutButtons(context, actions),
        ),
      ),
    );
  }

  List<_OrderAction> _resolveActions() {
    final list = <_OrderAction>[];
    if (status == OrderStatus.delivered) {
      list.add(_OrderAction.returnItems);
      list.add(_OrderAction.reorder);
    } else if (status.allowsReorder) {
      list.add(_OrderAction.reorder);
    }
    if (status == OrderStatus.failed) {
      list.add(_OrderAction.retryPayment);
    }
    return list;
  }

  List<Widget> _layoutButtons(
    BuildContext context,
    List<_OrderAction> actions,
  ) {
    final widgets = <Widget>[];
    for (var i = 0; i < actions.length; i++) {
      final action = actions[i];
      widgets.add(Expanded(child: _buildButton(context, action)));
      if (i != actions.length - 1) {
        widgets.add(const SizedBox(width: DsSpace.md));
      }
    }
    return widgets;
  }

  Widget _buildButton(BuildContext context, _OrderAction action) {
    final l10n = AppLocalizations.of(context);
    return DsButton(
      label: _labelFor(action, l10n),
      variant: action.isPrimary ? DsButtonVariant.filled : DsButtonVariant.outline,
      destructive: action.isDestructive,
      onPressed: () => _handle(context, action),
    );
  }

  String _labelFor(_OrderAction action, AppLocalizations? l10n) {
    switch (action) {
      case _OrderAction.reorder:
        return l10n?.actionReorder ?? 'Reorder';
      case _OrderAction.returnItems:
        return l10n?.actionReturn ?? 'Return';
      case _OrderAction.retryPayment:
        return l10n?.actionRetryPayment ?? 'Retry payment';
    }
  }

  void _handle(BuildContext context, _OrderAction action) {
    switch (action) {
      case _OrderAction.reorder:
        if (order.id != null) {
          context.read<ReOrderBloc>().add(
                ReOrderRequest(
                  orderId: order.id!,
                  orderItems: order.items,
                ),
              );
        }
        break;
      case _OrderAction.returnItems:
        onReturnTap();
        break;
      case _OrderAction.retryPayment:
        context.push(
          AppRoutes.paymentOptions,
          extra: {
            'totalAmount': double.tryParse(order.finalTotal ?? '0') ?? 0.0,
          },
        );
        break;
    }
  }
}

enum _OrderAction { reorder, returnItems, retryPayment }

extension on _OrderAction {
  bool get isPrimary {
    return this == _OrderAction.reorder || this == _OrderAction.retryPayment;
  }

  bool get isDestructive {
    return this == _OrderAction.returnItems;
  }
}
