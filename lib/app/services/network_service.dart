import 'package:dio/dio.dart';
import 'package:elementa/app/app_config.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:get/get.dart' hide Response;

class NetworkService extends GetxService {
  var settingsService = Get.put(SettingsService());
  Dio _dio = Dio(BaseOptions(
    baseUrl: AppConfig.rootUrl,
  ));

  NetworkService() {
    _dio.interceptors.add(
        InterceptorsWrapper(onRequest: (RequestOptions options, handler) async {
      if (settingsService.currentSettings.accessToken != "empty")
        options.headers.addAll(
            {'Authorization': settingsService.currentSettings.accessToken});
      handler.next(options);
    }));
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
    return await _dio.get(url,
        queryParameters: query, options: Options(headers: headers));
  }

  Future<Response> delete(url, {headers, query}) async {
    return await _dio.delete(url,
        queryParameters: query, options: Options(headers: headers));
  }
}
