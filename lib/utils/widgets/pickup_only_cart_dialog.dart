import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/user_cart_bloc/user_cart_bloc.dart';
import '../../bloc/user_cart_bloc/user_cart_event.dart';
import '../../config/global_keys.dart';
import '../../config/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../services/user_cart/cart_conflict.dart';

/// "Start a new cart?" (#94): the server refused an item because a pickup-only
/// shop cannot share the cart with another shop. Shown once from the app root
/// (CartStateListener) on the root navigator, so it works on every screen.
class PickupOnlyCartDialog {
  PickupOnlyCartDialog._();

  static bool _showing = false;

  static Future<void> show(PickupOnlyCartConflict conflict) async {
    if (_showing || conflict.items.isEmpty) return;
    final BuildContext? ctx = GlobalKeys.navigatorKey.currentContext;
    if (ctx == null || !ctx.mounted) return;

    _showing = true;
    try {
      final l10n = AppLocalizations.of(ctx);
      // The server explains in English and names the shop; other languages
      // get the app's own sentence.
      final bool english = Localizations.localeOf(ctx).languageCode == 'en';
      final String body = english && conflict.message.trim().isNotEmpty
          ? conflict.message
          : (l10n?.pickupOnlyCartConflict ?? conflict.message);

      final bool? clear = await showDialog<bool>(
        context: ctx,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n?.startNewCartTitle ?? 'Start a new cart?'),
          content: Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n?.cancel ?? 'Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(
                l10n?.clearCartAndAdd ?? 'Clear cart & add',
                style: const TextStyle(
                  color: AppTheme.primaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );

      if (clear == true) {
        final BuildContext? now = GlobalKeys.navigatorKey.currentContext;
        if (now != null && now.mounted) {
          now.read<CartBloc>().add(ClearCartAndAdd(conflict: conflict, context: now));
        }
      }
    } finally {
      _showing = false;
    }
  }
}
