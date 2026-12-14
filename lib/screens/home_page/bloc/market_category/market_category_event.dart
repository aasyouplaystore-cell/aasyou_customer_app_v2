import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

abstract class HomeMarketCategoriesEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class FetchHomeMarketCategories extends HomeMarketCategoriesEvent {
  final BuildContext? context;

  /// Also load the local markets inside the categories (`market-categories/sub-categories`, the old home's
  /// "Popular Markets" rail). The 15 Dec 2026 home has no such rail and passes false (one call fewer).
  final bool loadSubMarkets;
  FetchHomeMarketCategories({this.context, this.loadSubMarkets = true});
  @override
  List<Object?> get props => [context, loadSubMarkets];
}

class FetchMoreHomeMarketCategories extends HomeMarketCategoriesEvent {}
