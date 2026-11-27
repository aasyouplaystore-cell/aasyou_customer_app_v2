import 'package:animated_hint_textfield/animated_hint_textfield.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:heroicons_flutter/heroicons_flutter.dart';
import 'package:aasyou/config/helper.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/screens/near_by_stores/view/nearyby_stores_page.dart';

/// Home search box. It finds shops, by name or by type, not products (client 2026-11-19: "Home page par
/// product nhi store search"); products are searched inside a store. Opens the Stores tab with its search box
/// focused.
class CustomAnimatedTextField extends StatelessWidget {
  /// Admin "search labels" (home settings); when empty the shop-type examples below are shown.
  final List<String>? searchHintTextList;
  const CustomAnimatedTextField({
    super.key,
    this.searchHintTextList
  });

  void _openStoreSearch(BuildContext context) {
    NearbyStoresPage.searchRequests.value++;
    GoRouter.of(context).push(AppRoutes.nearbyStores);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final String hint = l10n?.searchShopsHint ?? 'Search shops by name or type';
    final List<String> labels = (searchHintTextList ?? const <String>[]).isNotEmpty
        ? searchHintTextList!
        : [
            hint,
            for (final term in const ['mobile', 'kirana', 'medical', 'electronics'])
              l10n?.shopSearchTermHint(term) ?? 'Search "$term"',
          ];
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 12.0,
      ),
      child: SizedBox(
        height: 50,
        child: GestureDetector(
          onTap: () => _openStoreSearch(context),
          child: Stack(
            children: [
              Directionality(
                textDirection: Localizations.localeOf(context).languageCode == 'ar'
                ? TextDirection.rtl
                : TextDirection.ltr,
                child: AnimatedTextField(
                  animationDuration: const Duration(milliseconds: 500),
                  animationType: Animationtype.typer,
                  showCursor: false,
                  readOnly: true,
                  enabled: false,
                  hintTextStyle: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Theme.of(context).colorScheme.tertiary.withValues(alpha: 0.75),
                  ),
                  hintTexts: removeUnderscoresFromStringList(labels),
                  minLines: 1,
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    hintText: hint,
                    hintStyle: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Theme.of(context)
                          .colorScheme
                          .tertiary
                          .withValues(alpha: 0.75),
                    ),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none
                    ),
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none
                    ),
                    disabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none
                    ),
                    fillColor: isDarkMode(context) ? Theme.of(context).colorScheme.secondary : Theme.of(context).colorScheme.primary,
                    filled: true,
                    prefixIcon: Icon(
                      HeroiconsOutline.magnifyingGlass,
                      color: Theme.of(context).colorScheme.tertiary.withValues(alpha: 0.75),
                      size: 22,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}