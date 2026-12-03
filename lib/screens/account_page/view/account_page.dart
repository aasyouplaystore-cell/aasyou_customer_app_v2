import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:heroicons_flutter/heroicons_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:aasyou/config/settings_data_instance.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/screens/auth/bloc/auth/auth_state.dart';
import 'package:aasyou/screens/cart_page/bloc/get_user_cart/get_user_cart_bloc.dart';
import 'package:aasyou/screens/policies/view/app_policies_page.dart';
import 'package:aasyou/screens/user_profile/bloc/user_profile_bloc/user_profile_bloc.dart';
import 'package:aasyou/services/auth_guard.dart';
import 'package:aasyou/services/recent_product/recent_product_service.dart';
import 'package:aasyou/services/shopping_list_hive.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/widgets/ds/ds_l10n.dart';
import '../../../bloc/theme_bloc/theme_bloc.dart';
import '../../../bloc/language_bloc/language_bloc.dart';
import '../../../config/helper.dart';
import '../../../l10n/app_localizations.dart';
import '../../../config/global.dart';
import '../../../model/selected_address/selected_address_model.dart';
import '../../../services/address/selected_address_hive.dart';
import '../../../services/location/address_label.dart';
import '../../../services/location/location_service.dart';
import '../../../utils/widgets/custom_scaffold/custom_scaffold.dart';
import '../../../utils/widgets/language_bottom_sheet.dart';
import '../../auth/bloc/auth/auth_bloc.dart';
import '../../auth/bloc/auth/auth_event.dart';
import '../widgets/account_profile_card.dart';
import '../widgets/appearance_bottom_sheet.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();

}

class _AccountPageState extends State<AccountPage> {
  String? userLocation;
  SelectedAddress? selectedAddress;
  bool isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    initiateLocation();
    loadSelectedAddress();
    context.read<UserProfileBloc>().add(FetchUserProfile());
  }

  Future<void> initiateLocation() async {
    final location = LocationService.getStoredLocation();
    userLocation = AddressLabel.cleanAddress(location!.fullAddress);
  }

  void loadSelectedAddress() {
    final address = HiveSelectedAddressHelper.getSelectedAddress();
    setState(() {
      selectedAddress = address;
    });
  }

  Future<bool> checkUserLoggedIn() async {
    isLoggedIn = await AuthGuard.ensureLoggedIn(context);

    return isLoggedIn;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ds = context.ds;

    return MultiBlocListener(
      listeners: [
        BlocListener<UserProfileBloc, UserProfileState>(
            listener: (context, state) {}),
        BlocListener<AuthBloc, AuthState>(listener: (context, state) {
          if (state is LogoutUser) {
            Global.clearUserData();
            ShoppingListHiveHelper.clearLastList();
            RecentlyViewedService.clear();
            context.read<GetUserCartBloc>().add(FetchUserCart());
            // CartService.triggerCartAnimation(context);
            GoRouter.of(context).pushReplacement(AppRoutes.login);
          }
          if (state is DeleteUserSuccess) {
            Global.clearUserData();
            ShoppingListHiveHelper.clearLastList();
            RecentlyViewedService.clear();
            context.read<GetUserCartBloc>().add(FetchUserCart());
            // CartService.triggerCartAnimation(context);
            GoRouter.of(context).pushReplacement(AppRoutes.login);
          }
        }),
      ],
      child: CustomScaffold(
        showViewCart: false,
        backgroundColor: ds.bg,
        onConnectivityRestored: (_) async {
          context.read<UserProfileBloc>().add(FetchUserProfile());
        },
        body: SafeArea(
          bottom: false,
          child: ListView(
            // Tablets: a centred form-width column (phones and phone landscape: 600 as before).
            padding: DsLayout.pageInsets(context,
                top: DsSpace.lg,
                bottom: DsSpace.xxl,
                maxWidth: context.isTablet ? DsSize.maxFormWidth : DsSize.maxContentWidth),
            children: [
              const AccountProfileCard(),
              const SizedBox(height: DsSpace.lg),
              _buildQuickActions(context, l10n),
              if (Global.userData != null) ...[
                const SizedBox(height: DsSpace.lg),
                _buildAddressCard(context, l10n),
              ],
              const SizedBox(height: DsSpace.lg),
              _buildGroups(context, l10n),
            ],
          ),
        ),
      ),
    );
  }

  /// My Orders, Mera Khata and Wishlist (client 2026-11-18: "My order, mera khata, wishlist"); Wallet and
  /// Support are list items.
  Widget _buildQuickActions(BuildContext context, AppLocalizations l10n) {
    void whenLoggedIn(VoidCallback go) {
      if (Global.userData == null) {
        GoRouter.of(context).push(AppRoutes.login);
      } else {
        go();
      }
    }

    return DsCard(
      padding: const EdgeInsets.symmetric(
          vertical: DsSpace.md, horizontal: DsSpace.sm),
      child: DsActionRow(
        actions: [
          DsActionCircle(
            icon: TablerIcons.shopping_bag,
            label: l10n.myOrders,
            onTap: () => whenLoggedIn(() {
              if (AppHelpers.systemVendorTypeIsSingle) {
                final navigationShell = StatefulNavigationShell.of(context);
                navigationShell.goBranch(4);
              } else {
                GoRouter.of(context).push(AppRoutes.myOrders);
              }
            }),
          ),
          DsActionCircle(
            icon: TablerIcons.notebook,
            label: l10n.meraKhata,
            onTap: () => whenLoggedIn(
                () => GoRouter.of(context).push(AppRoutes.meraKhata)),
          ),
          DsActionCircle(
            icon: AppHelpers.wishListedIcon,
            label: l10n.wishlist,
            onTap: () => whenLoggedIn(
                () => GoRouter.of(context).push(AppRoutes.wishlistPage)),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressCard(BuildContext context, AppLocalizations l10n) {
    final ds = context.ds;
    return ValueListenableBuilder(
      // Listen only to the specific key — super efficient!
      valueListenable:
          Hive.box<SelectedAddress>(AppHelpers.selectedAddressHiveBoxName)
              .listenable(keys: [AppHelpers.selectedAddressHiveBoxKey]),
      builder: (context, Box<SelectedAddress> box, _) {
        final selectedAddressData =
            box.get(AppHelpers.selectedAddressHiveBoxKey);
        final line = selectedAddressData?.addressLine1?.isNotEmpty == true
            ? selectedAddressData!.addressLine1!
            : l10n.pleaseAddYourDeliveryAddress;
        return DsCard(
          // No need to call loadSelectedAddress(): the Hive listener updates this row.
          onTap: () async {
            await GoRouter.of(context).push(AppRoutes.addressList);
          },
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration:
                    BoxDecoration(color: ds.brandSoft, shape: BoxShape.circle),
                child:
                    Icon(TablerIcons.map_pin, size: 22, color: ds.onBrandSoft),
              ),
              const SizedBox(width: DsSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.yourDeliveryAddress, style: DsText.caption(ds)),
                    const SizedBox(height: 2),
                    Text(line,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: DsText.cardTitle(ds)),
                  ],
                ),
              ),
              const SizedBox(width: DsSpace.sm),
              Icon(TablerIcons.edit, size: 22, color: ds.textMuted),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGroups(BuildContext context, AppLocalizations l10n) {
    void open(String route, {Object? extra}) =>
        GoRouter.of(context).push(route, extra: extra);
    void policy(PolicyType type) =>
        open(AppRoutes.policyPage, extra: {'policy-type': type});
    const gap = SizedBox(height: DsSpace.lg);

    return ValueListenableBuilder<String?>(
      valueListenable: Global.tokenNotifier,
      builder: (context, token, _) {
        final children = <Widget>[
            // "Categories" was here; removed on the client's ask
            // (2026-11-18: "In ka koi kam nhi hai").
            DsSettingsGroup(
              title: l10n.acctGroupShopping,
              children: [
                DsSettingsTile(
                  title: l10n.shoppingList,
                  icon: TablerIcons.pencil,
                  onTap: () => open(AppRoutes.shoppingList),
                ),
                // Wallet moved here from the top row (Wishlist took its place up there).
                DsSettingsTile(
                  title: l10n.wallet,
                  subtitle: l10n.acctWalletSub,
                  icon: TablerIcons.wallet,
                  onTap: () {
                    if (Global.userData == null) {
                      open(AppRoutes.login);
                    } else {
                      open(AppRoutes.wallet);
                    }
                  },
                ),
                if (token != null) ...[
                  DsSettingsTile(
                    title: l10n.savedForLater,
                    icon: TablerIcons.archive,
                    onTap: () => open(AppRoutes.saveForLater),
                  ),
                  if (SettingsData.instance.system?.referEarnStatus == true)
                    DsSettingsTile(
                      title: l10n.referAndEarn,
                      subtitle: l10n.acctReferSub,
                      icon: TablerIcons.moneybag,
                      onTap: () => open(AppRoutes.referAndEarnPage),
                    ),
                  DsSettingsTile(
                    title: l10n.orderTransaction,
                    subtitle: l10n.acctOrderTxnSub,
                    icon: TablerIcons.transfer_in,
                    onTap: () => open(AppRoutes.orderTransactionsPage),
                  ),
                ],
              ],
            ),
            gap,
            DsSettingsGroup(
              title: l10n.acctGroupPreferences,
              children: [
                BlocBuilder<ThemeBloc, ThemeMode>(
                  builder: (context, themeMode) {
                    final subtitle = themeMode == ThemeMode.dark
                        ? l10n.darkMode
                        : themeMode == ThemeMode.system
                            ? l10n.systemMode
                            : l10n.lightMode;
                    return DsSettingsTile(
                      title: l10n.appearance,
                      icon: TablerIcons.palette,
                      subtitle: subtitle,
                      onTap: () => AppearanceBottomSheet.show(context),
                    );
                  },
                ),
                BlocBuilder<LanguageBloc, LanguageState>(
                  builder: (context, state) {
                    String currentLanguage = 'English';
                    if (state is LanguageLoaded) {
                      final language = Global.supportedLanguages.firstWhere(
                        (lang) => lang['code'] == state.languageCode,
                        orElse: () => {'nativeName': 'English'},
                      );
                      currentLanguage = language['nativeName']!;
                    }
                    return DsSettingsTile(
                      title: l10n.language,
                      icon: TablerIcons.language,
                      subtitle: '${l10n.currentLanguage}: $currentLanguage',
                      onTap: () => LanguageBottomSheet.show(context),
                    );
                  },
                ),
                DsSettingsTile(
                  title: l10n.deliveryZones,
                  icon: TablerIcons.map_search,
                  onTap: () => open(AppRoutes.deliveryZoneList),
                ),
              ],
            ),
            gap,
            DsSettingsGroup(
              title: l10n.acctGroupHelp,
              children: [
                // Support sits near the bottom (client 2026-11-18); Mera Khata is in the top row.
                DsSettingsTile(
                  title: l10n.support,
                  subtitle: l10n.acctSupportSub,
                  icon: TablerIcons.headphones,
                  onTap: () => open(AppRoutes.supportPage),
                ),
                DsSettingsTile(
                  title: l10n.termsCondition,
                  icon: TablerIcons.info_circle,
                  onTap: () => policy(PolicyType.termsAndConditions),
                ),
                DsSettingsTile(
                  title: l10n.privacyPolicy,
                  icon: TablerIcons.lock,
                  onTap: () => policy(PolicyType.privacyPolicy),
                ),
                DsSettingsTile(
                  title: l10n.refundPolicy,
                  icon: TablerIcons.rotate,
                  onTap: () => policy(PolicyType.refundPolicy),
                ),
                DsSettingsTile(
                  title: l10n.shippingPolicy,
                  icon: HeroiconsOutline.truck,
                  onTap: () => policy(PolicyType.shippingPolicy),
                ),
                DsSettingsTile(
                  title: l10n.aboutUs,
                  icon: TablerIcons.info_circle,
                  onTap: () => policy(PolicyType.aboutUs),
                ),
              ],
            ),
            gap,
            // Final dynamic part: Logout / Delete vs Sign In.
            DsSettingsGroup(
              children: [
                if (token != null) ...[
                  DsSettingsTile(
                    title: l10n.logout,
                    icon: TablerIcons.logout,
                    onTap: () => _showLogoutConfirmationDialog(context),
                  ),
                  DsSettingsTile(
                    title: l10n.deleteAccount,
                    icon: TablerIcons.trash,
                    destructive: true,
                    onTap: () => _showDeleteAccountConfirmationDialog(context),
                  ),
                ] else
                  DsSettingsTile(
                    title: l10n.signIn,
                    icon: TablerIcons.login,
                    onTap: () => open(AppRoutes.login),
                  ),
              ],
            ),
          ];
        if (!context.isExpanded) {
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
        }
        // Landscape tablet: the menu groups in two columns (1st and 3rd left, 2nd and 4th right).
        final groups = children.whereType<DsSettingsGroup>().toList();
        Widget column(int from) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = from; i < groups.length; i += 2) ...[
                  if (i > from) gap,
                  groups[i],
                ],
              ],
            );
        return Row(
          key: const Key('account-groups-two-columns'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: column(0)),
            const SizedBox(width: DsSpace.lg),
            Expanded(child: column(1)),
          ],
        );
      },
    );
  }

  void _showLogoutConfirmationDialog(BuildContext context) {
    final l10n = context.l10n;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        bool isLoading = false;

        return StatefulBuilder(
          builder: (context, setState) {
            return DsDialog(
              icon: TablerIcons.logout,
              tone: DsTone.warning,
              title: l10n.logout,
              message: l10n.logoutConfirmation,
              actions: [
                DsButton(
                  label: l10n.cancel,
                  variant: DsButtonVariant.outline,
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
                DsButton(
                  label: l10n.logout,
                  destructive: true,
                  loading: isLoading,
                  // Disabled while loading.
                  onPressed: isLoading
                      ? null
                      : () async {
                          setState(() => isLoading = true);

                          // Trigger logout
                          context.read<AuthBloc>().add(LogoutUserRequest());
                        },
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showDeleteAccountConfirmationDialog(BuildContext context) {
    final l10n = context.l10n;
    bool isLoading = false;

    showDialog(
      context: context,
      barrierDismissible: !isLoading,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return DsDialog(
              icon: TablerIcons.trash,
              tone: DsTone.error,
              title: l10n.deleteAccount,
              message:
                  '${l10n.thisActionIsPermanent}\n${l10n.allYourDataWillBeLostForever}',
              actions: [
                DsButton(
                  label: l10n.cancel,
                  variant: DsButtonVariant.outline,
                  onPressed: isLoading ? null : () => Navigator.of(ctx).pop(),
                ),
                DsButton(
                  label: l10n.delete,
                  destructive: true,
                  loading: isLoading,
                  onPressed: isLoading
                      ? null
                      : () async {
                          setState(() => isLoading = true);

                          // Trigger delete account
                          context.read<AuthBloc>().add(DeleteUserAccount());

                          // Dialog will be closed automatically by BlocListener
                        },
                ),
              ],
            );
          },
        );
      },
    );
  }
}
