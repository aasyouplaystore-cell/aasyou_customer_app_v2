import 'package:flutter/material.dart';
import 'package:aasyou/config/api_base_helper.dart';
import 'package:aasyou/config/api_routes.dart';
import '../../../config/helper.dart';
import '../../../services/location/location_service.dart';
import '../model/get_cart_model.dart';

class CartRepository {

  Future<dynamic> addItemToCart ({
    required int productVariantId, required int storeId, required int quantity
  }) async {
    try{
      final response = await AppHelpers.apiBaseHelper.postAPICall(
          ApiRoutes.addToCartApi,
          {
            'product_variant_id': productVariantId,
            'store_id': storeId,
            'quantity': quantity
          }
      );
      return response.data;
    }catch(e){
      throw ApiException(e.toString());
    }
  }

  Future<Map<String, dynamic>> updateItemQuantity ({
    required int cartItemId, required int quantity}) async {
    try{
      final response = await AppHelpers.apiBaseHelper.postAPICall(
          ApiRoutes.removeItemFromCartApi+cartItemId.toString(),
          {
            'quantity': quantity
          }
      );
      if(response.statusCode == 200) {
        return response.data;
      } else {
        return {};
      }
    }catch(e){
      throw ApiException('Failed to remove item from cart');
    }
  }

  Future<List<CartModel>> getCartItems({
    required int? addressId,
    String? promoCode,
    bool? rushDelivery,
    bool? useWallet,
    String deliveryMode = 'delivery',
}) async {
    try{
      final location = LocationService.getStoredLocation();
      final queryParams = <String, String>{};
      if (addressId != null) queryParams['address_id'] = addressId.toString();
      if (promoCode != null && promoCode.isNotEmpty) queryParams['promo_code'] = promoCode;
      if (rushDelivery != null) queryParams['rush_delivery'] = rushDelivery.toString();
      if (useWallet != null) queryParams['use_wallet'] = useWallet.toString();
      // Self pickup: the server drops the delivery charge from the summary.
      if (deliveryMode == 'self_pickup') queryParams['delivery_mode'] = 'self_pickup';
      queryParams['latitude'] = location!.latitude.toString();
      queryParams['longitude'] = location.longitude.toString();

      // Construct the URL with query parameters
      final uri = Uri.parse(ApiRoutes.getCartApi).replace(queryParameters: queryParams);

      final response = await AppHelpers.apiBaseHelper.getAPICall(
          uri.toString(),
          {},
      );
      if(response.statusCode == 200) {
        final List<CartModel> getCart = [];
        getCart.add(CartModel.fromJson(response.data));
        return getCart;
      } else {
        return [];
      }
    }catch(e){
      throw ApiException('Failed to get cart items');
    }
  }

  Future<Map<String, dynamic>> removeItemFromCart ({required int cartItemId}) async {
    try{
      final response = await AppHelpers.apiBaseHelper.deleteAPICall(
          ApiRoutes.removeItemFromCartApi+cartItemId.toString(),
          {}
      );
      if(response.statusCode == 200) {
        return response.data;
      } else {
        return {};
      }
    }catch(e){
      throw ApiException('Failed to remove item from cart');
    }
  }

  Future<Map<String, dynamic>> clearCart () async {
    try{
      final response = await AppHelpers.apiBaseHelper.getAPICall(
          ApiRoutes.clearCartApi,
          {}
      );
      if(response.statusCode == 200) {
        return response.data;
      } else {
        return {};
      }
    }catch(e){
      throw ApiException('Failed to remove item from cart');
    }
  }

  Future<Map<String, dynamic>> syncCart({
    required List<Map<String, dynamic>> items,
  }) async {
    try {
      final payload = {
        'items': items,
      };


      final response = await AppHelpers.apiBaseHelper.postAPICall(
        ApiRoutes.cartSyncApi,
        payload,
      );


      if (response.statusCode == 200 || response.statusCode == 201) {
        return response.data;
      } else {
        throw ApiException('Failed to sync cart: ${response.data.toString()}');
      }
    } catch (e) {
      debugPrint('[SYNC] Error: $e');
      throw ApiException('Failed to sync cart: $e');
    }
  }
}