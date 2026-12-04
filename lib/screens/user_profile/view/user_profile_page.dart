import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/config/global.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/utils/widgets/custom_scaffold/custom_scaffold.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:image_picker/image_picker.dart';

import 'package:aasyou/utils/image_crop_screen.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import '../../../config/helper.dart';
import '../../../model/user_data_model/user_data_model.dart';
import '../bloc/user_profile_bloc/user_profile_bloc.dart';

class UserProfilePage extends StatefulWidget {
  const UserProfilePage({super.key});

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  File? _selectedImage;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    Global.setUserData(UserDataModel(
      token: Global.userData!.token,
      userId: Global.userData!.userId,
      name: Global.userData!.name,
      email: Global.userData!.email,
      mobile: Global.userData!.mobile,
      country: Global.userData!.country,
      iso2: Global.userData!.iso2,
      profileImage: Global.userData!.profileImage,
      referralCode: Global.userData!.referralCode,
      // Keep the chosen language (this used to reset it to English).
      language: Global.currentLanguage,
      emailVerified: Global.userData!.emailVerified,
      mobileVerified: Global.userData!.mobileVerified,
      fcm: Global.userData!.fcm,
    ));
    context.read<UserProfileBloc>().add(FetchUserProfile());
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );
    if (image == null) return;

    // The avatar is a circle on every surface it appears on, so the photo is
    // framed here rather than centre-cropped at display time.
    if (!mounted) return;
    final cropped = await ImageCropScreen.push(
      context,
      imagePath: image.path,
      aspectRatio: 1,
      circleGuide: true,
      title: AppLocalizations.of(context)?.cmnAdjustProfilePhoto ??
          'Adjust profile photo',
      // profile_image caps at 2 MB server-side; stay under it with margin so a
      // rejected upload never loses the crop the customer just made.
      maxBytes: 1700 * 1024,
    );
    // Backing out of the cropper cancels the pick: they chose a photo and then
    // declined to frame it.
    if (cropped == null || !mounted) return;

    setState(() {
      _selectedImage = File(cropped);
    });
  }

  void _showSnack(String message, {Color? background}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: background,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _toggleEdit() {
    if (AppHelpers.isDemo) {
      _showSnack(AppHelpers.demoModeMessage);
      return;
    }
    setState(() {
      _isEditing = !_isEditing;
      if (!_isEditing) {
        _selectedImage = null;
      }
    });
  }

  void _saveProfile() {
    if (AppHelpers.isDemo) {
      _showSnack(AppHelpers.demoModeMessage);
      return;
    }

    if (_formKey.currentState!.validate()) {
      if (_selectedImage != null || _nameController.text.isNotEmpty) {
        context.read<UserProfileBloc>().add(
              UpdateUserProfile(
                userName: _nameController.text.trim(),
                userImage: _selectedImage,
              ),
            );
        setState(() {
          _isEditing = false;
        });
      } else {
        _showSnack(AppLocalizations.of(context)!
            .pleaseSelectAnImageAndEnterYourName);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return CustomScaffold(
      backgroundColor: context.ds.bg,
      appBar: DsSubPageBar(title: AppLocalizations.of(context)!.profile),
      showViewCart: false,
      body: BlocConsumer<UserProfileBloc, UserProfileState>(
        listener: (context, state) {
          if (state is UserProfileFailed) {
            _showSnack(state.error, background: colorScheme.error);
          } else if (state is UserProfileLoaded) {
            _selectedImage = null;
          }
        },
        builder: (context, state) {
          final isLoggedIn =
              Global.userData != null && (Global.userData!.token.isNotEmpty);

          if (!isLoggedIn) {
            return _NotLoggedInView(colorScheme: colorScheme);
          }

          if (state is UserProfileLoading) {
            return _LoadingView(colorScheme: colorScheme);
          }

          if (state is UserProfileLoaded) {
            final userData = state.userData.data!;

            if (!_isEditing && _nameController.text.isEmpty) {
              _nameController.text = userData.name ?? '';
            }

            return SingleChildScrollView(
              padding: DsLayout.pageInsets(context,
                  top: DsSpace.lg,
                  bottom: DsSpace.xxl,
                  // Tablets: forms at the form width.
                  maxWidth: context.isTablet ? DsSize.maxFormWidth : DsSize.maxContentWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHero(userData, colorScheme),
                  const SizedBox(height: DsSpace.lg),
                  if (_isEditing)
                    _buildEditForm(colorScheme)
                  else
                    _buildViewActions(colorScheme),
                  const SizedBox(height: DsSpace.xl),
                  _buildDetailsCard(userData, colorScheme),
                ],
              ),
            );
          }

          if (state is UserProfileFailed) {
            return _ErrorView(
              colorScheme: colorScheme,
              onRetry: () =>
                  context.read<UserProfileBloc>().add(FetchUserProfile()),
            );
          }

          return _EmptyView(colorScheme: colorScheme);
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  Widget _buildHero(dynamic userData, ColorScheme colorScheme) {
    final ds = context.ds;
    final hasRemoteImage =
        userData.profileImage != null && userData.profileImage!.isNotEmpty;

    return DsCard(
      padding: const EdgeInsets.symmetric(
          vertical: DsSpace.xxl, horizontal: DsSpace.xl),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: ds.brandText, width: 2),
                ),
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: ds.brandSoft,
                  backgroundImage: _selectedImage != null
                      ? FileImage(_selectedImage!) as ImageProvider
                      : (hasRemoteImage
                          ? NetworkImage(userData.profileImage!)
                          : null),
                  child: _selectedImage == null && !hasRemoteImage
                      ? Icon(
                          Icons.person_outline,
                          size: 50,
                          color: ds.onBrandSoft,
                        )
                      : null,
                ),
              ),
              if (_isEditing)
                Positioned(
                  bottom: -6,
                  right: -6,
                  child: Semantics(
                    button: true,
                    label: AppLocalizations.of(context)!.cmnAdjustProfilePhoto,
                    child: InkResponse(
                      radius: 24,
                      onTap: AppHelpers.isDemo
                          ? () => _showSnack(AppHelpers.demoModeMessage)
                          : _pickImage,
                      child: SizedBox(
                        width: 48,
                        height: 48,
                        child: Center(
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color:
                                  AppHelpers.isDemo ? ds.textMuted : ds.brand,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: ds.surface,
                                width: 2.5,
                              ),
                            ),
                            child: Icon(
                              Icons.camera_alt_rounded,
                              color: ds.onBrand,
                              size: 18,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: DsSpace.lg),
          Text(
            userData.name ??
                AppLocalizations.of(context)?.cmnNoName ??
                'No Name',
            style: DsText.stat(ds),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: DsSpace.xs),
          Text(
            userData.email ??
                AppLocalizations.of(context)?.cmnNoEmail ??
                'No Email',
            style: DsText.subtitle(ds),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: DsSpace.sm),
          if ((userData.email ?? '').toString().trim().isNotEmpty)
            Builder(
              builder: (context) {
                Future<void> openEmailVerification() async {
                  await GoRouter.of(context).push(AppRoutes.emailVerification);
                  if (!context.mounted) return;
                  context.read<UserProfileBloc>().add(FetchUserProfile());
                }

                return _VerificationAction(
                  verified: (userData.emailVerifiedAt ?? '')
                      .toString()
                      .trim()
                      .isNotEmpty,
                  onVerify: openEmailVerification,
                  // Lets a verified user re-open the verification page to
                  onEdit: openEmailVerification,
                );
              },
            )
          else
            _AddFieldAction(
              label: AppLocalizations.of(context)!.addEmail,
              onTap: () async {
                await GoRouter.of(context).push(AppRoutes.emailVerification);
                if (!mounted) return;
                context.read<UserProfileBloc>().add(FetchUserProfile());
              },
            ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  Widget _buildViewActions(ColorScheme colorScheme) {
    return DsButton(
      label: AppLocalizations.of(context)!.editProfile,
      icon: Icons.edit_outlined,
      variant: DsButtonVariant.tonal,
      onPressed: _toggleEdit,
    );
  }

  // ---------------------------------------------------------------------------
  Widget _buildEditForm(ColorScheme colorScheme) {
    return Form(
      key: _formKey,
      child: DsCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DsTextField(
              controller: _nameController,
              hint: AppLocalizations.of(context)!.pleaseEnterYourName,
              prefixIcon: const Icon(Icons.person_outline),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return AppLocalizations.of(context)!.pleaseEnterYourName;
                }
                if (value.trim().length < 2) {
                  return AppLocalizations.of(context)!
                      .nameMustBeAtLeast2Characters;
                }
                return null;
              },
            ),
            const SizedBox(height: DsSpace.lg),
            Row(
              children: [
                Expanded(
                  child: DsButton(
                    label: AppLocalizations.of(context)!.cancel,
                    variant: DsButtonVariant.outline,
                    onPressed: _toggleEdit,
                  ),
                ),
                const SizedBox(width: DsSpace.md),
                Expanded(
                  child: DsButton(
                    label: AppLocalizations.of(context)!.saveChanges,
                    icon: Icons.check_rounded,
                    onPressed: _saveProfile,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  Widget _buildDetailsCard(dynamic userData, ColorScheme colorScheme) {
    final l = AppLocalizations.of(context)!;

    final bool hasMobile =
        (userData.mobile ?? '').toString().trim().isNotEmpty;
    final bool mobileVerified =
        (userData.mobileVerifiedAt ?? '').toString().trim().isNotEmpty;

    Future<void> openMobileVerification() async {
      await GoRouter.of(context).push(AppRoutes.mobileVerification);
      if (!mounted) return;
      context.read<UserProfileBloc>().add(FetchUserProfile());
    }

    final items = <_DetailEntry>[
      _DetailEntry(
        icon: Icons.phone_outlined,
        label: l.mobile,
        value: userData.mobile ?? l.notProvided,
        trailing: hasMobile
            ? _VerificationAction(
                verified: mobileVerified,
                onVerify: openMobileVerification,
                // Lets a verified user re-open the verification page to
                onEdit: openMobileVerification,
              )
            : _AddFieldAction(
                label: l.addMobile,
                onTap: openMobileVerification,
              ),
      ),
      _DetailEntry(
        icon: Icons.public_outlined,
        label: l.country,
        value: userData.country ?? l.notProvided,
      ),
      _DetailEntry(
        icon: Icons.account_balance_wallet_outlined,
        label: '${l.wallet} ${l.balance}',
        value:
            '${AppHelpers.currency}${userData.walletBalance?.toString() ?? '0'}',
        emphasis: true,
      ),
    ];

    final ds = context.ds;
    return DsCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
                DsSpace.lg, DsSpace.lg, DsSpace.lg, DsSpace.xs),
            child: Semantics(
              header: true,
              child: Text(l.accountInformation, style: DsText.sectionTitle(ds)),
            ),
          ),
          for (int i = 0; i < items.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 1,
                indent: DsSettingsTile.textInset,
                color: ds.divider,
              ),
            _buildInfoItem(
              items[i].icon,
              items[i].label,
              items[i].value,
              emphasis: items[i].emphasis,
              trailing: items[i].trailing,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoItem(
    IconData icon,
    String label,
    String value, {
    bool emphasis = false,
    Widget? trailing,
  }) {
    final ds = context.ds;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 64),
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: DsSpace.lg, vertical: DsSpace.md),
        child: Row(
          children: [
            Icon(icon, size: DsSize.icon, color: ds.text),
            const SizedBox(width: DsSpace.lg),
            Expanded(
              child: MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: DsText.caption(ds)),
                    const SizedBox(height: 2),
                    Text(
                      value,
                      style: DsText.cardTitle(ds).copyWith(
                        color: emphasis ? ds.brandText : ds.textStrong,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
class _DetailEntry {
  final IconData icon;
  final String label;
  final String value;
  final bool emphasis;
  final Widget? trailing;

  _DetailEntry({
    required this.icon,
    required this.label,
    required this.value,
    this.emphasis = false,
    this.trailing,
  });
}

class _VerificationAction extends StatelessWidget {
  final bool verified;
  final VoidCallback onVerify;
  final VoidCallback? onEdit;

  const _VerificationAction({
    required this.verified,
    required this.onVerify,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ds = context.ds;

    if (verified) {
      final badge = DsStatusPill(
        label: l10n.verified,
        tone: DsTone.success,
        icon: Icons.check_circle_rounded,
      );

      if (onEdit == null) return badge;

      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          badge,
          IconButton(
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined, size: 20),
            color: ds.brandText,
            tooltip: l10n.change,
          ),
        ],
      );
    }

    return _PillAction(label: l10n.verify, onTap: onVerify);
  }
}

class _AddFieldAction extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _AddFieldAction({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return _PillAction(label: label, icon: Icons.add, onTap: onTap);
  }
}

/// A small outlined brand pill with a 48dp tap area.
class _PillAction extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;
  const _PillAction({required this.label, this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: DsRadius.pillAll,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: DsSize.tapTarget),
          child: Center(
            widthFactor: 1,
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: DsSpace.md + 2, vertical: DsSpace.xs + 2),
              decoration: BoxDecoration(
                borderRadius: DsRadius.pillAll,
                border: Border.all(color: ds.brandText),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 16, color: ds.brandText),
                    const SizedBox(width: DsSpace.xs),
                  ],
                  Text(label,
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: ds.brandText)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
class _NotLoggedInView extends StatelessWidget {
  final ColorScheme colorScheme;
  const _NotLoggedInView({required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DsEmptyState(
      icon: Icons.person_outline,
      title: l10n.notLoggedIn,
      message: l10n.pleaseLoginToViewYourProfile,
      actionLabel: l10n.goToLogin,
      onAction: () => GoRouter.of(context).push(AppRoutes.login),
    );
  }
}

class _LoadingView extends StatelessWidget {
  final ColorScheme colorScheme;
  const _LoadingView({required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: DsLoader(label: AppLocalizations.of(context)!.loadingProfile),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final ColorScheme colorScheme;
  final VoidCallback onRetry;
  const _ErrorView({required this.colorScheme, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DsEmptyState(
      icon: Icons.error_outline,
      title: l10n.failedToLoadProfile,
      message: l10n.pleaseCheckConnection,
      actionLabel: l10n.tryAgain,
      onAction: onRetry,
    );
  }
}

class _EmptyView extends StatelessWidget {
  final ColorScheme colorScheme;
  const _EmptyView({required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    return DsEmptyState(
      icon: Icons.person_outline,
      title: AppLocalizations.of(context)!.noProfileDataAvailable,
    );
  }
}
