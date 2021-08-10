import 'package:dio/dio.dart';
import "package:dio/src/response.dart" as response;
import 'package:elementa/app/app_config.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:get/get.dart';

class NetworkService extends GetxService {
  var settingsService = Get.put(SettingsService());
  Dio _dio = Dio(BaseOptions(
    baseUrl: AppConfig.rootUrl,
  ));

  NetworkService() {
    _dio.interceptors.add(
        InterceptorsWrapper(onRequest: (RequestOptions options, handler) async {
      if (settingsService.currentUser.token != "initial")
        options.headers
            .addAll({'Authorization': settingsService.currentUser.token});
      handler.next(options);
    }));
  }

  Future<response.Response> post(url, {body, headers, query}) async {
    return await _dio.post(url,
        data: body, queryParameters: query, options: Options(headers: headers));
  }

  Future<response.Response> put(url, {body, headers, query}) async {
    return await _dio.put(url,
        data: body, queryParameters: query, options: Options(headers: headers));
  }

  Future<response.Response> get(url, {headers, query}) async {
    return await _dio.get(url,
        queryParameters: query, options: Options(headers: headers));
  }

  Future<response.Response> delete(url, {headers, query}) async {
    return await _dio.delete(url,
        queryParameters: query, options: Options(headers: headers));
  }
}
