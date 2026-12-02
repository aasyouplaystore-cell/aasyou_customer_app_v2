import 'package:aasyou/config/global.dart';
import 'package:aasyou/model/user_data_model/user_data_model.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/widgets/ds/ds_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';

/// Top card of the Account tab (Paytm style): avatar, name, mobile / email, a verified tick and an edit
/// button. Signed out it turns into a "Sign in" card. Reads [Global.userDataNotifier], as the old header did.
class AccountProfileCard extends StatelessWidget {
  const AccountProfileCard({super.key});

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = context.l10n;
    return ValueListenableBuilder<UserDataModel?>(
      valueListenable: Global.userDataNotifier,
      builder: (context, userData, _) {
        final loggedIn = userData != null && userData.token.isNotEmpty;
        final name = userData?.name ?? '';
        final email = userData?.email ?? '';
        final mobile = userData?.mobile ?? '';
        final photo = userData?.profileImage ?? '';
        final hasPhoto = photo.isNotEmpty && photo != 'profile_image';
        // Hive keeps the profile's verified-at timestamp (or 'true' from login); empty / 'null' / 'false' = not verified.
        final flag = (loggedIn ? userData.mobileVerified : null)?.trim().toLowerCase() ?? '';
        final verified = flag.isNotEmpty && flag != 'null' && flag != 'false' && flag != '0';
        final contact = [if (mobile.isNotEmpty) mobile, if (email.isNotEmpty) email];

        return DsCard(
          onTap: () => GoRouter.of(context).push(loggedIn ? AppRoutes.userProfile : AppRoutes.login),
          semanticLabel: loggedIn ? l10n.editProfile : l10n.signIn,
          padding: const EdgeInsets.all(DsSpace.lg),
          child: Row(
            children: [
              ExcludeSemantics(
                child: CircleAvatar(
                  radius: 28,
                  backgroundColor: ds.brandSoft,
                  foregroundImage: hasPhoto ? NetworkImage(photo) : null,
                  child: loggedIn && name.isNotEmpty
                      ? Text(
                          _initials(name),
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: ds.onBrandSoft),
                        )
                      : Icon(TablerIcons.user, color: ds.onBrandSoft, size: 26),
                ),
              ),
              const SizedBox(width: DsSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            name.isNotEmpty ? name : l10n.signIn,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: DsText.sectionTitle(ds),
                          ),
                        ),
                        if (verified) ...[
                          const SizedBox(width: DsSpace.xs + 2),
                          Tooltip(
                            message: l10n.verified,
                            child: Icon(Icons.verified_rounded, size: 20, color: ds.success),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    if (loggedIn)
                      for (final line in contact)
                        Text(line, maxLines: 1, overflow: TextOverflow.ellipsis, style: DsText.subtitle(ds))
                    else
                      Text(l10n.acctSignInHint, style: DsText.subtitle(ds)),
                  ],
                ),
              ),
              const SizedBox(width: DsSpace.sm),
              ExcludeSemantics(
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: ds.brandSoft, shape: BoxShape.circle),
                  child: Icon(loggedIn ? TablerIcons.edit : TablerIcons.login, size: 22, color: ds.onBrandSoft),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    final first = parts.first.characters.first.toUpperCase();
    if (parts.length == 1) return first;
    return first + parts.last.characters.first.toUpperCase();
  }
}
