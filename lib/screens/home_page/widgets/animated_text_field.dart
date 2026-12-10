import 'package:animated_hint_textfield/animated_hint_textfield.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:heroicons_flutter/heroicons_flutter.dart';
import 'package:aasyou/config/helper.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/screens/home_page/widgets/sections/home_top_address_section.dart';
import 'package:aasyou/screens/near_by_stores/view/nearyby_stores_page.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// Home search box. It finds shops, by name or by type, not products (client 2026-11-19: "Home page par
/// product nhi store search"); products are searched inside a store. Opens the Stores tab with its search box
/// focused.
///
/// Owner's home reference (2 Dec 2026): a white rounded field, "Search markets, stores, products…" and a
/// location pin at its right end (opens the location sheet, like the header).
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
    final ds = context.ds;
    final String hint = l10n?.homeSearchPlaceholder ?? 'Search markets, stores, products…';
    // The placeholder first; the admin "search labels" (home settings), when set, take turns after it.
    final List<String> labels = [hint, ...?searchHintTextList];
    final fill = isDarkMode(context) ? ds.surfaceMuted : ds.surface;
    final border = OutlineInputBorder(
      borderRadius: DsRadius.cardAll,
      borderSide: BorderSide(color: ds.divider),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16.0,
      ),
      child: SizedBox(
        height: 48,
        child: GestureDetector(
          onTap: () => _openStoreSearch(context),
          child: Stack(
            children: [
              Directionality(
                textDirection: Localizations.localeOf(context).languageCode == 'ar'
                ? TextDirection.rtl
                : TextDirection.ltr,
                child: labels.length == 1
                    ? _StaticSearchField(hint: hint, fill: fill, border: border)
                    : AnimatedTextField(
                  animationDuration: const Duration(milliseconds: 500),
                  animationType: Animationtype.typer,
                  showCursor: false,
                  readOnly: true,
                  enabled: false,
                  hintTextStyle: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: context.ds.textMuted,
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
                      color: context.ds.textMuted,
                    ),
                    border: border,
                    enabledBorder: border,
                    disabledBorder: border,
                    fillColor: fill,
                    filled: true,
                    prefixIcon: Icon(
                      HeroiconsOutline.magnifyingGlass,
                      color: context.ds.textStrong,
                      size: 22,
                    ),
                    // Room for the location pin on top of the field's right end.
                    suffixIcon: const SizedBox(width: 48),
                  ),
                ),
              ),
              PositionedDirectional(
                end: 0,
                top: 0,
                bottom: 0,
                child: IconButton(
                  tooltip: l10n?.changeLocation ?? 'Change Location',
                  onPressed: () => showHomeLocationBottomSheet(context, verticalPadding: 50),
                  icon: Icon(Icons.location_on_outlined, color: ds.textMuted, size: 24),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The field without the animated hints (no admin search labels): the reference's still placeholder.
class _StaticSearchField extends StatelessWidget {
  const _StaticSearchField({required this.hint, required this.fill, required this.border});

  final String hint;
  final Color fill;
  final OutlineInputBorder border;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Semantics(
      button: true,
      label: hint,
      excludeSemantics: true,
      child: Container(
        height: 48,
        decoration: ShapeDecoration(color: fill, shape: border),
        padding: const EdgeInsetsDirectional.only(start: 13, end: 48),
        child: Row(
          children: [
            Icon(HeroiconsOutline.magnifyingGlass, color: ds.textStrong, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                hint,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: ds.textMuted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
