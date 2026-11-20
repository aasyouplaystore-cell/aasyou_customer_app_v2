
import 'package:equatable/equatable.dart';
import 'package:aasyou/model/user_cart_model/user_cart.dart';

import '../../services/user_cart/cart_conflict.dart';

abstract class CartState extends Equatable {
  @override
  // TODO: implement props
  List<Object?> get props => [];
}

class CartInitial extends CartState {}

class CartLoading extends CartState {}

class CartLoaded extends CartState {
  final List<UserCart> items;
  final String? errorMessage;

  /// Set when the server refused an add because a pickup-only shop cannot
  /// share the cart (#94); the app offers to clear the cart and add again.
  final PickupOnlyCartConflict? conflict;

  CartLoaded(this.items, {this.errorMessage, this.conflict});

  @override
  List<Object?> get props => [
        ...items.map((e) =>
            '${e.productId}_${e.variantId}_${e.quantity}_${e.syncAction}_${e.isSynced}'),
        errorMessage,
        conflict,
      ];

  int get totalItems =>
      items.fold(0, (sum, item) => sum + item.quantity);

  double get totalAmount =>
      items.fold(0, (sum, item) => sum + item.totalPrice);
}

class CartError extends CartState {
  final String error;
  CartError({required this.error});
  @override
  // TODO: implement props
  List<Object?> get props => [error];
}
