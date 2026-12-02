import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/widgets/ds/ds.dart';

import '../bloc/get_user_wishlist_bloc/get_user_wishlist_bloc.dart';
import 'create_wishlist_dialog.dart';

class EmptyWishlistWidget extends StatelessWidget {
  const EmptyWishlistWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return DsEmptyState(
      icon: Icons.favorite_border_rounded,
      title: l10n?.yourWishlistIsEmpty ?? 'Your Wishlist is Empty',
      message: l10n?.createYourFirstWishlistToOrganizeAndSaveItemsYouHave ??
          'Create your first wishlist to organize and save items you love',
      actionLabel: l10n?.createNewWishlist ?? 'Create new wishlist',
      onAction: () => _showCreateWishlistDialog(context),
      secondaryActionLabel: l10n?.retry ?? 'Retry',
      secondaryActionIcon: Icons.refresh_rounded,
      onSecondaryAction: () {
        context.read<UserWishlistBloc>().add(GetUserWishlistRequest());
      },
    );
  }

  void _showCreateWishlistDialog(BuildContext context) async {
    final result = await CreateWishlistDialog.show(context);

    if (result != null && result.isNotEmpty) {
      if (context.mounted) {
        context.read<UserWishlistBloc>().add(CreateNewWishlist(title: result));
      }
    }
  }
}
