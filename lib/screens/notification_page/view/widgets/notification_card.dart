import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:aasyou/screens/notification_page/model/notification_list_model.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/screens/product_listing_page/model/product_listing_type.dart';
import '../../../../router/app_routes.dart';
import '../../bloc/notification_bloc.dart';
import 'package:aasyou/config/app_locales.dart';
import 'package:aasyou/l10n/app_localizations.dart';

class NotificationCard extends StatelessWidget {
  final NotificationItem notification;

  const NotificationCard({super.key, required this.notification});

  @override
  Widget build(BuildContext context) {
    final ds = context.ds;
    final l10n = AppLocalizations.of(context);
    final isRead = notification.isRead ?? true;
    final type = notification.type ?? '';
    final metadata = notification.metadata;
    final subtitle = _getSubtitle(metadata, type);
    final (tileColor, iconColor) = _tileColors(ds, notification.type ?? 'general');
    final time = _formatRelativeTime(notification.createdAt);

    return DsCard(
      margin: const EdgeInsets.only(bottom: DsSpace.sm),
      padding: const EdgeInsets.symmetric(
          horizontal: DsSpace.lg, vertical: DsSpace.md),
      onTap: () => _handleTap(context, notification.type ?? 'general', metadata),
      semanticLabel: isRead ? null : (l10n?.dsUnread ?? 'unread'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: tileColor, shape: BoxShape.circle),
            child: Icon(
              _iconForType(notification.type ?? 'general'),
              color: iconColor,
              size: 22,
            ),
          ),
          const SizedBox(width: DsSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        notification.title ??
                            AppLocalizations.of(context)?.cmnNotification ??
                            'Notification',
                        style: DsText.cardTitle(ds).copyWith(
                          fontSize: 15,
                          fontWeight: isRead ? FontWeight.w600 : FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (!isRead)
                      Padding(
                        padding: const EdgeInsets.only(
                            left: DsSpace.sm, top: DsSpace.xs + 1),
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: ds.brand,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  notification.message ?? '',
                  style: DsText.subtitle(ds),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: DsSpace.xs),
                  Text(
                    subtitle,
                    style: DsText.caption(ds).copyWith(
                        color: ds.brandText, fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (time.isNotEmpty) ...[
                  const SizedBox(height: DsSpace.sm),
                  Text(time, style: DsText.caption(ds)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'new_order':
        return Icons.shopping_bag_outlined;
      case 'order_update':
        return Icons.shopping_bag_outlined;
      case 'return_order_update':
        return Icons.assignment_return_outlined;
      case 'offer':
        return Icons.local_offer_outlined;
      case 'wallet_transaction':
        return Icons.account_balance_wallet_outlined;
      default:
        return Icons.notifications_outlined;
    }
  }

  /// Soft tile and icon colour per kind: orders blue, returns amber, offers violet, wallet green, rest brand.
  (Color, Color) _tileColors(DsPalette ds, String type) {
    switch (type) {
      case 'new_order':
      case 'order_update':
        return (ds.infoSoft, ds.info);
      case 'return_order':
      case 'return_order_update':
        return (ds.warningSoft, ds.warning);
      case 'offer':
      case 'promotion':
        return (ds.accentSoft, ds.accent);
      case 'wallet_transaction':
      case 'wallet':
      case 'settlement_process':
      case 'settlement_create':
      case 'withdrawal_request':
        return (ds.successSoft, ds.success);
      default:
        return (ds.brandSoft, ds.onBrandSoft);
    }
  }

  String? _getSubtitle(Map<String, dynamic>? meta, String type) {
    if (meta == null) return null;
    final l10n = AppLocales.current;
    if (type.contains('OrderItemReturnUpdated')) {
      return l10n.cmnNotifItemReturn(
          '${meta['order_item_id']}', '${meta['return_status']}');
    } else if (type.contains('SellerSettlementSettled')) {
      return l10n.cmnNotifSettlementSettled(
          '${meta['settlement_reference']}', '${meta['settled_at']}');
    } else if (type.contains('WalletTransactionOccurred')) {
      return l10n.cmnNotifWalletTransaction('${meta['wallet_transaction_id']}',
          '${meta['transaction_type']}', '${meta['status']}');
    } else if (type.contains('SellerSettlementCreated')) {
      return l10n.cmnNotifStatement(
          '${meta['seller_statement_id']}', '${meta['entry_type']}');
    } else if (type.contains('SellerWithdrawalStatusUpdated')) {
      return l10n.cmnNotifWithdrawalRequest(
          '${meta['withdrawal_request_id']}', '${meta['new_status']}');
    }
    return null;
  }

  void _handleTap(BuildContext context, String simplifiedType, Map<String, dynamic>? metadata) {
    if (metadata == null) return;
    String? route;
    Map<String, dynamic> extra = {};
    switch (simplifiedType) {
      case 'order':
        route = AppRoutes.deliveryTracking;
        extra['order-slug'] = metadata['order_slug'];
        break;
      case 'new_order':
        route = AppRoutes.deliveryTracking;
        extra['order-slug'] = metadata['order_slug'];
        break;
      case 'delivery':
        route = AppRoutes.deliveryTracking;
        extra['order-slug'] = metadata['order_slug'];
        break;
      case 'order_update':
        route = AppRoutes.deliveryTracking;
        extra['order-slug'] = metadata['order_slug'];
        break;
      case 'Delivered':
        route = AppRoutes.orderDetail;
        extra['order-slug'] = metadata['order_slug'];
        break;
      case 'return_order':
        route = AppRoutes.orderDetail;
        extra['order-slug'] = metadata['order_slug'];
        break;
      case 'return_order_update':
        route = AppRoutes.orderDetail;
        extra['order-slug'] = metadata['order_slug'];
        break;
      case 'wallet_transaction':
        route = AppRoutes.transactions;
        break;
      case 'product':
          route = AppRoutes.productDetailPage;
          extra['productSlug'] = metadata['slug'];
        break;
      case 'featured_section':
        route = AppRoutes.productListing;
        extra['isTheirMoreCategory'] = false;
        extra['title'] = metadata['title'];
        extra['logo'] = metadata['image'];
        extra['totalProduct'] = 10;
        extra['type'] = ProductListingType.featuredSection;
        extra['identifier'] = metadata['slug'];

        break;
      case 'category':
        route = AppRoutes.productListing;
        extra['isTheirMoreCategory'] = false;
        extra['title'] = metadata['title'];
        extra['logo'] = metadata['image'];
        extra['totalProduct'] = 10;
        extra['type'] = ProductListingType.category;
        extra['identifier'] = metadata['slug'];
        break;
      case 'brand':
        route = AppRoutes.productListing;
        extra['isTheirMoreCategory'] = false;
        extra['title'] = metadata['title'];
        extra['logo'] = metadata['image'];
        extra['totalProduct'] = 10;
        extra['type'] = ProductListingType.brand;
        extra['identifier'] = metadata['slug'];
        break;
      case 'store':
        route = AppRoutes.nearbyStoreDetails;
        extra['store-slug'] = metadata['slug'];
        extra['store-name'] = metadata['title'];
        break;
      default:
        return;
    }

    if (route.isNotEmpty) {
      GoRouter.of(context).push(route, extra: extra);
    }
    context.read<NotificationBloc>().add(MarkAsReadSpecificNotification(notificationId: notification.id.toString()));
    // Optionally mark as read: context.read<NotificationBloc>().add(MarkAsRead(notification.id));
  }

  String _formatRelativeTime(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) return '';
    try {
      final dt = DateTime.parse(isoDate).toLocal();
      final now = DateTime.now();
      final diff = now.difference(dt);
      final l10n = AppLocales.current;
      if (diff.inDays > 1) return l10n.cmnDaysAgo(diff.inDays);
      if (diff.inDays == 1) return l10n.cmnYesterday;
      if (diff.inHours > 0) return l10n.cmnHoursAgo(diff.inHours);
      if (diff.inMinutes > 0) return l10n.cmnMinutesAgo(diff.inMinutes);
      return l10n.cmnJustNow;
    } catch (_) {
      return isoDate;
    }
  }
}