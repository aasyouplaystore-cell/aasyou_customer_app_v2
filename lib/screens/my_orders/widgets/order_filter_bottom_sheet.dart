// lib/screens/my_orders/widgets/order_filter_sheet.dart

import 'package:flutter/material.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import '../model/order_filter_model.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import '../model/order_labels.dart';

class OrderFilterSheet extends StatefulWidget {
  final List<String> dateOptions; // from settings API
  final List<String> sortOptions; // from settings API
  final OrderFilter currentFilter;
  final ValueChanged<OrderFilter> onApply;

  const OrderFilterSheet({
    super.key,
    required this.dateOptions,
    required this.sortOptions,
    required this.currentFilter,
    required this.onApply,
  });

  static Future<void> show({
    required BuildContext context,
    required List<String> dateOptions,
    required List<String> sortOptions,
    required OrderFilter currentFilter,
    required ValueChanged<OrderFilter> onApply,
  }) {
    return showDsSheet<void>(
      context,
      useRootNavigator: true,
      builder: (_) => OrderFilterSheet(
        dateOptions: dateOptions,
        sortOptions: sortOptions,
        currentFilter: currentFilter,
        onApply: onApply,
      ),
    );
  }

  @override
  State<OrderFilterSheet> createState() => _OrderFilterSheetState();
}

class _OrderFilterSheetState extends State<OrderFilterSheet> {
  late String? _selectedDateFilter;
  late String? _selectedStatusSort;
  late String? _selectedBilling;

  /// Billing-type options are fixed (not settings-driven): where the bill
  /// came from — online orders, store-counter (POS) bills, or khata (udhaar).
  static const List<String> _billingOptions = ['online', 'offline', 'khata'];

  @override
  void initState() {
    super.initState();
    _selectedDateFilter = widget.currentFilter.selectedDateFilter;
    _selectedStatusSort = widget.currentFilter.selectedStatusSort;
    _selectedBilling = widget.currentFilter.selectedBilling;
  }

  void _toggleBilling(String billing) {
    setState(() {
      _selectedBilling = _selectedBilling == billing ? null : billing;
    });
  }

  void _toggleStatus(String status) {
    setState(() {
      if (_selectedDateFilter == status) {
        _selectedDateFilter = null;
        return;
      } else {
        _selectedDateFilter = status;
        return;
      }
    });
  }

  void _toggleSort(String sort) {
    setState(() {
      if (_selectedStatusSort == sort) {
        _selectedStatusSort = null;
        return;
      } else {
        _selectedStatusSort = sort;
        return;
      }
    });
  }

  void _clearAll() {
    setState(() {
      _selectedDateFilter = null;
      _selectedStatusSort = null;
      _selectedBilling = null;
    });
    widget.onApply(OrderFilter(
      selectedDateFilter: _selectedDateFilter,
      selectedStatusSort: _selectedStatusSort,
      selectedBilling: _selectedBilling,
    ));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return DsSheet(
      title: l10n?.filters ?? 'Filters',
      trailing: TextButton(
        onPressed: _clearAll,
        child: Text(l10n?.ordClearAll ?? 'Clear all'),
      ),
      footer: DsButton(
        label: l10n?.applyFilters ?? 'Apply filters',
        onPressed: _selectedStatusSort == null &&
                _selectedDateFilter == null &&
                _selectedBilling == null
            ? null
            : () {
                widget.onApply(OrderFilter(
                  selectedDateFilter: _selectedDateFilter,
                  selectedStatusSort: _selectedStatusSort,
                  selectedBilling: _selectedBilling,
                ));
                Navigator.pop(context);
              },
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date range (single-select)
            _SectionLabel(label: l10n?.ordDateRange ?? 'Date Range'),
            _ChipWrap(
              options: widget.dateOptions,
              labelFor: (o) => orderDateRangeLabel(l10n, o),
              selected:
                  _selectedDateFilter != null ? {_selectedDateFilter!} : {},
              onTap: _toggleStatus,
            ),
            // Sort by status (single-select)
            _SectionLabel(label: l10n?.ordSortBy ?? 'Sort by'),
            _ChipWrap(
              options: widget.sortOptions,
              labelFor: (o) => orderStatusLabel(l10n, o),
              selected:
                  _selectedStatusSort != null ? {_selectedStatusSort!} : {},
              onTap: _toggleSort,
            ),
            // Billing type (single-select): online = app/website orders, offline = store (POS)
            // bills, khata = udhaar bills.
            _SectionLabel(label: l10n?.ordBilling ?? 'Billing'),
            _ChipWrap(
              options: _billingOptions,
              labelFor: (o) => orderBillingLabel(l10n, o),
              selected: _selectedBilling != null ? {_selectedBilling!} : {},
              onTap: _toggleBilling,
            ),
            const SizedBox(height: DsSpace.sm),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, DsSpace.lg, 0, DsSpace.xs),
      child: Semantics(
        header: true,
        child: Text(label, style: DsText.label(ds)),
      ),
    );
  }
}

class _ChipWrap extends StatelessWidget {
  final List<String> options;
  final Set<String> selected;
  final ValueChanged<String> onTap;
  final String Function(String option) labelFor;

  const _ChipWrap({
    required this.options,
    required this.selected,
    required this.onTap,
    required this.labelFor,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: DsSpace.sm,
      children: [
        for (final option in options)
          DsPillChip(
            label: labelFor(option),
            selected: selected.contains(option),
            onTap: () => onTap(option),
          ),
      ],
    );
  }
}
