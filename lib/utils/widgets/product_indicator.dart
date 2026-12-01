import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../l10n/app_localizations.dart';

/// Accessible name for the veg / non-veg marker (customer-app-08).
/// Accepts both spellings the API uses ('non_veg' and 'non-veg').
/// Returns null for an unknown value so nothing wrong is announced.
String? productIndicatorSemanticLabel(String indicator, AppLocalizations? l10n) {
  if (l10n == null) return null;
  final normalised = indicator.trim().toLowerCase().replaceAll('-', '_');
  if (normalised == 'veg') return l10n.a11yVeg;
  if (normalised == 'non_veg' || normalised == 'nonveg') return l10n.a11yNonVeg;
  return null;
}

Widget productIndicator (String indicator) {
  return indicator.isNotEmpty ? Builder(
    builder: (context) => Semantics(
      label: productIndicatorSemanticLabel(
          indicator, AppLocalizations.of(context)),
      child: Container(
    width: 14.sp,
    height: 14.sp,
    padding: EdgeInsets.all(2.sp),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(
        color: indicator == 'veg' ? Colors.green : Colors.red,
        width: 1.5,
      ),
      borderRadius: BorderRadius.circular(4),
    ),
    child: Container(
      decoration: BoxDecoration(
        color: indicator == 'veg' ? Colors.green : Colors.red,
        shape: BoxShape.circle,
      ),
    ),
  ),
    ),
  ) : const SizedBox.shrink();
}
