// Client bug (2 Dec 2026, order #133): "Cancel nahi ho raha". The order page's "Cancel order" row opens the
// item list (same flow as main); each item cancels with "Cancel item" -> Yes -> CancelOrderItem, which the
// bloc sends as POST user/orders/items/{id}/cancel. Products the shop did not mark cancellable have no
// button (the server refuses them too), so the row now says up front when nothing can be cancelled.
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/my_orders/bloc/return_order_item/return_order_item_bloc.dart';
import 'package:aasyou/screens/my_orders/model/order_detail_model.dart';
import 'package:aasyou/screens/my_orders/model/order_status.dart';
import 'package:aasyou/screens/my_orders/widgets/order_cancel_tile.dart';
import 'package:aasyou/screens/my_orders/widgets/return_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

/// Keeps the events instead of calling the server.
class _RecordingReturnBloc extends ReturnOrderItemBloc {
  final List<ReturnOrderItemEvent> events = [];

  @override
  void add(ReturnOrderItemEvent event) => events.add(event);
}

Map<String, dynamic> _item(int id, {String status = 'awaiting_store_response', bool? cancelable = true, String? till = 'preparing'}) => {
      'id': id,
      'order_id': 133,
      'title': 'Green Pot $id',
      'quantity': 1,
      'price': '1099.00',
      'subtotal': '1099.00',
      'status': status,
      'return_eligible': false,
      'product': {
        'id': 900 + id,
        'name': 'Green Pot $id',
        'slug': 'green-pot-$id',
        'is_cancelable': cancelable,
        'cancelable_till': till,
        'image': null,
      },
      'returns': <Object?>[],
    };

OrderDetailData _order(List<Map<String, dynamic>> items, {String status = 'awaiting_store_response'}) =>
    OrderDetailData.fromJson({'id': 133, 'slug': 'order-133', 'status': status, 'items': items});

Widget _app(Widget child, ReturnOrderItemBloc bloc) => ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => BlocProvider<ReturnOrderItemBloc>.value(
        value: bloc,
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: Center(child: child)),
        ),
      ),
    );

void main() {
  group('canCustomerCancelOrderItem (the "Cancel item" rule, mirrors the server)', () {
    OrderItems item({String status = 'awaiting_store_response', bool? cancelable = true, String? till = 'preparing'}) =>
        OrderItems.fromJson(_item(1, status: status, cancelable: cancelable, till: till));

    test('a cancellable product still inside its window can be cancelled', () {
      expect(canCustomerCancelOrderItem(item()), isTrue);
      expect(canCustomerCancelOrderItem(item(status: 'pending')), isTrue);
      expect(canCustomerCancelOrderItem(item(status: 'accepted')), isTrue);
      expect(canCustomerCancelOrderItem(item(status: 'preparing')), isTrue);
      expect(canCustomerCancelOrderItem(item(till: 'awaiting_store_response')), isTrue);
    });

    test('not cancellable, no window, past the window, cancelled or on the way: no', () {
      expect(canCustomerCancelOrderItem(item(cancelable: false)), isFalse);
      expect(canCustomerCancelOrderItem(item(till: null)), isFalse);
      expect(canCustomerCancelOrderItem(item(status: 'accepted', till: 'awaiting_store_response')), isFalse);
      expect(canCustomerCancelOrderItem(item(status: 'cancelled')), isFalse);
      expect(canCustomerCancelOrderItem(item(status: 'ready_for_pickup')), isFalse);
      expect(canCustomerCancelOrderItem(item(status: 'out_for_delivery')), isFalse);
    });
  });

  testWidgets('tapping "Cancel order" opens the list, and Cancel item > Yes dispatches CancelOrderItem',
      (tester) async {
    final bloc = _RecordingReturnBloc();
    final order = _order([_item(1331), _item(1332, cancelable: false)]);
    await tester.pumpWidget(_app(
      Builder(
        builder: (context) => OrderCancelTile(
          status: OrderStatusX.fromString(order.status),
          canCancelAnyItem: order.items.any(canCustomerCancelOrderItem),
          // Exactly what the order page does on tap.
          onCancelTap: () => openOrderItemsActionDialog(context, order),
        ),
      ),
      bloc,
    ));
    expect(find.text("Items in this order can't be cancelled now"), findsNothing);

    await tester.tap(find.text('Cancel order'));
    await tester.pumpAndSettle();
    // The list is titled for what it does now ("My Orders" before).
    expect(find.text('Cancel order'), findsNWidgets(2));
    expect(find.text('Cancel item'), findsOneWidget, reason: 'only the cancellable item has the button');
    expect(find.text('This product is not cancelable'), findsOneWidget);

    await tester.tap(find.text('Cancel item'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yes'));
    await tester.pumpAndSettle();

    expect(bloc.events, [isA<CancelOrderItem>()]);
    expect((bloc.events.single as CancelOrderItem).orderItemId, 1331);
    expect(find.text('Cancel item'), findsNothing, reason: 'the list closes after the request');
  });

  testWidgets('when no item can be cancelled the row says so (and still opens the reasons)', (tester) async {
    final bloc = _RecordingReturnBloc();
    final order = _order([_item(1331, cancelable: false)]);
    await tester.pumpWidget(_app(
      Builder(
        builder: (context) => OrderCancelTile(
          status: OrderStatus.placed,
          canCancelAnyItem: order.items.any(canCustomerCancelOrderItem),
          onCancelTap: () => openOrderItemsActionDialog(context, order),
        ),
      ),
      bloc,
    ));
    expect(find.text("Items in this order can't be cancelled now"), findsOneWidget);
    await tester.tap(find.text('Cancel order'));
    await tester.pumpAndSettle();
    expect(find.text('This product is not cancelable'), findsOneWidget);
    expect(find.text('Cancel item'), findsNothing);
    expect(bloc.events, isEmpty);
  });
}
