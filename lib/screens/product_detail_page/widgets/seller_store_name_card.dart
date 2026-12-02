import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/utils/store_name_display.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// "Sold by" row: shop initial, the shop name in capitals, chevron; one button that opens the store page.
class SellerStoreNameCard extends StatelessWidget {
  final String storeName;
  final String storeSlug;
  final String sellerName;

  const SellerStoreNameCard({
    super.key,
    required this.storeName,
    required this.storeSlug,
    required this.sellerName,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ds = context.ds;
    final name = storeName.toStoreDisplayName();
    final (tileBg, tileInk) = DsTileTints.forTitle(ds, name);
    final letter = name.trim().isEmpty ? '?' : name.trim().characters.first.toUpperCase();
    return Semantics(
      container: true,
      button: true,
      label: '${l10n.pdpSoldByCaption} $name',
      excludeSemantics: true,
      onTap: () => _open(context),
      child: InkWell(
        onTap: () => _open(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: DsSpace.lg, vertical: DsSpace.md),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: tileBg, borderRadius: DsRadius.tileAll),
                child: Text(letter, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: tileInk)),
              ),
              const SizedBox(width: DsSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.pdpSoldByCaption, style: DsText.caption(ds)),
                    const SizedBox(height: 2),
                    Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: ds.textStrong, height: 1.25),
                    ),
                  ],
                ),
              ),
              Icon(
                Directionality.of(context) == TextDirection.ltr
                    ? Icons.chevron_right_rounded
                    : Icons.chevron_left_rounded,
                color: ds.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _open(BuildContext context) {
    GoRouter.of(context).push(
      AppRoutes.nearbyStoreDetails,
      extra: {
        'store-slug': storeSlug,
        'store-name': storeName,
      },
    );
  }
}
