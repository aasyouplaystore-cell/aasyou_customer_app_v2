import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../config/helper.dart';
import '../../../l10n/app_localizations.dart';
import 'package:aasyou/widgets/ds/ds.dart';

enum DeliveryType { rush, regular }

class DeliveryTypeWidget extends StatelessWidget {
  final DeliveryType? selectedDeliveryType;
  final ValueChanged<DeliveryType> onDeliveryTypeChanged;
  final double? rushDeliveryCharge;
  final double? regularDeliveryCharge;
  final bool isRushDeliveryDisabled;

  const DeliveryTypeWidget({
    super.key,
    this.selectedDeliveryType,
    required this.onDeliveryTypeChanged,
    this.rushDeliveryCharge,
    this.regularDeliveryCharge,
    this.isRushDeliveryDisabled = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    // If rush is disabled but rush is currently selected → auto-switch to regular
    if (isRushDeliveryDisabled && selectedDeliveryType == DeliveryType.rush) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        onDeliveryTypeChanged(DeliveryType.regular);
      });
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.ds.surface,
        borderRadius: DsRadius.cardAll,
        boxShadow: DsShadow.card(context.ds),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n?.deliveryType ?? 'Delivery Type',
            style: TextStyle(
              fontSize: isTablet(context) ? 24 : 16,
              fontWeight: FontWeight.w700,
              color: context.ds.textStrong,
            ),
          ),
          const SizedBox(height: 12),
          _buildDeliveryOption(
            context: context,
            deliveryType: DeliveryType.rush,
            title: l10n?.rushDelivery ?? 'Rush Delivery',
            subtitle: l10n?.prioritizedDeliveryForYourUrgentNeeds ??
                'Prioritized delivery for your urgent needs.',
            extraCharge: rushDeliveryCharge,
            l10n: l10n,
          ),
          const SizedBox(height: 8),
          _buildDeliveryOption(
            context: context,
            deliveryType: DeliveryType.regular,
            title: l10n?.regularDelivery ?? 'Regular Delivery',
            subtitle: l10n?.standardDeliveryWithNoExtraCharges ??
                'Standard delivery with no extra charges.',
            extraCharge: regularDeliveryCharge,
            l10n: l10n,
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryOption({
    required BuildContext context,
    required DeliveryType deliveryType,
    required String title,
    required String subtitle,
    double? extraCharge,
    required AppLocalizations? l10n,
  }) {
    final bool isEnabled =
        deliveryType == DeliveryType.regular || !isRushDeliveryDisabled;
    final bool isSelected = selectedDeliveryType == deliveryType;

    return Opacity(
      opacity: isEnabled ? 1.0 : 0.5,
      child: InkWell(
        onTap: isEnabled
            ? () {
                // Always allow selecting regular
                if (deliveryType == DeliveryType.rush &&
                    isRushDeliveryDisabled) {
                  return;
                }
                onDeliveryTypeChanged(deliveryType);
              }
            : null,
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          // Customer redesign: selected option = brand outline on a soft brand fill.
          decoration: BoxDecoration(
            borderRadius: DsRadius.tileAll,
            border: isSelected
                ? Border.all(color: context.ds.brandText, width: 1.5)
                : Border.all(color: context.ds.divider),
            color: isSelected ? context.ds.brandSoft : Colors.transparent,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (deliveryType == DeliveryType.rush) ...[
                // Amber "Fastest option" pill (dark amber text on its soft fill: AA, was white on #FFAA0C).
                Container(
                  height: 26,
                  decoration: BoxDecoration(
                    color: context.ds.warningSoft,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.bolt, size: 16, color: context.ds.warning),
                      const SizedBox(width: 2),
                      Text(
                        AppLocalizations.of(context)?.shopFastestOption ?? 'Fastest Option',
                        style: DsText.pill(context.ds.warning),
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isEnabled)
                    RadioGroup<DeliveryType>(
                      groupValue: selectedDeliveryType,
                      onChanged: (DeliveryType? value) {
                        if (value != null) {
                          onDeliveryTypeChanged(value);
                        }
                      },
                      child: Radio<DeliveryType>(
                        value: deliveryType,
                        side: BorderSide(color: context.ds.brandText),
                        activeColor: context.ds.isDark ? context.ds.brandText : context.ds.brand,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                      ),
                    )
                  else
                    Radio<DeliveryType>(
                      value: deliveryType,
                      side: BorderSide(color: context.ds.brandText),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                    ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              title,
                              style: TextStyle(
                                fontSize: isTablet(context) ? 18 : 14,
                                fontWeight: FontWeight.w600,
                                color: context.ds.textStrong,
                              ),
                            ),
                            // You can add price tag here if you want
                            if (extraCharge != null && extraCharge > 0)
                              Text(
                                '+${AppHelpers.currency}${extraCharge.toStringAsFixed(2)}',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: context.ds.brandText,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                          ],
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: isTablet(context) ? 14 : 12,
                            color: context.ds.textMuted,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
