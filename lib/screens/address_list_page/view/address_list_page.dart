import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/screens/address_list_page/bloc/get_address_list_bloc/get_address_list_bloc.dart';
import 'package:aasyou/screens/address_list_page/model/get_address_list_model.dart';
import 'package:aasyou/utils/widgets/custom_circular_progress_indicator.dart';
import 'package:aasyou/utils/widgets/custom_scaffold/custom_scaffold.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import '../widgets/address_card.dart';

import '../../../l10n/app_localizations.dart';
import '../../../services/address/selected_address_hive.dart';
import '../../home_page/widgets/quick_access_widget.dart';

class AddressListPage extends StatefulWidget {
  const AddressListPage({super.key});

  @override
  State<AddressListPage> createState() => _AddressListPageState();
}

class _AddressListPageState extends State<AddressListPage> {
  int? selectedAddressId;

  @override
  void initState() {
    super.initState();
    selectedAddressId = HiveSelectedAddressHelper.getSelectedAddress()?.id;
    context.read<GetAddressListBloc>().add(FetchUserAddressList());
  }

  void _loadSelectedAddress() {
    final selectedAddress = HiveSelectedAddressHelper.getSelectedAddress();
    setState(() {
      selectedAddressId = selectedAddress?.id;
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CustomScaffold(
      showViewCart: false,
      showAppBar: true,
      appBar: DsSubPageBar(title: l10n?.myAddresses ?? 'My Addresses'),
      backgroundColor: context.ds.bg,
      body: BlocBuilder<GetAddressListBloc, GetAddressListState>(
        builder: (context, state) {
          if (state is GetAddressListLoading) {
            return const CustomCircularProgressIndicator();
          } else if (state is GetAddressListLoaded) {
            return _buildAddressList(state);
          } else if (state is GetAddressListFailed) {
            return _buildErrorState(state.error);
          } else {
            return _buildEmptyState();
          }
        },
      ),
      // The old floating "+" is now a full-width bar; an empty list has its own "Add address" button.
      bottomNavigationBar: BlocBuilder<GetAddressListBloc, GetAddressListState>(
        builder: (context, state) {
          if (state is! GetAddressListLoaded || state.addressList.isEmpty) {
            return const SizedBox.shrink();
          }
          return DsBottomBar(
            // Tablets: the button centred at the form width instead of edge to edge.
            child: DsContent(
              maxWidth: DsLayout.capFor(context, tablet: DsSize.maxFormWidth),
              child: DsButton(
                label: l10n?.addAddress ?? 'Add Address',
                icon: Icons.add_rounded,
                onPressed: _navigateToAddAddress,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAddressList(GetAddressListLoaded state) {
    if (state.addressList.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: () async {
        context.read<GetAddressListBloc>().add(FetchUserAddressList());
      },
      child: context.isExpanded
          ? _buildAddressGrid(state)
          : ListView.builder(
              // Portrait tablet: the cards exactly as wide as the "Add Address" button under them (form
              // width; pageInsets keeps a 16dp gutter inside its cap, the bottom bar keeps it outside).
              padding: DsLayout.pageInsets(context,
                  top: DsSpace.md,
                  bottom: DsSpace.xxl,
                  maxWidth: context.isTablet ? DsSize.maxFormWidth + 2 * DsSpace.lg : DsSize.maxContentWidth),
              itemCount: state.addressList.length,
              itemBuilder: (context, index) {
                final address = state.addressList[index];
                return _buildAddressCard(address);
              },
            ),
    );
  }

  /// Landscape tablet: two address cards per row inside a centred [DsSize.maxPageWidth] column.
  Widget _buildAddressGrid(GetAddressListLoaded state) {
    final list = state.addressList;
    return ListView.builder(
      key: const Key('address-grid'),
      padding: DsLayout.pageInsets(context, top: DsSpace.md, bottom: DsSpace.xxl, maxWidth: DsSize.maxPageWidth),
      itemCount: (list.length + 1) ~/ 2,
      itemBuilder: (context, row) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _buildAddressCard(list[row * 2])),
          const SizedBox(width: DsSpace.md),
          Expanded(
            child: row * 2 + 1 < list.length ? _buildAddressCard(list[row * 2 + 1]) : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressCard(AddressListData address) {
    return AddressCard(
      addressType: address.addressType,
      address: formatAddress(address),
      selected: address.id != null && address.id == selectedAddressId,
      onEdit: () => _navigateToEditAddress(address),
      onDelete: () => _showDeleteDialog(address),
    );
  }

  Widget _buildEmptyState() {
    final l10n = AppLocalizations.of(context)!;
    return DsEmptyState(
      icon: TablerIcons.map_pin_off,
      title: l10n.noAddressFound,
      message: l10n.addYourFirstAddressToStart,
      actionLabel: l10n.addAddress,
      onAction: _navigateToAddAddress,
    );
  }

  Widget _buildErrorState(String error) {
    final l10n = AppLocalizations.of(context);
    return DsEmptyState(
      icon: TablerIcons.alert_circle,
      title: l10n?.somethingWentWrong ?? 'Something went wrong',
      message: error,
      actionLabel: l10n?.retry ?? 'Retry',
      onAction: () => context.read<GetAddressListBloc>().add(FetchUserAddressList()),
    );
  }

  void _navigateToAddAddress() async {
    await GoRouter.of(context).push(
      AppRoutes.locationPicker,
      extra: {
        'isFromAddressPage': true,
        'isEdit': false
      },
    );
    _loadSelectedAddress();
  }

  void _navigateToEditAddress(AddressListData address) async {
    await GoRouter.of(context).push(
      AppRoutes.locationPicker,
      extra: {
        'isFromAddressPage': true,
        'lat': double.parse(address.latitude!),
        'lng': double.parse(address.longitude!),
        'address': '${address.addressLine1 ?? ''}${address.addressLine2 != null ? ', ${address.addressLine2}' : ''}',
        'isEdit': true,
        'addressId': address.id,
        'addressType': address.addressType
      },
    );
    // Reload selected address when coming back
    _loadSelectedAddress();
  }

  void _showDeleteDialog(AddressListData address) => showDeleteAddressDialog(context, address);
}
