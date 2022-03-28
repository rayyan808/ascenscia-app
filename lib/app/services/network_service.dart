import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:elementa/app/app_config.dart';
import 'package:elementa/app/services/elementa_service.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:get/get.dart' hide Response;

class NetworkService extends GetxService {
  SettingsService settingsService = Get.find<SettingsService>();
  ElementaService elementaService = Get.find();
  Dio _dio = Dio(BaseOptions(
    baseUrl: AppConfig.rootUrl,
  ));

  NetworkService() {
    _dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (RequestOptions options, handler) async {
      if (settingsService.currentSettings.accessToken != "empty"){ 
        if(await settingsService.getAPI() == "RSpace"){ 
          options.headers.addAll({'apiKey': settingsService.currentSettings.accessToken}); 
        } else {
          options.headers.addAll({'Authorization': settingsService.currentSettings.accessToken});
        }
      }
      handler.next(options);
    }));
    _dio.interceptors.add(InterceptorsWrapper(onRequest: (RequestOptions options, handler) async {
        elementaService.createEvent("network_request", options.queryParameters);
    }));
  }


  String getRandString(int len) {
    var random = Random.secure();
    var values = List<int>.generate(len, (i) => random.nextInt(255));
    return base64UrlEncode(values);
  }

  Future<Response> post(url, {body, headers, query}) async {
    return await _dio.post(url,
        data: body, queryParameters: query, options: Options(headers: headers));
  }

  Future<Response> put(url, {body, headers, query}) async {
    return await _dio.put(url,
        data: body, queryParameters: query, options: Options(headers: headers));
  }

  Future<Response> get(url, {headers, query}) async {
    try { 
      return await _dio.get(url,
        queryParameters: query, options: Options(headers: headers));
    } on DioError catch (e) {
      // The request was made and the server responded with a status code
      // that falls out of the range of 2xx and is also not 304.
      if (e.response != null) {
        throw Exception("There was an error response from the server ${e.response?.data}");
      } else {
        // Error was caught during SEND/RETRIEVE CYCLE of Setup + Request (Network)
        throw SocketException("Check your internet connection");
    }
  } catch (e) {
    throw Exception("There was a generic networking error $e");
  }
  }

  Future<Response> delete(url, {headers, query}) async {
    return await _dio.delete(url,
        queryParameters: query, options: Options(headers: headers));
  }
}
