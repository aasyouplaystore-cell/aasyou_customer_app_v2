import 'package:animations/animations.dart';
import 'package:flutter/material.dart' hide Feedback;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/screens/my_orders/bloc/delivery_boy_feedback/delivery_boy_feedback_bloc.dart';
import 'package:aasyou/screens/my_orders/bloc/order_detail/order_detail_bloc.dart';
import 'package:aasyou/screens/my_orders/model/order_detail_model.dart';
import 'package:aasyou/screens/my_orders/widgets/delivery_boy_feedback_bottom_sheet.dart';
import 'package:aasyou/screens/product_detail_page/bloc/product_feedback/product_feedback_bloc.dart';
import 'package:aasyou/screens/seller_page/bloc/seller_feedback/seller_feedback_bloc.dart';
import 'package:aasyou/screens/seller_page/widgets/seller_feedback_bottomsheet.dart';
import 'package:aasyou/utils/widgets/custom_circular_progress_indicator.dart';
import 'package:aasyou/utils/widgets/custom_image_container.dart';
import 'package:aasyou/utils/widgets/custom_scaffold/custom_scaffold.dart';
import 'package:aasyou/utils/widgets/custom_toast.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:aasyou/widgets/ds/ds.dart';

import '../../product_detail_page/view/product_detail_page.dart';
import '../widgets/product_not_found_widget.dart';
import 'package:aasyou/config/app_locales.dart';
import 'package:aasyou/utils/store_name_display.dart';

class RateYourExpPage extends StatefulWidget {
  final String orderSlug;
  final int orderId;

  const RateYourExpPage({
    super.key,
    required this.orderSlug,
    required this.orderId,
  });

  @override
  State<RateYourExpPage> createState() => _RateYourExpPageState();
}

class _RateYourExpPageState extends State<RateYourExpPage> {
  bool _hasChanges =
      false;

  @override
  void initState() {
    super.initState();
    // Fetch order details
    context.read<OrderDetailBloc>().add(
          FetchOrderDetail(orderSlug: widget.orderSlug),
        );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          GoRouter.of(context).pop(_hasChanges);
        }
      },
      child: CustomScaffold(
        showViewCart: false,
        backgroundColor: context.ds.bg,
        title: AppLocalizations.of(context)!.rateYourExperience,
        showAppBar: true,
        body: DsContent(
          maxWidth: DsLayout.capFor(context, tablet: DsSize.maxFormWidth),
          child: MultiBlocListener(
            listeners: [
              BlocListener<ProductFeedbackBloc, ProductFeedbackState>(
                listener: (context, state) {
                  if (state is ProductFeedbackLoaded) {
                    setState(() {
                      _hasChanges = true;
                    });

                    context
                        .read<ProductFeedbackBloc>()
                        .add(ResetProductFeedback());
                    context.read<OrderDetailBloc>().add(
                          FetchOrderDetail(orderSlug: widget.orderSlug),
                        );
                  } else if (state is ProductFeedbackFailure) {
                    context
                        .read<ProductFeedbackBloc>()
                        .add(ResetProductFeedback());
                  }
                },
              ),
            ],
            child: BlocBuilder<OrderDetailBloc, OrderDetailState>(
              builder: (context, state) {
                if (state is OrderDetailLoading) {
                  return const Center(child: CustomCircularProgressIndicator());
                }
                if (state is! OrderDetailLoaded) {
                  return Center(
                      child: Text(AppLocalizations.of(context)!.failedToLoadOrderDetails));
                }

                final orderData = state.cartData.first.data;
                final items = orderData?.items ?? [];

                return _buildBody(
                    items, orderData?.items.length.toString() ?? '0');
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(List<OrderItems> items, String totalItems) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: DsSpace.xl),
      child: Column(
        children: [
          // Give hero feedback
          Padding(
            padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.md, DsSpace.lg, DsSpace.md),
            child: buildDeliveryFeedbackCard(context),
          ),

          // seller wise cards
          Padding(
            padding: const EdgeInsets.fromLTRB(DsSpace.lg, 0, DsSpace.lg, DsSpace.md),
            child: OrderItemsCard(
              items: items,
              totalItems: totalItems,
              orderSlug: widget.orderSlug,
              orderId: widget.orderId,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildDeliveryFeedbackCard(BuildContext context) {
    final state = context.watch<OrderDetailBloc>().state;
    if (state is! OrderDetailLoaded) return const SizedBox.shrink();

    final orderData = state.cartData.first.data;
    final deliveryBoyId = orderData?.deliveryBoyId;
    final deliveryBoyName = orderData?.deliveryBoyName ??
        AppLocalizations.of(context)!.ordDeliveryHero;
    final bool isFeedbackGiven = orderData?.isDeliveryFeedbackGiven ?? false;
    final DeliveryFeedback? feedback =
        orderData?.deliveryFeedback.isNotEmpty == true
            ? orderData!.deliveryFeedback.first
            : null;

    if (deliveryBoyId == null) return const SizedBox.shrink();

    Future<void> openFeedbackSheet() async {
      // Resolved once, here: the sheet builder re-runs on every sheet rebuild (keyboard, insets), and by then
      // this card's context can already be unmounted (the order reloads) - a read there is a null-check crash.
      final feedbackBloc = context.read<DeliveryBoyFeedbackBloc>();
      final result = await (dsSheetAsDialog(context)
          ? showDsDialogSheet<bool>(
        context,
        builder: (_) => BlocProvider.value(
          value: feedbackBloc,
          child: DeliveryBoyFeedbackSheet(
            orderSlug: widget.orderSlug,
            orderId: widget.orderId,
            deliveryBoyId: deliveryBoyId,
            feedbackId: feedback?.id,
            initialTitle: feedback?.title,
            initialDescription: feedback?.description,
            initialRating: feedback?.rating,
          ),
        ),
      )
          : showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => BlocProvider.value(
          value: feedbackBloc,
          child: DeliveryBoyFeedbackSheet(
            orderSlug: widget.orderSlug,
            orderId: widget.orderId,
            deliveryBoyId: deliveryBoyId,
            feedbackId: feedback?.id,
            initialTitle: feedback?.title,
            initialDescription: feedback?.description,
            initialRating: feedback?.rating,
          ),
        ),
      ));

      if (result == true) {
        setState(() => _hasChanges = true);
        if (context.mounted) {
          context.read<OrderDetailBloc>().add(
                FetchOrderDetail(orderSlug: widget.orderSlug),
              );
        }
      }
    }

    final ds = context.ds;
    return DsCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isFeedbackGiven
                      ? AppLocalizations.of(context)!.editYourFeedbackFor(deliveryBoyName)
                      : AppLocalizations.of(context)!.giveYourDeliveryHeroFeedback,
                  style: DsText.cardTitle(ds),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: DsSpace.sm),
                DsButton(
                  label: isFeedbackGiven
                      ? AppLocalizations.of(context)!.editFeedback
                      : AppLocalizations.of(context)!.leaveFeedback,
                  variant: DsButtonVariant.outline,
                  expand: false,
                  onPressed: openFeedbackSheet,
                ),
              ],
            ),
          ),
          const SizedBox(width: DsSpace.md),
          const CustomImageContainer(
            imagePath: 'assets/images/delivery-feedback.png',
            width: 80,
            height: 80,
            fit: BoxFit.contain,
          ),
        ],
      ),
    );
  }
}

Map<String, List<OrderItems>> groupCartItemsByStore(List<OrderItems> items) {
  Map<String, List<OrderItems>> groupedItems = {};

  for (var item in items) {
    String storeKey = item.store?.name ?? AppLocales.current.ordUnknownStore;
    if (!groupedItems.containsKey(storeKey)) {
      groupedItems[storeKey] = [];
    }
    groupedItems[storeKey]!.add(item);
  }
  return groupedItems;
}

class OrderItemsCard extends StatelessWidget {
  final List<OrderItems> items;
  final String totalItems;
  final String orderSlug;
  final int orderId;
  final VoidCallback? onAddMoreItems;
  final Color? priceColor;
  final Color? originalPriceColor;

  const OrderItemsCard({
    super.key,
    required this.items,
    required this.totalItems,
    required this.orderSlug,
    required this.orderId,
    this.onAddMoreItems,
    this.priceColor,
    this.originalPriceColor,
  });

  @override
  Widget build(BuildContext context) {
    final groupedItems = groupCartItemsByStore(items);
    return Column(
      children: groupedItems.entries.map((entry) {
        final storeName = entry.key;
        final storeItems = entry.value;

        return Container(
          margin: const EdgeInsets.only(bottom: DsSpace.md),
          decoration: BoxDecoration(
            color: context.ds.surface,
            borderRadius: DsRadius.cardAll,
            boxShadow: DsShadow.card(context.ds),
          ),
          child: StoreCartSection(
            orderId: orderId,
            orderSlug: orderSlug,
            storeName: storeName,
            items: storeItems,
            deliveryTime: totalItems,
            onAddMoreItems: onAddMoreItems,
            priceColor: priceColor,
            originalPriceColor: originalPriceColor,
          ),
        );
      }).toList(),
    );
  }
}

class StoreCartSection extends StatelessWidget {
  final String storeName;
  final String orderSlug;
  final int orderId;
  final List<OrderItems> items;
  final String deliveryTime;
  final VoidCallback? onAddMoreItems;
  final Color? priceColor;
  final Color? originalPriceColor;

  const StoreCartSection({
    super.key,
    required this.storeName,
    required this.orderSlug,
    required this.orderId,
    required this.items,
    required this.deliveryTime,
    this.onAddMoreItems,
    this.priceColor,
    this.originalPriceColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStoreHeader(context),
        ...items.map(
          (item) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 0),
            child: _buildCartItem(context, item),
          ),
        ),
        _buildProductFeedbackSection(context)
      ],
    );
  }

  Widget _buildStoreHeader(BuildContext context) {
    // Find existing seller feedback
    SellerFeedbackData? existingFeedback;
    final sellerId = items.first.sellerId;
    if (sellerId != null) {
      final orderState = context.watch<OrderDetailBloc>().state;
      if (orderState is OrderDetailLoaded) {
        final orderData = orderState.cartData.first.data;
        final sellerFeedbacks = orderData?.sellerFeedbacks;
        if (sellerFeedbacks != null) {
          for (var sellerFeedback in sellerFeedbacks) {
            if (sellerFeedback.sellerId == sellerId &&
                sellerFeedback.isFeedbackGiven == true &&
                sellerFeedback.feedback != null) {
              existingFeedback = sellerFeedback.feedback;
              break;
            }
          }
        }
      }
    }

    final ds = context.ds;
    Future<void> openSellerSheet() async {
      if (sellerId == null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ToastManager.show(
            context: context,
            message: AppLocalizations.of(context)!.sellerInformationNotAvailable,
            type: ToastType.error,
          );
        });
        return;
      }

      // Resolved once, here: the sheet builder re-runs on every sheet rebuild (keyboard, insets), and by then
      // this section's context can already be unmounted (the order reloads) - a read there is a null-check
      // crash (Crashlytics 602ee296).
      final feedbackBloc = context.read<SellerFeedbackBloc>();
      final result = await (dsSheetAsDialog(context)
          ? showDsDialogSheet<bool>(
        context,
        builder: (_) => BlocProvider.value(
          value: feedbackBloc,
          child: SellerFeedbackSheet(
            orderSlug: orderSlug,
            storeName: storeName,
            sellerId: sellerId,
            orderItemId: items.first.id!,
            feedbackId: existingFeedback?.id,
            initialTitle: existingFeedback?.title,
            initialDescription: existingFeedback?.description,
            initialRating: existingFeedback?.rating,
          ),
        ),
      )
          : showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => BlocProvider.value(
          value: feedbackBloc,
          child: SellerFeedbackSheet(
            orderSlug: orderSlug,
            storeName: storeName,
            sellerId: sellerId,
            orderItemId: items.first.id!,
            feedbackId: existingFeedback?.id,
            initialTitle: existingFeedback?.title,
            initialDescription: existingFeedback?.description,
            initialRating: existingFeedback?.rating,
          ),
        ),
      ));

      if (result == true) {
        if (context.mounted) {
          context.read<OrderDetailBloc>().add(FetchOrderDetail(orderSlug: orderSlug));
        }
      }
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.lg, DsSpace.lg, DsSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  storeName.toStoreDisplayName(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DsText.cardTitle(ds),
                ),
              ),
              const SizedBox(width: DsSpace.sm),
              Text(AppLocalizations.of(context)!.ordProductCount(items.length), style: DsText.caption(ds)),
            ],
          ),
          const SizedBox(height: DsSpace.sm),
          DsPillChip(
            icon: Icons.store_rounded,
            label: existingFeedback != null
                ? AppLocalizations.of(context)!.editSellerFeedback
                : AppLocalizations.of(context)!.leaveSellerFeedback,
            onTap: openSellerSheet,
          ),
        ],
      ),
    );
  }

  bool _isValidProduct(OrderDetailProduct product) {
    if (product.name == null) return false;
    return true;
  }

  Widget _buildCartItem(BuildContext context, OrderItems item) {
    final isValidProduct = _isValidProduct(item.product ?? OrderDetailProduct());

    return OpenContainer(
      clipBehavior: Clip.antiAlias,
      transitionDuration: const Duration(milliseconds: 500),
      transitionType: ContainerTransitionType.fade,
      closedElevation: 0,
      openElevation: 0,
      closedShape:
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      openShape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      closedColor: Colors.transparent,
      openColor: Colors.transparent,
      tappable: true,
      useRootNavigator: true,
      closedBuilder: (context, openContainer) {
        return Container(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: context.ds.divider)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: DsSpace.lg, vertical: DsSpace.md),
          child: Column(
            children: [
              Opacity(
                opacity: item.status == 'rejected' ? 0.2 : 1.0,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildProductImage(item.product?.image ?? '', item.title ?? ''),
                    const SizedBox(width: DsSpace.md),
                    Expanded(child: _buildProductInfo(item, context)),
                  ],
                ),
              ),
              SizedBox(height: 5.h),
              if (item.status == 'rejected')
                Text(
                  AppLocalizations.of(context)!.productNotApprovedBySeller,
                  style: TextStyle(color: context.ds.error),
                ),

              if (!isValidProduct)
                buildProductNotFoundBanner(context),
            ],
          ),
        );
      },
      openBuilder: (context, closeContainer) {
        return ProductDetailPage(
          productSlug: item.product!.slug!,
          initialData: ProductInitialData(
            title: item.product!.name!,
            mainImage: item.product!.image!,
          ),
          closeContainer: closeContainer,
        );
      },
    );
  }

  Widget _buildProductImage(String imageUrl, String name) {
    return DsNetImage(
      path: imageUrl,
      fallbackText: name,
      width: 56,
      height: 56,
      padding: const EdgeInsets.all(4),
      memCacheWidth: 160,
    );
  }

  Widget _buildProductInfo(OrderItems item, BuildContext context) {
    final ds = context.ds;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          item.title ?? '',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, height: 1.3, color: ds.textStrong),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        if ((item.variantTitle ?? '').isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(item.variantTitle!, style: DsText.caption(ds), maxLines: 2, overflow: TextOverflow.ellipsis),
        ],
      ],
    );
  }

  Widget _buildProductFeedbackSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.xs, DsSpace.lg, DsSpace.lg),
      child: DsButton(
        label: AppLocalizations.of(context)!.leaveItemFeedback,
        variant: DsButtonVariant.outline,
        icon: Icons.rate_review_outlined,
        onPressed: () async {
          await GoRouter.of(context).push(
            AppRoutes.rateYourExpComments,
            extra: {
              "orderSlug": orderSlug,
              "items": items,
            },
          );
        },
      ),
    );
  }
}
