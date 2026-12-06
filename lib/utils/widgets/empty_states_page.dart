import 'package:flutter/material.dart';
import 'package:aasyou/utils/widgets/custom_image_container.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import '../../l10n/app_localizations.dart';


class EmptyStatePage extends StatelessWidget {
  final String title;
  final String description;
  final String imageAsset;
  final VoidCallback? onRetry;

  const EmptyStatePage({
    super.key,
    required this.title,
    required this.description,
    required this.imageAsset,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      color: Theme.of(context).colorScheme.surface,
      child: DsEmptyState(
        illustration: _EmptyIllustration(imageAsset: imageAsset, height: 190),
        title: title,
        message: description.isEmpty ? null : description,
        actionLabel: onRetry == null ? null : (l10n?.retry ?? 'Retry'),
        onAction: onRetry,
      ),
    );
  }
}

/// The empty-state picture on a soft brand tile; hidden from screen readers (the title says it all).
class _EmptyIllustration extends StatelessWidget {
  final String imageAsset;
  final double height;

  const _EmptyIllustration({required this.imageAsset, required this.height});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        child: CustomImageContainer(imagePath: imageAsset),
      ),
    );
  }
}

class EmptyStatePageOnLocation extends StatelessWidget {
  final String title;
  final String description;
  final String imageAsset;
  final VoidCallback? onRetry;

  /// The button's text; null = "Change Location".
  final String? actionLabel;

  const EmptyStatePageOnLocation({
    super.key,
    required this.title,
    required this.description,
    required this.imageAsset,
    this.onRetry,
    this.actionLabel,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      color: Theme.of(context).colorScheme.surface,
      child: DsEmptyState(
        illustration: _EmptyIllustration(imageAsset: imageAsset, height: 110),
        title: title,
        message: description.isEmpty ? null : description,
        actionLabel: onRetry == null ? null : (actionLabel ?? l10n?.changeLocation ?? 'Change Location'),
        onAction: onRetry,
      ),
    );
  }
}

class NoInternetPage extends StatelessWidget {
  const NoInternetPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return EmptyStatePage(
      title: l10n?.noInternetConnection ?? 'No Internet Connection',
      description: l10n?.checkConnectionAndTryAgain ?? 'Please check your connection and try again.',
      imageAsset: 'assets/images/empty-states/no-internet-connection.png', // Placeholder asset
      onRetry: () => Navigator.pop(context),
    );
  }
}


class MaintenancePage extends StatelessWidget {
  final String? description;
  final bool showRetry;

  const MaintenancePage({
    super.key,
    this.description,
    this.showRetry = true,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Material: this page can sit directly under the router, without a Scaffold, and its text needs one.
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: DsEmptyState(
        illustration: const _EmptyIllustration(
          imageAsset: 'assets/images/empty-states/app-under-maintenance.png',
          height: 200,
        ),
        title: l10n?.cmnMaintenanceTitle ?? 'We\'ll be back soon!',
        message: description ??
            l10n?.cmnMaintenanceDescription ??
            'Our system is currently undergoing scheduled maintenance to serve you better. We\'ll be back online shortly',
      ),
    );
  }
}

class NoOrderPage extends StatelessWidget {
  final VoidCallback? onRetry;
  const NoOrderPage({super.key, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return EmptyStatePage(
      title: l10n?.noOrderFound ?? 'No Order Found',
      description: l10n?.noOrdersYetDescription ?? 'It looks like you don\'t have any orders yet.',
      imageAsset: 'assets/images/empty-states/no-product-found.png',
      onRetry: onRetry ?? () => Navigator.pop(context),
    );
  }
}

class NoPromoCodePage extends StatelessWidget {
  final VoidCallback? onRetry;
  const NoPromoCodePage({super.key, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return EmptyStatePage(
      title: l10n?.noPromoCodesAvailable ?? 'No Promo Codes Available',
      description: l10n?.thereAreNoActivePromoCodeOrCouponsAvailableRightNow ?? 'There are no active promo codes or coupons available right now',
      imageAsset: 'assets/images/empty-states/no-product-found.png',
      onRetry: onRetry ?? () => Navigator.pop(context),
    );
  }
}

class NoCategoryPage extends StatelessWidget {
  final VoidCallback? onRetry;
  const NoCategoryPage({super.key, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return EmptyStatePage(
      title: l10n?.noCategoryFound ?? 'No Category Found',
      description: l10n?.weCouldntFindAnyCategories ?? 'We couldn\'t find any categories.',
      imageAsset: 'assets/images/empty-states/no-product-found.png',
      onRetry: onRetry,
    );
  }
}

class NoSearchPage extends StatelessWidget {
  final VoidCallback? onRetry;
  const NoSearchPage({super.key, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return EmptyStatePage(
      title: l10n?.noSearchResults ?? 'No Search Results',
      description: l10n?.tryAdjustingSearchTerms ?? 'Try adjusting your search terms.',
      imageAsset: 'assets/images/empty-states/no-search-results.png',
      onRetry: onRetry,
    );
  }
}

class NoProductPage extends StatelessWidget {
  final VoidCallback? onRetry;
  const NoProductPage({super.key, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return EmptyStatePage(
      title: l10n?.noProductFound ?? 'No Product Found',
      description: l10n?.noProductMatchingSearch ?? 'We couldn\'t find any products matching your search.',
      imageAsset: 'assets/images/empty-states/no-product-found.png',
      onRetry: onRetry,
    );
  }
}

class NoStorePage extends StatelessWidget {
  final VoidCallback? onRetry;
  const NoStorePage({super.key, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return EmptyStatePage(
      title: l10n?.noStoreFound ?? 'No Store Found',
      description: l10n?.weCouldntFindAnyStoreInYourSelectLocation ?? 'We couldn\'t find any store in your select location.',
      imageAsset: 'assets/images/empty-states/no-product-found.png',
      onRetry: onRetry,
    );
  }
}

/// Location chosen but nothing serves it (#196): the same "We're not here yet" on Home, Markets, Stores,
/// search and the market pages. [onRetry] should open the header's location sheet.
class NoDeliveryLocationPage extends StatelessWidget {
  final VoidCallback? onRetry;
  const NoDeliveryLocationPage({super.key, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return EmptyStatePageOnLocation(
      title: l10n?.wereNotHereYet ?? 'We’re not here yet',
      description: l10n?.noStoresOrProductsAreAvailableInThisAreaRightNow ?? 'No stores or products are available in this area right now.',
      imageAsset: 'assets/images/icons/delivery_pin.png',
      onRetry: onRetry,
    );
  }
}