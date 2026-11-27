import 'package:aasyou/config/api_base_helper.dart';
import 'package:aasyou/config/api_routes.dart';
import '../../../config/helper.dart';
import 'package:aasyou/config/app_locales.dart';

class DeliveryBoyFeedbackRepo {

  Future<Map<String, dynamic>> addDeliveryFeedback({
    required int deliveryBoyId,
    required int orderId,
    required String title,
    required String description,
    required int rating,
  }) async {
    try{
      final response = await AppHelpers.apiBaseHelper.postAPICall(
        ApiRoutes.addDeliveryBoyFeedbackApi,
          {
            'delivery_boy_id': deliveryBoyId,
            'order_id': orderId,
            'title': title,
            'description': description,
            'rating': rating
          }
      );

      if(response.statusCode == 200 || response.statusCode == 201) {
        return response.data;
      } else {
        return {};
      }
    }catch(e) {
      throw ApiException(AppLocales.current.ordFailedToAddFeedback);
    }
  }

  Future<Map<String, dynamic>> updateDeliveryFeedback({
    required int feedbackId,
    required String title,
    required String description,
    required int rating,
  }) async {
    try{
      final response = await AppHelpers.apiBaseHelper.postAPICall(
        ApiRoutes.updateDeliveryBoyFeedbackApi + feedbackId.toString(),
          {
            'title': title,
            'description': description,
            'rating': rating
          }
      );

      if(response.statusCode == 200 || response.statusCode == 201) {
        return response.data;
      } else {
        return {};
      }
    }catch(e) {
      throw ApiException(AppLocales.current.ordFailedToUpdateFeedback);
    }
  }

  Future<Map<String, dynamic>> deleteDeliveryFeedback({
    required int feedbackId,
  }) async {
    try{
      final response = await AppHelpers.apiBaseHelper.deleteAPICall(
        ApiRoutes.deleteDeliveryBoyFeedbackApi + feedbackId.toString(),
        {},
      );

      if(response.statusCode == 200 || response.statusCode == 201) {
        return response.data;
      } else {
        return {};
      }
    }catch(e) {
      throw ApiException(AppLocales.current.ordFailedToDeleteFeedback);
    }
  }

}