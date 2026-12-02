import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:aasyou/utils/widgets/custom_circular_progress_indicator.dart';
import 'package:aasyou/utils/widgets/custom_scaffold/custom_scaffold.dart';
import 'package:aasyou/utils/widgets/empty_states_page.dart';
import 'package:aasyou/utils/widgets/custom_refresh_indicator.dart';
import 'package:aasyou/widgets/ds/ds.dart';

import '../bloc/delivery_zone/delivery_zone_bloc.dart';
import '../widgets/delivery_zone_card.dart';
import 'package:aasyou/l10n/app_localizations.dart';

class DeliveryZoneListingPage extends StatefulWidget {
  const DeliveryZoneListingPage({super.key});

  @override
  State<DeliveryZoneListingPage> createState() =>
      _DeliveryZoneListingPageState();
}

class _DeliveryZoneListingPageState extends State<DeliveryZoneListingPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  late DeliveryZoneBloc _bloc;
  Timer? _debounceTimer;
  String _currentSearchQuery = '';

  @override
  void initState() {
    super.initState();
    _bloc = context.read<DeliveryZoneBloc>();
    _bloc.add(FetchDeliveryZones(perPage: 15, searchQuery: ''));
    _scrollController.addListener(_onScroll);
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    _debounceTimer?.cancel();

    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      final searchQuery = _searchController.text.trim();

      if (_currentSearchQuery != searchQuery) {
        _currentSearchQuery = searchQuery;
        _performSearch(searchQuery);
      }
    });
  }

  void _performSearch(String searchQuery) {
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
    _bloc.add(FetchDeliveryZones(perPage: 15, searchQuery: searchQuery));
  }

  void _clearSearch() {
    setState(() {
      _searchController.clear();
      _currentSearchQuery = '';
    });
    FocusScope.of(context).unfocus();
    _performSearch('');
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        _bloc.state is DeliveryZoneLoaded) {
      final state = _bloc.state as DeliveryZoneLoaded;
      if (!state.hasReachedMax) {
        _bloc.add(LoadMoreDeliveryZones(
          perPage: 15,
          searchQuery: _currentSearchQuery,
        ));
      }
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
        showViewCart: false,
        backgroundColor: context.ds.bg,
        appBar: DsSubPageBar(
          title: AppLocalizations.of(context)?.deliveryZones ?? 'Delivery Zones',
          bottom: _buildSearchBar(),
        ),
        body: CustomRefreshIndicator(
          onRefresh: () async {
            _bloc.add(FetchDeliveryZones(
              perPage: 15,
              searchQuery: _currentSearchQuery,
            ));
          },
          child: BlocBuilder<DeliveryZoneBloc, DeliveryZoneState>(
              builder: (context, state) {
            if (state is DeliveryZoneInitial || state is DeliveryZoneLoading) {
              return const CustomCircularProgressIndicator();
            }

            if (state is DeliveryZoneFailed) {
              return NoStorePage(
                onRetry: () {
                  _bloc.add(FetchDeliveryZones(
                    searchQuery: _currentSearchQuery,
                  ));
                },
              );
            }

            if (state is DeliveryZoneLoaded) {
              final deliveryZones = state.deliveryZoneData;

              if (deliveryZones.isEmpty) {
                return NoStorePage(
                  onRetry: _clearSearch,
                );
              }

              return ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: DsLayout.pageInsets(context, top: DsSpace.md, bottom: DsSpace.xxl),
                  controller: _scrollController,
                  itemCount:
                      deliveryZones.length + (state.hasReachedMax ? 0 : 1),
                  itemBuilder: (context, index) {
                    if (index >= deliveryZones.length) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: CustomCircularProgressIndicator(),
                      );
                    }

                    return DeliveryZoneCard(
                      zone: deliveryZones[index],
                    );
                  });
            }

            return const SizedBox.shrink();
          }),
        ));
  }

  Widget _buildSearchBar() {
    return ValueListenableBuilder(
      valueListenable: _searchController,
      builder: (context, TextEditingValue value, __) {
        return DsSearchField(
          controller: _searchController,
          fillColor: context.ds.bg,
          hint: AppLocalizations.of(context)?.searchDeliveryZone ??
              'Search Delivery Zone',
          trailing: value.text.isNotEmpty
              ? IconButton(
                  tooltip: AppLocalizations.of(context)?.a11yClearText ?? 'Clear text',
                  icon: Icon(Icons.close, color: context.ds.textMuted),
                  onPressed: () {
                    if (_searchController.text.isNotEmpty) {
                      _clearSearch();
                    }
                  },
                )
              : null,
          onChanged: (value) {
            _onSearchChanged();
          },
          onSubmitted: (value) {
            _debounceTimer?.cancel();
            _currentSearchQuery = value.trim();
            _performSearch(_currentSearchQuery);
            FocusScope.of(context).unfocus();
          },
        );
      },
    );
  }
}
