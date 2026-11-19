import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:aasyou/config/api_base_helper.dart';
import 'package:aasyou/config/constant.dart';
import 'package:aasyou/config/security.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:dio/dio.dart' as dio;
import '../../../config/api_routes.dart';
import '../../../config/helper.dart';
import '../../cart_page/widgets/cart_product_item.dart';
import '../model/order_detail_model.dart';
import '../model/delivery_tracking_model.dart';

class OrderRepository {
  Future<Map<String, dynamic>> createOrder({
    required String paymentType,
    required String promoCode,
    required String giftCard,
    required int addressId,
    required bool rushDelivery,
    required bool useWallet,
    required String orderNote,
    String deliveryMode = 'delivery',
    String? customerGstin,
    String? customerLegalName,
    Map<String, dynamic>? paymentDetails,
    required Map<int, List<CartItemAttachment>>? attachments,
  }) async {
    try {
      final formData = dio.FormData();

      String? paymenttype;
      if(paymentType.isNotEmpty && paymentType != 'wallet'){
        paymenttype = paymentType == 'cod' ? paymentType : '${paymentType}Payment';
      } else if(paymentType == 'wallet') {
        paymenttype = paymentType;
      } else {
        paymenttype = '';
      }

      // GST invoice fields are sent ONLY for a structurally valid 15-char
      // GSTIN. A partial/malformed value is dropped entirely — otherwise
      // substring(0,2) below would throw a RangeError on a short string and
      // fail the whole (otherwise valid) checkout. The server still runs the
      // authoritative mod-36 checksum.
      final gstin = (customerGstin ?? '').trim().toUpperCase();
      final gstinValid = RegExp(
        r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z]{1}[1-9A-Z]{1}[A-Z]{1}[0-9A-Z]{1}$',
      ).hasMatch(gstin);

      formData.fields.addAll([
        MapEntry('payment_type', paymenttype),
        MapEntry('promo_code', promoCode),
        MapEntry('gift_card', giftCard),
        MapEntry('address_id', addressId.toString()),
        MapEntry('rush_delivery', rushDelivery ? '1' : '0'),
        MapEntry('use_wallet', useWallet ? '1' : '0'),
        MapEntry('order_note', orderNote),
        MapEntry('delivery_mode', deliveryMode),
        // GST invoice: only when a well-formed 15-char GSTIN is present.
        if (gstinValid) ...[
          MapEntry('customer_gstin', gstin),
          MapEntry('place_of_supply', gstin.substring(0, 2)),
          if (customerLegalName != null && customerLegalName.trim().isNotEmpty)
            MapEntry('customer_legal_name', customerLegalName.trim()),
        ],
        if (paymentType != 'flutterwave') MapEntry('redirect_url', AppConstant.baseUrl),
        // Add paymentDetails if needed (flatten them)
        ...?paymentDetails?.entries.map((e) => MapEntry(e.key, e.value.toString())),

      ]);

      if (attachments != null && attachments.isNotEmpty) {
        for (final entry in attachments.entries) {
          final productId = entry.key;
          final List<CartItemAttachment> attachmentList = entry.value;

          for (final attachment in attachmentList) {
            if (attachment.filePath.isEmpty) continue;

            final file = File(attachment.filePath);
            if (!await file.exists()) {
              log('⚠️ File not found: ${attachment.fileName} (Product ID: $productId)');
              continue;
            }

            formData.files.add(
              MapEntry(
                'attachments[$productId][]',
                await MultipartFile.fromFile(
                  attachment.filePath,
                  filename: attachment.fileName,
                ),
              ),
            );
          }
        }
      }

      final dioClient = dio.Dio(
        dio.BaseOptions(
          baseUrl: AppConstant.baseUrl, // adjust to your base
          connectTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 60),
          headers: headers,
        ),
      );

      final response = await dioClient.post(
        ApiRoutes.createOrderApi,
        data: formData,
      );

        if (response.statusCode == 200) {
          return response.data;
        } else {
          return {};
        }
      // return {};
    } catch (e) {
      throw ApiException(e.toString());
    }
  }

  Future<Map<String, dynamic>> fetchMyOrderList({
    required int perPage,
    required int page,
    required String dateFilter,
    required String statusFilter,
    String billingFilter = '', // online | offline | khata ('' = all)
  }) async {
    try{
      String dateFilterParam = '';
      String statusFilterParam = '';
      String billingFilterParam = '';
      if(dateFilter.isNotEmpty) {
        dateFilterParam = '&date_range=$dateFilter';
      }
      if(statusFilter.isNotEmpty) {
        statusFilterParam = '&status=$statusFilter';
      }
      if(billingFilter.isNotEmpty) {
        billingFilterParam = '&billing=$billingFilter';
      }
      final response = await AppHelpers.apiBaseHelper.getAPICall(
        '${ApiRoutes.getMyOrderApi}?page=$page&per_page=$perPage$dateFilterParam$statusFilterParam$billingFilterParam',
        {}
      );
      if(response.statusCode == 200 ){
        return response.data;
      }
      return {};
    }catch(e) {
      throw ApiException('Failed to get my orders list');
    }
  }

  Future<List<OrderDetailModel>> getOrderDetail({required String orderSlug,}) async {
    try{
      final response = await AppHelpers.apiBaseHelper.getAPICall(
        ApiRoutes.orderDetailApi+orderSlug,
        {},
      );

      if(response.statusCode == 200) {
        final List<OrderDetailModel> orderData = [];
        orderData.add(OrderDetailModel.fromJson(response.data));
        return orderData;
      } else {
        return [];
      }

    }catch(e){
      throw ApiException(e.toString());
    }
  }

  Future<DeliveryBoyTrackingModel?> getDeliveryTracking({required String orderSlug,}) async {
    try{
      final response = await AppHelpers.apiBaseHelper.getAPICall(
        '${ApiRoutes.orderDetailApi}$orderSlug/delivery-boy-location',
        {},
      );

      if(response.statusCode == 200) {
        return DeliveryBoyTrackingModel.fromJson(response.data);
      } else {
        return response.data;
      }
    }catch(e) {
      log('Hello Gello ${e.toString()}');
      throw ApiException(e.toString());
    }
  }

  Future<String> downloadInvoicePdf(String invoiceUrl) async {
    try {
      final response = await AppHelpers.apiBaseHelper.getAPICall(
        invoiceUrl,
        {}
      );
      if(response.data != null) {
        if (Platform.isAndroid) {
          await Permission.storage.request();
        }
        // Get the appropriate directory
        Directory? directory;
        if (Platform.isAndroid) {
          // For Android - use Downloads directory
          directory = Directory('/storage/emulated/0/Download');
          if (!await directory.exists()) {
            directory = await getExternalStorageDirectory();
          }
        } else if (Platform.isIOS) {
          // For iOS - use Documents directory (accessible in Files app)
          directory = await getApplicationDocumentsDirectory();
        }
        final fileName = 'invoice_${DateTime.now().millisecondsSinceEpoch}.pdf';
        final filePath = '${directory!.path}/$fileName';
        await AppHelpers.apiBaseHelper.downloadFile(
          url: invoiceUrl,
          cancelToken: CancelToken(),
          savePath: filePath,
          updateDownloadedPercentage: (received, total) { // Two parameters
            if (total != -1) {
              final percentage = (received / total * 100);
              log('Download: ${percentage.toStringAsFixed(0)}%');
            }
          },
        );
        return filePath;
      } else {
        return '';
      }
    } catch (e) {
      throw ApiException('Failed to download invoice: $e');
    }
  }

  Future<Map<String, dynamic>> returnOrderItemRequest({
    required int orderItemId,
    required String reason,
    List<XFile> images = const [],
  }) async {
    try{

      final form = await formDataWithImages(
        fields: {
          'reason': reason,
        },
        images: images,
        imageFieldLabel: 'images'
      );

      log('Return Order Item Request ${form.files}');

      final response = await AppHelpers.apiBaseHelper.postAPICall(
        '${ApiRoutes.returnOrderItemApi}$orderItemId/return',
        form
      );
      if(response.statusCode == 200) {
        return response.data;
      }
      return {};
    }catch(e) {
      throw ApiException(e.toString());
    }
  }

  Future<Map<String, dynamic>> cancelReturnRequest({
    required int orderItemId,
  }) async {
    try{
      final response = await AppHelpers.apiBaseHelper.postAPICall(
          '${ApiRoutes.cancelReturnRequestApi}$orderItemId/return-cancel',
          {}
      );

      if(response.statusCode == 200) {
        return response.data;
      }
      return {};
    }catch(e) {
      throw ApiException(e.toString());
    }
  }

  Future<Map<String, dynamic>> cancelOrderItem({
    required int orderItemId,
  }) async {
    try{
      final response = await AppHelpers.apiBaseHelper.postAPICall(
          '${ApiRoutes.cancelOrderItemApi}$orderItemId/cancel',
          {}
      );

      if(response.statusCode == 200) {
        return response.data;
      }
      return {};
    }catch(e) {
      throw ApiException(e.toString());
    }
  }

  Future<Map<String, dynamic>> reOrderRequest({
    required int orderId,
  }) async {
    try{
      final response = await AppHelpers.apiBaseHelper.postAPICall(
          '${ApiRoutes.reOrderApi}$orderId/reorder',
          {}
      );

      if(response.statusCode == 200) {
        return response.data;
      }
      return {};
    }catch(e){
      throw ApiException(e.toString());
    }
  }

  Future<Map<String, dynamic>> fetchPickupOtp(String orderSlug) async {
    try {
      final response = await AppHelpers.apiBaseHelper.getAPICall(
        '${ApiRoutes.orderDetailApi}$orderSlug/pickup-otp',
        {},
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          return data;
        }
      }
      return <String, dynamic>{};
    } catch (e) {
      throw ApiException(e.toString());
    }
  }

  /// GET /api/user/orders/{slug}/delivery-otp (#6): the code the customer
  /// tells the rider at the door. Empty map when there is none (old orders,
  /// self pickup, network trouble); the card then simply stays hidden.
  Future<Map<String, dynamic>> fetchDeliveryOtp(String orderSlug) async {
    try {
      final response = await AppHelpers.apiBaseHelper.getAPICall(
        '${ApiRoutes.orderDetailApi}$orderSlug/delivery-otp',
        {},
      );
      final data = response.data;
      if (response.statusCode == 200 && data is Map<String, dynamic>) {
        final inner = data['data'];
        return inner is Map<String, dynamic> ? inner : <String, dynamic>{};
      }
      return <String, dynamic>{};
    } catch (_) {
      return <String, dynamic>{};
    }
  }
}