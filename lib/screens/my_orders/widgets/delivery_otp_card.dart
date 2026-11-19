import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import 'package:aasyou/config/theme.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/screens/my_orders/repo/order_repo.dart';

/// Loads the delivery code payload (`data` of GET .../delivery-otp) for a slug.
typedef DeliveryOtpLoader = Future<Map<String, dynamic>> Function(String orderSlug);

/// Delivery code (#6): the customer tells it to the rider at the door, and the
/// rider can mark the order Delivered only with it. Shown only while the
/// server asks riders for it (`required`) and the order is not done yet;
/// anything else (old orders, setting off, errors) renders nothing.
class DeliveryOtpCard extends StatefulWidget {
  const DeliveryOtpCard({super.key, required this.orderSlug, this.loader});

  final String orderSlug;

  /// Test seam; defaults to [OrderRepository.fetchDeliveryOtp].
  final DeliveryOtpLoader? loader;

  /// The code to show, or null when the card should stay hidden.
  static String? codeToShow(Map<String, dynamic> data) {
    final code = data['delivery_otp']?.toString().trim() ?? '';
    final required = data['required'] == true;
    final delivered = data['delivered'] == true;
    if (!required || delivered || code.isEmpty) return null;
    return code;
  }

  @override
  State<DeliveryOtpCard> createState() => _DeliveryOtpCardState();
}

class _DeliveryOtpCardState extends State<DeliveryOtpCard> {
  late final Future<Map<String, dynamic>> _future;

  @override
  void initState() {
    super.initState();
    final loader = widget.loader ?? OrderRepository().fetchDeliveryOtp;
    _future = loader(widget.orderSlug);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _future,
      builder: (context, snapshot) {
        final code = snapshot.hasData ? DeliveryOtpCard.codeToShow(snapshot.data!) : null;
        if (code == null) return const SizedBox.shrink();
        return _DeliveryOtpView(code: code);
      },
    );
  }
}

class _DeliveryOtpView extends StatelessWidget {
  const _DeliveryOtpView({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(top: 10.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppTheme.primaryColor.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.r),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(TablerIcons.shield_check, color: AppTheme.primaryColor, size: 20.r),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n?.deliveryOtpTitle ?? 'Delivery code',
                  style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 4.h),
                Text(
                  code,
                  style: TextStyle(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 6,
                    color: AppTheme.primaryColor,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  l10n?.deliveryOtpHint ?? 'Tell this code to the delivery partner at your door',
                  style: TextStyle(fontSize: 11.sp, color: theme.hintColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
