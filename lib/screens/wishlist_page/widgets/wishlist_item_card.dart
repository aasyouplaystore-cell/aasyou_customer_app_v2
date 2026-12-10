import 'package:flutter/material.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import '../../../config/helper.dart';
import '../model/user_wishlist_model.dart';
import 'edit_wishlist_dialog.dart';

/// One wishlist of the "My Wishlist" page: the picture of its latest item, the name, the item count and an
/// Edit / Delete menu. The whole card opens the list.
class WishlistItemCard extends StatelessWidget {
  final WishlistData wishlistItem;
  final Function(String)? onEdit;
  final Function()? onDelete;
  final VoidCallback onTap;

  /// The list shown in the right pane (landscape tablet two-pane): a brand outline.
  final bool selected;

  const WishlistItemCard({
    super.key,
    required this.wishlistItem,
    this.onEdit,
    this.onDelete,
    required this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context)!;
    final name = wishlistItem.title ?? l10n.cmnUnnamedWishlist;
    final count = wishlistItem.itemsCount ?? 0;
    final card = DsCard(
      onTap: onTap,
      padding: const EdgeInsetsDirectional.fromSTEB(DsSpace.md, DsSpace.md, DsSpace.xs, DsSpace.md),
      semanticLabel: '$name, ${l10n.itemsCount(count)}',
      child: Row(
        children: [
          wishlistItem.items.isNotEmpty
              ? DsNetImage(
                  path: wishlistItem.items.last.product?.image ?? '',
                  fallbackText: name,
                  width: 56,
                  height: 56,
                  padding: const EdgeInsets.all(DsSpace.xs),
                  memCacheWidth: 150,
                )
              : Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(color: ds.brandSoft, borderRadius: DsRadius.tileAll),
                  child: Icon(AppHelpers.wishListedIcon, color: ds.onBrandSoft),
                ),
          const SizedBox(width: DsSpace.md),

          // Wishlist info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  name,
                  style: DsText.cardTitle(ds),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(l10n.itemsCount(count), style: DsText.subtitle(ds)),
              ],
            ),
          ),

          // Popup menu for actions
          PopupMenuButton<String>(
            tooltip: MaterialLocalizations.of(context).showMenuTooltip,
            icon: Icon(Icons.more_vert, color: ds.textMuted),
            onSelected: (String value) {
              switch (value) {
                case 'edit':
                  _showEditWishlistDialog(context);
                  break;
                case 'delete':
                  _showDeleteConfirmationDialog(context);
                  break;
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: 'edit',
                child: Row(
                  children: [
                    const Icon(Icons.edit_outlined, size: 20),
                    const SizedBox(width: DsSpace.sm),
                    Text(l10n.edit),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline, size: 20, color: ds.error),
                    const SizedBox(width: DsSpace.sm),
                    Text(l10n.delete, style: TextStyle(color: ds.error)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
    if (!selected) return card;
    return Semantics(
      selected: true,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: DsRadius.cardAll,
          border: Border.all(color: ds.brand, width: 1.5),
        ),
        child: card,
      ),
    );
  }

  void _showEditWishlistDialog(BuildContext context) async {
    final result = await EditWishlistDialog.show(
      context,
      initialValue: wishlistItem.title,
    );
    if (result != null && result.isNotEmpty) {
      onEdit?.call(result);
    }
  }

  void _showDeleteConfirmationDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showDsConfirmDialog(
      context,
      title: l10n.deleteWishlistName('${wishlistItem.title}'),
      message: '${l10n.deleteWishlistConfirmation}\n${l10n.cmnWishlistDeleteWarning}',
      icon: Icons.delete_outline_rounded,
      destructive: true,
      confirmLabel: l10n.delete,
      cancelLabel: l10n.cancel,
      onConfirm: onDelete,
    );
  }
}
