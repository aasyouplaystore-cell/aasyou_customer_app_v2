import 'package:aasyou/l10n/app_localizations.dart';

enum SortType {
  relevance,
  priceLowToHigh,
  priceHighToLow,
  averageRated,
  bestSeller,
  featured,
}

class SortOption {
  final SortType type;
  final String displayName;
  final String apiValue;

  const SortOption({
    required this.type,
    required this.displayName,
    required this.apiValue,
  });

  /// Label in the user's language; [displayName] is the English fallback.
  String localizedName(AppLocalizations? l10n) {
    if (l10n == null) return displayName;
    switch (type) {
      case SortType.relevance:
        return l10n.relevanceDefault;
      case SortType.priceLowToHigh:
        return l10n.priceLowToHigh;
      case SortType.priceHighToLow:
        return l10n.priceHighToLow;
      case SortType.averageRated:
        return l10n.cmnSortTopRated;
      case SortType.bestSeller:
        return l10n.cmnSortBestSeller;
      case SortType.featured:
        return l10n.cmnSortFeatured;
    }
  }

  static const List<SortOption> sortOptions = [
    SortOption(
      type: SortType.relevance,
      displayName: 'Relevance (default)',
      apiValue: 'relevance',
    ),
    SortOption(
      type: SortType.priceLowToHigh,
      displayName: 'Price (low to high)',
      apiValue: 'price_asc',
    ),
    SortOption(
      type: SortType.priceHighToLow,
      displayName: 'Price (high to low)',
      apiValue: 'price_desc',
    ),
    SortOption(
      type: SortType.averageRated,
      displayName: 'Top Rated',
      apiValue: 'avg_rated',
    ),
    SortOption(
      type: SortType.bestSeller,
      displayName: 'Best Seller',
      apiValue: 'best_seller',
    ),
    SortOption(
      type: SortType.featured,
      displayName: 'Featured',
      apiValue: 'featured',
    ),
  ];

  static const List<SortOption> sortOptionsForStores = [
    SortOption(
      type: SortType.relevance,
      displayName: 'Relevance (default)',
      apiValue: 'relevance',
    ),
    SortOption(
      type: SortType.priceLowToHigh,
      displayName: 'Price (low to high)',
      apiValue: 'price_asc',
    ),
    SortOption(
      type: SortType.priceHighToLow,
      displayName: 'Price (high to low)',
      apiValue: 'price_desc',
    ),
    SortOption(
      type: SortType.averageRated,
      displayName: 'Top Rated',
      apiValue: 'avg_rated',
    ),
    SortOption(
      type: SortType.featured,
      displayName: 'Featured',
      apiValue: 'featured',
    ),
  ];

  static SortOption getSortOptionByType(SortType type) {
    return sortOptions.firstWhere((option) => option.type == type);
  }

  static SortOption getSortOptionByApiValue(String apiValue) {
    return sortOptions.firstWhere(
          (option) => option.apiValue == apiValue,
      orElse: () => sortOptions.first,
    );
  }
}
