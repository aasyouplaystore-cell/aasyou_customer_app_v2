import 'package:equatable/equatable.dart';
import 'package:aasyou/screens/home_page/model/market_category_model.dart';

abstract class HomeMarketCategoriesState extends Equatable {
  @override
  List<Object?> get props => [];
}

class HomeMarketCategoriesInitial extends HomeMarketCategoriesState {}

class HomeMarketCategoriesLoading extends HomeMarketCategoriesState {}

class HomeMarketCategoriesLoaded extends HomeMarketCategoriesState {
  final List<MarketCategoryData> categoryData;
  final String message;
  final bool hasReachedMax;

  /// Local markets inside the market categories (`GET market-categories/sub-categories`, zone-filtered,
  /// only markets with at least one shop). Arrives just after [categoryData]; empty until then or when the
  /// call fails. Home's "Popular Markets" rail.
  final List<MarketCategoryData> subMarkets;

  HomeMarketCategoriesLoaded({
    required this.message,
    required this.categoryData,
    required this.hasReachedMax,
    this.subMarkets = const [],
  });

  HomeMarketCategoriesLoaded copyWith({List<MarketCategoryData>? subMarkets}) => HomeMarketCategoriesLoaded(
        message: message,
        categoryData: categoryData,
        hasReachedMax: hasReachedMax,
        subMarkets: subMarkets ?? this.subMarkets,
      );

  @override
  List<Object?> get props => [message, categoryData, hasReachedMax, subMarkets];
}

class HomeMarketCategoriesFailed extends HomeMarketCategoriesState {
  final String error;
  HomeMarketCategoriesFailed({required this.error});

  @override
  List<Object?> get props => [error];
}
