import 'package:flutter/material.dart';
import 'package:aasyou/widgets/ds/ds.dart';

/// "Filter" / "Sort" pill of a product listing (also used on the store page). An outlined pill with a
/// small icon; [selected] (a filter or sort is active) turns it into the soft brand pill with a tick.
class CustomFilterSortBtnWidget extends StatelessWidget {
  final IconData iconData;
  final String buttonName;
  final VoidCallback onTap;
  final bool selected;
  const CustomFilterSortBtnWidget({
    super.key,
    required this.iconData,
    required this.buttonName,
    required this.onTap,
    this.selected = false,
});

  @override
  Widget build(BuildContext context) {
    return DsPillChip(
      label: buttonName,
      icon: iconData,
      selected: selected,
      onTap: onTap,
    );
  }
}
