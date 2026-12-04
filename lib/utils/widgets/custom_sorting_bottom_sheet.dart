import 'package:flutter/material.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import '../../model/sorting_model/sorting_model.dart';
import 'package:aasyou/config/theme.dart';
import 'package:aasyou/l10n/app_localizations.dart';

class CustomSortBottomSheet extends StatefulWidget {
  final SortType currentSortType;
  final bool isFromStore;
  final Function(SortOption) onSortSelected;

  const CustomSortBottomSheet({
    super.key,
    required this.currentSortType,
    this.isFromStore = false,
    required this.onSortSelected,
  });

  @override
  State<CustomSortBottomSheet> createState() => _CustomSortBottomSheetState();

  static void show({
    required BuildContext context,
    required SortType currentSortType,
    required Function(SortOption) onSortSelected,
    bool isFromStore = false,
  }) {
    // Tablet: a centred dialog with a close button on top.
    if (dsSheetAsDialog(context)) {
      showDsDialogSheet<void>(
        context,
        showClose: true,
        builder: (_) => CustomSortBottomSheet(
          currentSortType: currentSortType,
          onSortSelected: onSortSelected,
          isFromStore: isFromStore,
        ),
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
          CustomSortBottomSheet(
            currentSortType: currentSortType,
            onSortSelected: onSortSelected,
            isFromStore: isFromStore,
          ),
        ],
      ),
    );
  }
}

class _CustomSortBottomSheetState extends State<CustomSortBottomSheet> {
  late SortType selectedSortType;

  @override
  void initState() {
    super.initState();
    selectedSortType = widget.currentSortType;
  }

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final options = widget.isFromStore ? SortOption.sortOptionsForStores : SortOption.sortOptions;
    return Material(
      color: ds.surface,
      borderRadius: DsRadius.sheetTop,
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.xl, DsSpace.lg, DsSpace.md),
            child: Row(
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    AppLocalizations.of(context)?.cmnSortBy ?? 'Sort by',
                    style: DsText.sectionTitle(ds).copyWith(fontFamily: AppTheme.fontFamily),
                  ),
                ),
              ],
            ),
          ),

          Divider(height: 1, thickness: 1, color: ds.divider),

          // Sort options
          Flexible(
            child: RadioGroup<SortType>(
              groupValue: selectedSortType,
              onChanged: (SortType? value) {
                if (value != null) {
                  setState(() {
                    selectedSortType = value;
                  });
                  final sortOption = widget.isFromStore ? SortOption.sortOptionsForStores.firstWhere(
                        (option) => option.type == value,
                  ) : SortOption.sortOptions.firstWhere(
                        (option) => option.type == value,
                  );
                  widget.onSortSelected(sortOption);
                  Navigator.pop(context);
                }
              },
              child: ListView.builder(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(vertical: DsSpace.sm),
                itemCount: options.length,
                itemBuilder: (context, index) {
                  final sortOption = options[index];
                  final isSelected = selectedSortType == sortOption.type;

                  return RadioListTile<SortType>(
                    title: Text(
                      sortOption.localizedName(AppLocalizations.of(context)),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                        color: ds.textStrong,
                        fontFamily: AppTheme.fontFamily,
                      ),
                    ),
                    value: sortOption.type,
                    radioScaleFactor: 1.0,
                    activeColor: ds.brand,
                    controlAffinity: ListTileControlAffinity.trailing,
                    contentPadding: const EdgeInsets.symmetric(horizontal: DsSpace.lg),
                    visualDensity: VisualDensity.compact,
                  );
                },
              ),
            ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom + DsSpace.sm),
        ],
      ),
    );
  }
}
