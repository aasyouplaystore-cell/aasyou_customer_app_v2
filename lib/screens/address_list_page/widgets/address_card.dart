// Address card and delete dialog shared by the My Addresses page and the location sheet (B4 redesign).
// They only draw: the callers keep their blocs, routes and handlers.
import 'package:aasyou/config/helper.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/address_list_page/bloc/get_address_list_bloc/get_address_list_bloc.dart';
import 'package:aasyou/screens/address_list_page/model/get_address_list_model.dart';
import 'package:aasyou/utils/widgets/custom_toast.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

/// The kind of an address: home, work or anything else.
enum AddressKind { home, work, other }

AddressKind addressKindOf(String? addressType) => switch (addressType?.toLowerCase()) {
      'work' || 'office' => AddressKind.work,
      'home' => AddressKind.home,
      _ => AddressKind.other,
    };

/// "HOME" / "WORK" / the saved label in capitals.
String addressKindLabel(BuildContext context, String? addressType) {
  final l10n = AppLocalizations.of(context);
  switch (addressType?.toLowerCase()) {
    case 'home':
      return (l10n?.home ?? 'Home').toUpperCase();
    case 'work':
      return (l10n?.work ?? 'Work').toUpperCase();
    case 'other':
      return (l10n?.other ?? 'Other').toUpperCase();
  }
  final raw = capitalizeFirstLetter(addressType ?? '');
  return (raw.isEmpty ? (l10n?.other ?? 'Other') : raw).toUpperCase();
}

IconData addressKindIcon(AddressKind kind) => switch (kind) {
      AddressKind.home => TablerIcons.home,
      AddressKind.work => TablerIcons.building_skyscraper,
      AddressKind.other => TablerIcons.map_pin,
    };

/// One saved address: icon tile, kind chip, the address, an optional "Selected" tick and an edit / delete menu.
class AddressCard extends StatelessWidget {
  const AddressCard({
    super.key,
    required this.addressType,
    required this.address,
    this.selected = false,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.maxLines = 3,
    this.margin = const EdgeInsets.symmetric(vertical: DsSpace.xs + 2),
  });

  final String? addressType;
  final String address;

  /// Outlined in the brand colour with a "Selected" tick.
  final bool selected;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final int maxLines;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context);
    final kind = addressKindOf(addressType);
    final label = addressKindLabel(context, addressType);
    final hasMenu = onEdit != null || onDelete != null;
    final shape = RoundedRectangleBorder(
      borderRadius: DsRadius.cardAll,
      side: BorderSide(
        color: selected ? ds.brandText : (ds.isDark ? ds.divider : Colors.transparent),
        width: selected ? 1.5 : 0.5,
      ),
    );
    return Semantics(
      container: true,
      button: onTap != null,
      selected: selected,
      label: [label, if (selected) l10n?.addrSelected ?? 'Selected', address].join(', '),
      excludeSemantics: true,
      onTap: onTap,
      child: Container(
        margin: margin,
        decoration: ShapeDecoration(
          shape: shape,
          shadows: DsShadow.card(ds),
          color: ds.surface,
        ),
        child: Material(
          color: Colors.transparent,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.fromLTRB(DsSpace.md + 2, DsSpace.md + 2, hasMenu ? 0 : DsSpace.md + 2, DsSpace.md + 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(color: ds.brandSoft, shape: BoxShape.circle),
                      child: Icon(addressKindIcon(kind), size: 22, color: ds.onBrandSoft),
                    ),
                  ),
                  const SizedBox(width: DsSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: DsSpace.sm,
                          runSpacing: DsSpace.xs,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: ds.textStrong,
                                letterSpacing: 0.4,
                              ),
                            ),
                            if (selected)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(color: ds.brandSoft, borderRadius: DsRadius.pillAll),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.check_rounded, size: 14, color: ds.onBrandSoft),
                                    const SizedBox(width: 2),
                                    Text(
                                      l10n?.addrSelected ?? 'Selected',
                                      style: DsText.pill(ds.onBrandSoft),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: DsSpace.xs),
                        Text(
                          address,
                          maxLines: maxLines,
                          overflow: TextOverflow.ellipsis,
                          style: DsText.body(ds).copyWith(color: ds.text),
                        ),
                      ],
                    ),
                  ),
                  if (hasMenu)
                    PopupMenuButton<String>(
                      tooltip: MaterialLocalizations.of(context).showMenuTooltip,
                      icon: Icon(Icons.more_vert, size: 22, color: ds.textMuted),
                      onSelected: (value) {
                        if (value == 'edit') {
                          onEdit?.call();
                        } else if (value == 'delete') {
                          onDelete?.call();
                        }
                      },
                      itemBuilder: (context) => [
                        if (onEdit != null)
                          PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(TablerIcons.edit, size: 18, color: ds.text),
                                const SizedBox(width: DsSpace.sm),
                                Text(AppLocalizations.of(context)!.edit),
                              ],
                            ),
                          ),
                        if (onDelete != null)
                          PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(TablerIcons.trash, size: 18, color: ds.error),
                                const SizedBox(width: DsSpace.sm),
                                Text(AppLocalizations.of(context)!.delete, style: TextStyle(color: ds.error)),
                              ],
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Delete this address?" dialog. It closes itself when the bloc reports the address removed (or the delete
/// failed, with a toast) - the same flow the address page and the location sheet always had.
void showDeleteAddressDialog(BuildContext context, AddressListData address) {
  showDialog(
    context: context,
    builder: (context) => BlocListener<GetAddressListBloc, GetAddressListState>(
      listener: (context, state) {
        if (state is GetAddressListLoaded) {
          if (state.isRemoved) {
            Navigator.pop(context);
          }
        } else if (state is GetAddressListFailed) {
          Navigator.pop(context);
          ToastManager.show(
            context: context,
            message: AppLocalizations.of(context)?.failedToDeleteAddress ?? 'Failed to delete address',
            type: ToastType.error,
          );
        }
      },
      child: Builder(
        builder: (context) {
          final l10n = AppLocalizations.of(context);
          return DsDialog(
            icon: Icons.delete_outline_rounded,
            tone: DsTone.error,
            title: l10n?.deleteAddress ?? 'Delete Address',
            message: l10n?.areYouSureYouWantToDeleteThisAddress ?? 'Are you sure you want to delete this address?',
            actions: [
              DsButton(
                label: l10n?.cancel ?? 'Cancel',
                variant: DsButtonVariant.outline,
                onPressed: () => Navigator.pop(context),
              ),
              BlocBuilder<GetAddressListBloc, GetAddressListState>(
                builder: (context, state) {
                  bool isRemoving = false;
                  if (state is GetAddressListLoaded) {
                    isRemoving = state.isRemoving;
                  }
                  return DsButton(
                    label: l10n?.delete ?? 'Delete',
                    destructive: true,
                    loading: isRemoving,
                    onPressed: () {
                      context.read<GetAddressListBloc>().add(
                            RemoveAddressRequest(addressId: address.id!),
                          );
                    },
                  );
                },
              ),
            ],
          );
        },
      ),
    ),
  );
}
