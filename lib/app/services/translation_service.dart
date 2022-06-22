import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:dio/dio.dart';
import 'package:elementa/app/app_api_url.dart';
import 'package:elementa/app/services/elementa_service.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:get/get.dart' hide Response, MultipartFile, FormData;


class TranslationService extends GetxService {
  SettingsService settingsService = Get.find<SettingsService>(); // USE LATER

  Dio _dio = Dio(BaseOptions(
      baseUrl: AzureTranslateUrl.translateUrl,
      connectTimeout: 60*1000, // 60 seconds
      receiveTimeout: 60*1000 // 60 seconds
  ));

  TranslationService() {
    _dio.interceptors.add(
        InterceptorsWrapper(
            onRequest: (RequestOptions options, handler) async {
              options.queryParameters.addAll({'from' : settingsService.getLanguage()});
              options.queryParameters.addAll({'to' : settingsService.getTranslationLanguage()});
              options.queryParameters.addAll({'api-version' : '3.0'});
              Map<String, dynamic> requestInfo = options.headers;
              options.headers.entries.forEach((element) { print(element); });
              options.queryParameters.forEach((key, value) { print("$key: $value"); });
              options.headers.forEach((key, value) {print(value);});
              handler.next(options);
            }));
  }



  Future<Response> post(url, {body, headers, query}) async {
    try {
      _dio.options.headers.addAll({"content-Type": "application/json"});
      _dio.options.headers.addAll({"Ocp-Apim-Subscription-Key": "760f128f50534f95b28a624a78a6ed98"});
      _dio.options.headers.addAll({"Ocp-Apim-Subscription-Region": "westeurope"});
      return await _dio.post(url,
          data: body, queryParameters: query, options: Options(headers: headers));
    } catch(e){
      if(e is DioError){
        print(e.response);
        // The request was made and the server responded with a status code
        // that falls out of the range of 2xx and is also not 304.
        throw Exception("${e.message}");
      } else if(e is SocketException) {
        // Error was caught during SEND/RETRIEVE CYCLE of Setup + Request (Network)
        throw SocketException("Check your internet connection");
      } else {
        throw Exception("There was a generic networking error $e");
      }
    }
  }
}
