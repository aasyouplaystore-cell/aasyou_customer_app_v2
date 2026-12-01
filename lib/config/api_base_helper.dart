import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart' as dio_;
import 'package:flutter/material.dart';
import 'package:aasyou/config/security.dart';

import '../services/recent_product/recent_product_service.dart';
import '../services/shopping_list_hive.dart';
import 'global.dart';
import 'package:aasyou/config/app_locales.dart';

class ApiException implements Exception {
  ApiException(this.errorMessage);

  final String errorMessage;

  @override
  String toString() {
    return errorMessage;
  }
}

class ApiBaseHelper {
  // PERF Phase 1: ONE shared Dio for every call in this helper. A fresh
  // Dio() per request created a new HttpClient each time — zero connection
  // reuse, so every API call paid the TCP+TLS handshake again — and had NO
  // timeouts, so a dead network hung the UI indefinitely. receiveTimeout is
  // per-chunk (not total), so large downloads/uploads through this client
  // stay safe. Deliberately no retry/interceptors in Phase 1.
  static final dio_.Dio _dio = dio_.Dio(
    dio_.BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
    ),
  );

  Future<void> downloadFile(
      {required String url,
        required dio_.CancelToken cancelToken,
        required String savePath,
        required Function(int, int) updateDownloadedPercentage,
      }) async {
    try {
      final dio_.Dio dio = _dio;
      await dio.download(
        url,
        savePath,
        cancelToken: cancelToken,
        onReceiveProgress: updateDownloadedPercentage,
        options: dio_.Options(
          headers: headers,
          responseType: ResponseType.bytes,
          followRedirects: true,
        ),
      );

      final file = File(savePath);
      if (!await file.exists() || await file.length() == 0) {
        throw ApiException(AppLocales.current.cmnDownloadedFileEmpty);
      }

      // Check if it's actually a PDF
      final firstBytes = await file.openRead(0, 10).first;
      final headerString = String.fromCharCodes(firstBytes.take(4));

      if (!headerString.startsWith('%PDF')) {
        // If it's HTML, read the content to see what error we got
        await file.readAsString();
        throw ApiException(AppLocales.current.cmnServerReturnedHtml);
      }

    } on dio_.DioException catch (e) {
      if (e.type == dio_.DioExceptionType.connectionError) {
        throw ApiException(AppLocales.current.noInternetConnection);
      }
      throw ApiException(e.toString());
    } catch (e) {
      throw Exception(e.toString());
    }
  }


  // POST METHOD
  Future<dynamic> postAPICall(String url, dynamic params) async {
    dio_.Response responseJson;
    final dio_.Dio dio = _dio;
    try {
      final response =
      await dio.post(
        url,
        data: params is dio_.FormData ? params : (params.isNotEmpty ? params : {}),
        options: dio_.Options(
          headers: headers,
        ),
      );
      // customer-app-11: never log response bodies (login/OTP responses carry
      // the API token and customer PII). Status + URL only.
      log('response api****$url***************${response.statusCode}');

      responseJson = response;
    } on dio_.DioException catch (e) {
      // DioError handling.
      if (e.response != null) {
        // The server responded but with an error status.
        if(e.response?.statusCode == 401 ){
          throw ApiException(
              '${e.response?.data['message']}');
        } else if(e.response?.statusCode == 422){
          throw ApiException(
              '${e.response?.data['message']}');
        } else if(e.response?.statusCode == 500 || e.response?.statusCode == 503){
          throw ApiException(AppLocales.current.cmnServerErrorWithMessage(
              '${e.response?.data['message'] ?? AppLocales.current.cmnUnknown}'));   // Surface backend message instead of generic
        }
        throw ApiException(
            '${e.response?.data['message']}');
      } else {
        throw ApiException(
            '${AppLocales.current.somethingWentWrong}: ${e.message}');
      }
    } on SocketException {
      throw ApiException(AppLocales.current.noInternetConnection);
    } on TimeoutException {
      throw ApiException(AppLocales.current.cmnServerNotResponding);
    } on Exception catch (e) {
      throw ApiException(
          '${AppLocales.current.somethingWentWrong}: ${e.toString()}');
    }
    return responseJson;
  }

  // PUT METHOD
  Future<dynamic> putAPICall(String url, dynamic params) async {
    dio_.Response responseJson;
    final dio_.Dio dio = _dio;
    try {
      final response = await dio.put(
        url,
        data: params.isNotEmpty ? params : [],
        options: dio_.Options(
          headers: headers,
        ),
      );
      // customer-app-11: status + URL only, no response body.
      log('response api****$url***************${response.statusCode}');

      responseJson = response;
    } on dio_.DioException catch (e) {
      // DioError handling.
      if (e.response != null) {
        // The server responded but with an error status.
        if(e.response?.statusCode == 401){
          throw ApiException(
              '${e.response?.data['message']}');
        } else if(e.response?.statusCode == 422){
          throw ApiException(
              '${e.response?.data['errors']['email']}');
        } else if(e.response?.statusCode == 500 || e.response?.statusCode == 503){
          throw ApiException(
              AppLocales.current.cmnServerError);
        }
        throw ApiException(
            '${e.response?.data['message']}');
      } else {
        throw ApiException(
            '${AppLocales.current.somethingWentWrong}: ${e.message}');
      }
    } on SocketException {
      throw ApiException(AppLocales.current.noInternetConnection);
    } on TimeoutException {
      throw ApiException(AppLocales.current.cmnServerNotResponding);
    } on Exception catch (e) {
      throw ApiException(
          '${AppLocales.current.somethingWentWrong}: ${e.toString()}');
    }
    return responseJson;
  }

  Future<dynamic> getAPICall(String url, dynamic params, {bool? isUserApi, BuildContext? context}) async {
    late dio_.Response responseJson;
    final dio_.Dio dio = _dio;
    try {
      final response =
      await dio.get(
          url,
          queryParameters: (params is Map<String, dynamic> && params.isNotEmpty) ? params : {},
          options: dio_.Options(headers: headers)
      );


      responseJson = response;
    } on dio_.DioException catch (e) {
      // DioError handling.
      if(e.response?.statusCode == 401 && isUserApi == true){
        log('Clear User Data  ${e.response?.statusMessage}');
        Global.clearUserData();
        ShoppingListHiveHelper.clearLastList();
        RecentlyViewedService.clear();
      }
      if (e.response != null) {
        // The server responded but with an error status.
        if(e.response?.statusCode == 401){
          throw ApiException(
              '${e.response?.data['message']}');
        } else if(e.response?.statusCode == 422){
          throw ApiException(
              '${e.response?.data['success']['email']}');
        } else if(e.response?.statusCode == 500){
          throw ApiException(
              AppLocales.current.cmnServerError);
        } else if(e.response?.statusCode == 403){
          throw ApiException(
              '${e.response?.data['message']}');
        } else if(e.response?.statusCode == 503) {
          return e.response;
        } else if(e.response?.statusCode == 404) {
          throw ApiException(
              '${e.response?.data ['message']}');
        }
        throw ApiException(
            '${e.response?.data ['message']}');
      } else {
        throw ApiException(
            '${AppLocales.current.somethingWentWrong}: ${e.message}');
      }
    } on SocketException {
      throw ApiException(AppLocales.current.noInternetConnection);
    } on TimeoutException {
      throw ApiException(AppLocales.current.cmnServerNotResponding);
    } on Exception catch (e) {
      log('///////$e///////');
    }
    return responseJson;
  }

  Future<dynamic> deleteAPICall(String url, dynamic params) async {
    dio_.Response responseJson;
    final dio_.Dio dio = _dio;
    try {
      final response =
      await dio.delete(
        url,
        data: params.isNotEmpty ? params : [],
        options: dio_.Options(
          headers: headers,
        ),
      );
      if (kDebugMode) {
      }

      responseJson = response;
    } on dio_.DioException catch (e) {
      // DioError handling.
      if (e.response != null) {
        // The server responded but with an error status.
        if(e.response?.statusCode == 401){
          throw ApiException(
              '${e.response?.data['message']}');
        } else if(e.response?.statusCode == 422){
          throw ApiException(
              '${e.response?.data['errors']['email']}');
        } else if(e.response?.statusCode == 500 || e.response?.statusCode == 503){
          throw ApiException(
              AppLocales.current.cmnServerError);
        }
        throw ApiException(
            '${e.response?.data['message']}');
      } else {
        throw ApiException(
            '${AppLocales.current.somethingWentWrong}: ${e.message}');
      }
    } on SocketException {
      throw ApiException(AppLocales.current.noInternetConnection);
    } on TimeoutException {
      throw ApiException(AppLocales.current.cmnServerNotResponding);
    } on Exception catch (e) {
      throw ApiException(
          '${AppLocales.current.somethingWentWrong}: ${e.toString()}');
    }
    return responseJson;
  }

}

class CustomException implements Exception {
  final dynamic message;
  final dynamic prefix;

  CustomException([this.message, this.prefix]);

  @override
  String toString() {
    return '$prefix$message';
  }
}

class FetchDataException extends CustomException {
  FetchDataException([message])
      : super(message, 'Error During Communication: ');
}

class BadRequestException extends CustomException {
  BadRequestException([message]) : super(message, 'Invalid Request: ');
}

class UnauthorisedException extends CustomException {
  UnauthorisedException([message]) : super(message, 'Unauthorised: ');
}

class InvalidInputException extends CustomException {
  InvalidInputException([message]) : super(message, 'Invalid Input: ');
}
