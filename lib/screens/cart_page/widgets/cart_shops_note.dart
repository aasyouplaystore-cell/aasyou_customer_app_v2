import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/cart_page/model/get_cart_model.dart';
import 'package:aasyou/utils/store_name_display.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// The shops the cart's items come from, each once, in the order the cart lists them (by the name the
/// cart groups on). Items without a shop name are left out.
List<String> cartShopNames(List<CartItem> items) {
  final names = <String>[];
  for (final item in items) {
    final name = (item.store?.name ?? '').trim();
    if (name.isNotEmpty && !names.contains(name)) names.add(name);
  }
  return names;
}

/// "Ordering from SHARMA KIRANA STORE", or for a cart with items from more than one shop the warning-toned
/// "You are ordering from 2 shops" with the names under it. Shown right above the pay button and on the
/// payment page, so the customer sees which shop the order goes to before placing it (client, order #133:
/// "I was ordering from New Test store but the order was another shop's product").
class CartShopsNote extends StatelessWidget {
  const CartShopsNote({super.key, required this.shops, this.boxed = false});

  /// Shop names as the seller typed them (shown in CAPITALS).
  final List<String> shops;

  /// A white card with padding (payment page) instead of a bare row (cart bottom bar).
  final bool boxed;

  @override
  Widget build(BuildContext context) {
    if (shops.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final ds = context.ds;
    final many = shops.length > 1;
    final names = shops.map((s) => s.toStoreDisplayName()).join(', ');
    final title = many
        ? (l10n?.cartOrderingFromShops(shops.length) ?? 'You are ordering from ${shops.length} shops')
        : (l10n?.cartOrderingFromShop(names) ?? 'Ordering from $names');

    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(color: many ? ds.warningSoft : ds.brandSoft, shape: BoxShape.circle),
          child: Icon(
            TablerIcons.building_store,
            size: 18,
            color: many ? ds.warning : ds.brandText,
          ),
        ),
        const SizedBox(width: DsSpace.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: ds.textStrong, height: 1.3),
              ),
              if (many) ...[
                const SizedBox(height: 2),
                Text(
                  names,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: DsText.caption(ds).copyWith(fontWeight: FontWeight.w600, color: ds.text),
                ),
              ],
            ],
          ),
        ),
      ],
    );

    return Semantics(
      container: true,
      label: many ? '$title: $names' : title,
      excludeSemantics: true,
      child: boxed
          ? DsCard(padding: const EdgeInsets.all(DsSpace.lg), child: row)
          : Padding(
              padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.md, DsSpace.lg, 0),
              child: row,
            ),
    );
  }
}
