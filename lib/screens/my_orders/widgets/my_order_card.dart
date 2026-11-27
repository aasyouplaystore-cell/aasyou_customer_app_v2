import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:aasyou/config/theme.dart';
import 'package:aasyou/utils/widgets/custom_button.dart';
import 'package:aasyou/utils/widgets/custom_image_container.dart';

import 'package:aasyou/l10n/app_localizations.dart';
import '../../../config/helper.dart';

class OrderDeliveryCard extends StatelessWidget {
  final String status;

  /// Localised text for [status]; [status] itself stays the raw English
  /// label because the card colour is picked from it.
  final String? statusLabel;
  final String dateTime;
  final List<String> productImages;
  final VoidCallback onRateOrder;
  final VoidCallback onTrackOrder;
  final bool isDelivered;
  final bool isDeliveryBoyAssigned;
  final String orderSlug;
  final String orderId;

  const OrderDeliveryCard({
    super.key,
    required this.status,
    this.statusLabel,
    required this.dateTime,
    required this.productImages,
    required this.onRateOrder,
    required this.onTrackOrder,
    required this.isDelivered,
    required this.isDeliveryBoyAssigned,
    required this.orderSlug,
    required this.orderId
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  TablerIcons.circle_filled,
                  size: 5.sp,
                  color: Colors.grey.shade500,
                ),
                SizedBox(width: 3.w),
                Text(
                  '${l10n?.orderId ?? 'Order ID'}: $orderId',
                  style: TextStyle(
                    fontSize: isTablet(context) ? 17 : 10.sp,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                // SizedBox(width: 6.w),
              ],
            ),
            const SizedBox(height: 10,),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  statusLabel ?? status,
                  style: TextStyle(
                    color: _getStatusColor(status),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                Text(
                  dateTime,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),
            // Divider above product images
            const Divider(),
            const SizedBox(height: 15),

            SizedBox(
                height: 80,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: productImages.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: EdgeInsets.only(
                        right: index < productImages.length - 1 ? 15 : 0,
                      ),
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: productImages[index].isNotEmpty ? CustomImageContainer(
                            imagePath:  productImages[index],
                            fit: BoxFit.contain,
                          ) : Icon(
                            TablerIcons.package,
                            size: 28,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

            const SizedBox(height: 15),
            // Divider below product images
           const Divider(),
            const SizedBox(height: 10),

            if(isDelivered)
              GestureDetector(
              onTap: onRateOrder,
              child: SizedBox(
                height: 45,
                width: double.infinity,
                child: CustomButton(
                  onPressed: onRateOrder,
                  child: Text(
                    l10n?.rateOrder ?? 'Rate Order',
                    style: TextStyle(
                      fontSize: isTablet(context) ? 18 : 15.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            )
            else if(!isDelivered && isDeliveryBoyAssigned)
              GestureDetector(
                onTap: onTrackOrder,
                child: SizedBox(
                  height: 45,
                  width: double.infinity,
                  child: CustomButton(
                    onPressed: onTrackOrder,
                    child: Text(
                      l10n?.ordTrackYourOrder ?? 'Track your order',
                      style: TextStyle(
                        fontSize: isTablet(context) ? 18 : 15.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              )
            else
              Container(
                height: 45,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.05),
                  border: Border.all(
                    color: AppTheme.primaryColor
                  ),
                  borderRadius: BorderRadius.circular(8)
                ),
                alignment: Alignment.center,
                child: Text(
                  statusLabel ?? removeUnderscores(status),
                  style: TextStyle(
                    fontSize: isTablet(context) ? 18 : 15.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
          ],
        ),
      ),
    );
  }


  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'cancelled':
        return Colors.red;
      case 'processing':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }
}