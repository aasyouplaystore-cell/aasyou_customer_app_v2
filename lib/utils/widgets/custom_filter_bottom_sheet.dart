import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/product_listing_page/bloc/filter_product/filter_product_event.dart';
import 'package:aasyou/screens/product_listing_page/model/filter_product_model.dart';
import 'package:aasyou/config/theme.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import '../../screens/product_listing_page/bloc/filter/filter_bloc.dart';
import '../../screens/product_listing_page/bloc/filter/filter_event.dart';
import '../../screens/product_listing_page/bloc/filter/filter_state.dart';
import '../../screens/product_listing_page/bloc/filter_product/filter_product_bloc.dart';
import '../../screens/product_listing_page/bloc/filter_product/filter_product_state.dart';
import '../../screens/product_listing_page/model/product_listing_type.dart';

enum FilterTab { categories, brands, attributes }

class CustomFilterBottomSheet extends StatefulWidget {
  final Function(List<FilterCategories>, List<FilterBrands>, List<AttributesValues>) onApplyFilters;
  final ProductListingType listingType;
  final List<int> categoryIds;
  final List<int> brandsIds;
  final String value;

  const CustomFilterBottomSheet({
    super.key,
    required this.onApplyFilters,
    required this.listingType,
    required this.categoryIds,
    required this.brandsIds,
    required this.value
  });

  @override
  State<CustomFilterBottomSheet> createState() => _CustomFilterBottomSheetState();

  static void show({
    required BuildContext context,
    required Function(List<FilterCategories>, List<FilterBrands>, List<AttributesValues>) onApplyFilters,
    required ProductListingType listingType,
    required List<int> categoryIds,
    required List<int> brandsIds,
    required String value
  }) {
    Widget body() => CustomFilterBottomSheet(
          onApplyFilters: onApplyFilters,
          listingType: listingType,
          categoryIds: categoryIds,
          brandsIds: brandsIds,
          value: value,
        );
    // Tablet: a full-height side panel at the end edge with a close button on top.
    if (dsSheetAsDialog(context)) {
      showDsDialogSheet<void>(
        context,
        placement: DsSheetPlacement.side,
        showClose: true,
        builder: (_) => body(),
      );
      return;
    }
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const DsFloatingCloseButton(),
          Expanded(child: body()),
        ],
      ),
    );
  }
}

class _CustomFilterBottomSheetState extends State<CustomFilterBottomSheet> {
  List<FilterCategories> allCategories = [];
  List<FilterBrands> allBrands = [];
  List<FilterAttributesValues> allAttributeGroups = [];

  String selectedTab = 'categories';

  @override
  void initState() {
    super.initState();
    if (widget.listingType == ProductListingType.category) {
      selectedTab = 'brands';
    }
    context.read<FilterProductBloc>().add(FetchFilterData(
      context: context,
      categorySlugs: null,
      brandSlugs: null,
      attributeIds: null,
      filterType: widget.listingType,
      value: widget.value,
    ));
    // context.read<FilterBrandsBloc>().add(FetchFilterBrands(categorySlug: '', brandsIds: widget.brandsIds));
    context.read<FilterBloc>().add(InitializeFilters());
  }

  void _clearFilters() {
    context.read<FilterBloc>().add(ClearAllFilters());
  }

  void _applyFilters(FilterState filterState) {
    // Filter and return only selected items
    final selectedCategories = allCategories
        .where((category) => filterState.selectedCategorySlugs.contains(category.slug))
        .toList();

    final selectedBrands = allBrands
        .where((brand) => filterState.selectedBrandSlugs.contains(brand.slug))
        .toList();

    final selectedAttributeValues = allAttributeGroups
        .expand((group) => group.values)
        .where((v) => v.id != null && filterState.selectedAttributeValueIds.contains(v.id))
        .toList();

    context.read<FilterBloc>().add(ApplyFilters());
    widget.onApplyFilters(selectedCategories, selectedBrands, selectedAttributeValues);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return BlocBuilder<FilterBloc, FilterState>(
      builder: (context, filterState) {
        return Material(
          color: ds.surface,
          borderRadius: DsRadius.sheetTop,
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              // Header with total filter count
              _buildHeader(filterState),
              Divider(height: 1, thickness: 1, color: ds.divider),

              // Content area with tabs and list
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildFilterTabs(filterState),
                    Expanded(
                      child: _buildContent(filterState),
                    ),
                  ],
                ),
              ),

              // Bottom buttons
              _buildBottomButtons(context, filterState),
            ],
          ),
        );
      },
    );
  }

  Widget _buildContent(FilterState filterState) {
    if (selectedTab == 'categories') {
      return _buildCategoriesList(filterState);
    } else if (selectedTab == 'brands') {
      return _buildBrandsList(filterState);
    } else if (selectedTab.startsWith('attribute_')) {
      final slug = selectedTab.substring('attribute_'.length);
      final group = allAttributeGroups.firstWhere(
            (g) => g.slug == slug,
        orElse: () => FilterAttributesValues(
            title: AppLocalizations.of(context)?.cmnUnknown ?? 'Unknown',
            values: []),
      );
      return _buildAttributeGroupList(group, filterState);
    }
    return _buildEmptyState(
        AppLocalizations.of(context)?.cmnInvalidTab ?? 'Invalid tab');
  }

  /// One checkbox row of a filter list (category, brand or attribute value).
  Widget _buildOptionRow({
    required String title,
    required bool isSelected,
    required bool isEnabled,
    required ValueChanged<bool?>? onChanged,
    Widget? leading,
  }) {
    final ds = context.ds;
    return CheckboxListTile(
      title: Row(
        children: [
          if (leading != null) ...[
            Opacity(opacity: isEnabled ? 1.0 : 0.5, child: leading),
            const SizedBox(width: DsSpace.md),
          ],
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isEnabled ? ds.textStrong : ds.textMuted,
                fontFamily: AppTheme.fontFamily,
              ),
            ),
          ),
        ],
      ),
      value: isSelected,
      onChanged: isEnabled ? onChanged : null,
      activeColor: ds.brand,
      checkColor: ds.onBrand,
      controlAffinity: ListTileControlAffinity.trailing,
      contentPadding: const EdgeInsets.symmetric(horizontal: DsSpace.lg),
      dense: true,
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _buildAttributeGroupList(FilterAttributesValues group, FilterState filterState) {
    return BlocBuilder<FilterProductBloc, FilterProductState>(
      builder:(BuildContext context, FilterProductState state) {
        if(state is FilterProductLoaded) {
          final values = group.values;
          if (values.isEmpty) {
            return _buildEmptyState(
                AppLocalizations.of(context)?.cmnNoValuesAvailable ??
                    'No values available');
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: DsSpace.sm),
            itemCount: values.length,
            itemBuilder: (context, index) {
              final value = values[index];
              final isSelected = filterState.selectedAttributeValueIds.contains(value.id);
              final isEnabled = value.enabled ?? true;

              return _buildOptionRow(
                title: value.title ?? AppLocalizations.of(context)?.cmnUnknown ?? 'Unknown',
                isSelected: isSelected,
                isEnabled: isEnabled,
                onChanged: (bool? checked) {
                  if (value.id != null) {
                    context.read<FilterBloc>().add(
                      ToggleAttributeValueSelection(value.id!),
                    );
                  }
                },
              );
            },
          );
        }
        return _buildLoading();
      }
    );

  }

  Widget _buildLoading() {
    return Center(
      child: CircularProgressIndicator(color: context.ds.brand),
    );
  }

  Widget _buildHeader(FilterState filterState) {
    final ds = context.ds;
    return Padding(
      padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.xl, DsSpace.lg, DsSpace.md),
      child: Row(
        children: [
          Semantics(
            header: true,
            child: Text(
              AppLocalizations.of(context)!.filters,
              style: DsText.sectionTitle(ds).copyWith(fontFamily: AppTheme.fontFamily),
            ),
          ),
          if (filterState.hasActiveFilters) ...[
            const SizedBox(width: DsSpace.sm),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: ds.brandSoft,
                borderRadius: DsRadius.pillAll,
              ),
              child: Text(
                '${filterState.totalSelectedCount}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: ds.onBrandSoft,
                  fontFamily: AppTheme.fontFamily,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFilterTabs(FilterState filterState) {
    final ds = context.ds;
    return BlocBuilder<FilterProductBloc, FilterProductState>(
      builder: (context, state) {
        if (state is FilterProductLoaded) {
          allAttributeGroups = state.filterAttributesValues;
        }

        return Container(
          width: 116,
          color: ds.bg,
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: DsSpace.xs),
            children: [
              if (widget.listingType != ProductListingType.category)
                _buildFilterTab(
                  title: AppLocalizations.of(context)?.categories ?? 'Categories',
                  tabId: 'categories',
                  selectedCount: filterState.selectedCategoriesCount,
                ),
              if (widget.listingType != ProductListingType.brand)
                _buildFilterTab(
                  title: AppLocalizations.of(context)?.cmnBrands ?? 'Brands',
                  tabId: 'brands',
                  selectedCount: filterState.selectedBrandsCount,
                ),
              ...allAttributeGroups.map((group) {
                final selectedCount = group.values.where((v) => filterState.selectedAttributeValueIds.contains(v.id)).length;
                return _buildFilterTab(
                  title: group.title ??
                      AppLocalizations.of(context)?.cmnUnknown ??
                      'Unknown',
                  tabId: 'attribute_${group.slug}',
                  selectedCount: selectedCount,
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterTab({
    required String title,
    required String tabId,
    required int selectedCount,
  }) {
    final ds = context.ds;
    final isSelected = selectedTab == tabId;

    return Semantics(
      button: true,
      selected: isSelected,
      child: InkWell(
        onTap: () {
          setState(() {
            selectedTab = tabId;
          });
          final filterState = BlocProvider.of<FilterBloc>(context).state;
          context.read<FilterProductBloc>().add(FetchFilterData(
            context: context,
            categorySlugs: filterState.selectedCategorySlugs.toList(),
            brandSlugs: filterState.selectedBrandSlugs.toList(),
            attributeIds: filterState.selectedAttributeValueIds.toList(),
            filterType: widget.listingType,
            value: widget.value,
          ));
        },
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: DsSize.tapTarget),
          padding: const EdgeInsets.symmetric(horizontal: DsSpace.md, vertical: DsSpace.md),
          decoration: BoxDecoration(
            color: isSelected ? ds.surface : Colors.transparent,
            border: BorderDirectional(
              start: BorderSide(
                color: isSelected ? ds.brand : Colors.transparent,
                width: 4,
              ),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? ds.textStrong : ds.text,
                    fontFamily: AppTheme.fontFamily,
                  ),
                ),
              ),
              if (selectedCount > 0) ...[
                const SizedBox(width: DsSpace.xs),
                Container(
                  constraints: const BoxConstraints(minWidth: 20),
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: ds.brand,
                    borderRadius: DsRadius.pillAll,
                  ),
                  child: Text(
                    '$selectedCount',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: ds.onBrand,
                      fontFamily: AppTheme.fontFamily,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomButtons(BuildContext context, FilterState filterState) {
    final l10n = AppLocalizations.of(context);

    return DsBottomBar(
      child: Row(
        children: [
          // Clear Filters button
          Expanded(
            child: DsButton(
              label: l10n?.clearFilters ?? 'Clear Filters',
              variant: DsButtonVariant.outline,
              onPressed: filterState.hasActiveFilters ? _clearFilters : null,
            ),
          ),
          const SizedBox(width: DsSpace.md),
          // Apply Filters button
          Expanded(
            child: DsButton(
              label: l10n?.applyFilters ?? 'Apply Filters',
              onPressed: () => _applyFilters(filterState),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesList(FilterState filterState) {
    return BlocBuilder<FilterProductBloc, FilterProductState>(
      builder: (BuildContext context, FilterProductState state) {
        if (state is FilterProductLoading) {
          return _buildLoading();
        }

        if (state is FilterProductLoaded) {
          allCategories = state.filterCategories
              .where((category) => category.status == 'active')
              .toList();

          if (allCategories.isEmpty) {
            return _buildEmptyState(
                AppLocalizations.of(context)?.cmnNoCategoriesAvailable ??
                    'No categories available');
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: DsSpace.sm),
            itemCount: allCategories.length,
            itemBuilder: (context, index) {
              final category = allCategories[index];
              final isSelected = filterState.selectedCategorySlugs.contains(category.slug);

              return _buildCategoryItem(category, isSelected);
            },
          );
        }

        if (state is FilterProductFailed) {
          return _buildErrorState(
              AppLocalizations.of(context)?.cmnFailedToLoadCategories ??
                  'Failed to load categories');
        }

        return _buildLoading();
      },
    );
  }

  Widget _buildCategoryItem(FilterCategories category, bool isSelected) {
    return _buildOptionRow(
      title: category.title ?? AppLocalizations.of(context)?.cmnUnknown ?? 'Unknown',
      isSelected: isSelected,
      isEnabled: category.enabled ?? true,
      onChanged: (bool? value) {
        context.read<FilterBloc>().add(
          ToggleCategorySelection(category.slug!),
        );
      },
    );
  }

  Widget _buildBrandsList(FilterState filterState) {
    return BlocBuilder<FilterProductBloc, FilterProductState>(
      builder: (BuildContext context, FilterProductState state) {
        if (state is FilterProductLoading) {
          return _buildLoading();
        }

        if (state is FilterProductLoaded) {
          allBrands = state.filterBrands
              .where((brand) => brand.status == 'active')
              .toList();

          if (allBrands.isEmpty) {
            return _buildEmptyState(
                AppLocalizations.of(context)?.cmnNoBrandsAvailable ??
                    'No brands available');
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: DsSpace.sm),
            itemCount: allBrands.length,
            itemBuilder: (context, index) {
              final brand = allBrands[index];
              final isSelected = filterState.selectedBrandSlugs.contains(brand.slug);

              return _buildBrandItem(brand, isSelected);
            },
          );
        }

        if (state is FilterProductFailed) {
          return _buildErrorState(
              AppLocalizations.of(context)?.cmnFailedToLoadBrands ??
                  'Failed to load brands');
        }

        return _buildLoading();
      },
    );
  }

  Widget _buildBrandItem(FilterBrands brand, bool isSelected) {
    final ds = context.ds;
    return _buildOptionRow(
      title: brand.title ?? AppLocalizations.of(context)?.cmnUnknown ?? 'Unknown',
      isSelected: isSelected,
      isEnabled: brand.enabled ?? true,
      // #224 (client, 9 Dec 2026): a brand without a logo comes back as the server's grey "LOGO" picture
      // (assets/images/brand-placeholder.png); the row then shows just the brand's name.
      leading: brand.logo != null && brand.logo!.isNotEmpty && !isServerPlaceholderImage(brand.logo!)
          ? ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.network(
                brand.logo!,
                width: 32,
                height: 32,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: ds.surfaceMuted,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(Icons.image_outlined, size: 16, color: ds.textMuted),
                  );
                },
              ),
            )
          : null,
      onChanged: (bool? value) {
        context.read<FilterBloc>().add(
          ToggleBrandSelection(brand.slug!),
        );
      },
    );
  }

  Widget _buildEmptyState(String message) {
    final ds = context.ds;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(DsSpace.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.filter_list_off_rounded, size: 40, color: ds.textMuted),
            const SizedBox(height: DsSpace.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: DsText.subtitle(ds).copyWith(fontFamily: AppTheme.fontFamily),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String message) {
    final ds = context.ds;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(DsSpace.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, size: 40, color: ds.error),
            const SizedBox(height: DsSpace.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: ds.error, fontFamily: AppTheme.fontFamily),
            ),
          ],
        ),
      ),
    );
  }
}
