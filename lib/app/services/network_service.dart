import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/main.dart';
import 'package:dio/io.dart';
import 'package:http/http.dart' as http;
import 'package:dio/dio.dart';
import 'package:ascenscia/app/app_api_url.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:http_parser/http_parser.dart';
import 'package:ua_client_hints/ua_client_hints.dart';

class NetworkService {
  SettingsService settingsService = getIt<SettingsService>();
  Dio? _dio = Dio(BaseOptions(
      connectTimeout: new Duration(seconds: 60), // 60 seconds
      receiveTimeout: new Duration(seconds: 60) // 60 seconds
      ));
  void resetDIO() {
    _dio?.interceptors.clear();
    _dio?.close();
    _dio = null;
    _dio = new Dio(BaseOptions(
        connectTimeout: new Duration(seconds: 60), // 60 seconds
        receiveTimeout: new Duration(seconds: 60) // 60 seconds
        ));
  }

  void destroy() {
    _dio?.close();
    _dio = null;
  }

  NetworkService() {
    ini();
  }

  void ini() {
    resetDIO();
    _dio!.httpClientAdapter = IOHttpClientAdapter(
        createHttpClient: () {
          HttpClient client = HttpClient();

          client.badCertificateCallback =
              (X509Certificate cert, String host, int port) {
            print('Certificate from $host: ${cert.pem}');
            return true;
          };
          return client;
        },
        //leaf checker
        validateCertificate: (X509Certificate? cert, String host, int port) =>
            true);
    var currentAPI = settingsService.getAPI();
    _dio?.interceptors.add(
        InterceptorsWrapper(onRequest: (RequestOptions options, handler) async {
      options.headers.addAll(await userAgentClientHintsHeader());
      handler.next(options);
    }));
    print(_dio?.interceptors.length.toString());
  }

  String getRandString(int len) {
    var random = Random.secure();
    var values = List<int>.generate(len, (i) => random.nextInt(255));
    return base64UrlEncode(values);
  }

  Future<Response> post(url, {body, headers, query}) async {
    try {
      _dio!.options.headers.addAll({"content-Type": "application/json"});
      return await _dio!.post(url,
          data: body,
          queryParameters: query,
          options: Options(headers: headers));
    } catch (e) {
      if (e is DioException) {
        print(e.response.toString());
        // The request was made and the server responded with a status code
        // that falls out of the range of 2xx and is also not 304.
        throw Exception("${e.message}");
      } else if (e is SocketException) {
        // Error was caught during SEND/RETRIEVE CYCLE of Setup + Request (Network)
        throw SocketException("Check your internet connection");
      } else {
        throw Exception("There was a generic networking error $e");
      }
    }
  }

  Future<Response> postImg(url, {body, headers, query}) async {
    try {
      return await _dio!.post(url,
          data: body,
          queryParameters: query,
          options: Options(headers: headers));
    } catch (e) {
      if (e is DioException) {
        print(e.response.toString());
        // The request was made and the server responded with a status code
        // that falls out of the range of 2xx and is also not 304.
        throw Exception("${e.message}");
      } else if (e is SocketException) {
        // Error was caught during SEND/RETRIEVE CYCLE of Setup + Request (Network)
        throw SocketException("Check your internet connection");
      } else {
        throw Exception("There was a generic networking error $e");
      }
    }
  }

  Future<Response> postMultiPart(url, String img, String caption,
      {body, headers, query}) async {
    _dio!.options.headers.addAll({'Content-Type': 'image/jpeg'});
    var formData = FormData.fromMap({
      //@TODO: We don't need a switcher here, use the interfaces to pass the correct field name
      // RSpace and ElabFTW use different namings for the caption
      settingsService.getAPI() == "RSpace" ? 'caption' : 'comment': caption,
      'file': await MultipartFile.fromFile(img,
          filename: img.split('/').last,
          contentType: new MediaType("image", "jpeg"))
    });
    return await _dio!.post(url,
        data: formData,
        queryParameters: query,
        options: Options(headers: headers));
  }


  Future<Response> postMultiPartClickUp(
      String url, String img, String caption,
      {body, headers, query}) async {
    try {
      _dio!.options.headers.addAll({'Content-Type': 'multipart/form-data'});
      print("📤 Headers: $headers");
      print("📤 URL: $url");
      print("📤 File: $img");

      var formData = FormData.fromMap({
        'attachment': await MultipartFile.fromFile(
          img,
          filename: caption,
          contentType: MediaType("image", "jpeg"),
        ),
      });

      var response = await _dio!.post(url,
          data: formData,
          queryParameters: query,
          options: Options(headers: headers));

      print("📥 Response status: ${response.statusCode}");
      print("📥 Response data: ${response.statusMessage}");

      return response;
    } catch (e, stack) {
      print("❌ postMultiPartClickUp failed: $e");
      print("Stack: $stack");
      rethrow;
    }
  }

  Future<Response> postMultiPartLabGuru(
      url, String img, String caption, String token, String elementUUID,
      {body, headers, query}) async {
    _dio!.options.headers.addAll({'Content-Type': 'multipart/form-data'});
    var formData = FormData.fromMap({
      'token': token,
      'item[attachment]': await MultipartFile.fromFile(img,
          filename: img.split('/').last,
          contentType: new MediaType("image", "jpeg")),
      'item[attach_to_uuid]': elementUUID,
      'item[title]': caption
    });
    return await _dio!.post(url,
        data: formData,
        queryParameters: query,
        options: Options(headers: headers));
  }

  Future<Response> putMultiPartFiles(String url, File file, String token,
      {body, headers, query}) async {
    _dio!.options.headers.addAll({
      'Authorization': token,
      'Content-Type':
          'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
    });

    return await _dio!.put(url,
        data: file.openRead(),
        queryParameters: query,
        options: Options(headers: headers));
  }

  Future<Response> put(url, {body, headers, query}) async {
    return await _dio!.put(url,
        data: body, queryParameters: query, options: Options(headers: headers));
  }

  Future<Response> patch(url, {body, headers, query}) async {
    return await _dio!.patch(url,
        data: body, queryParameters: query, options: Options(headers: headers));
  }

  Future<Response> get(url, {headers, query}) async {
    try {
      print(url);
      print(headers);
      return await _dio!
          .get(url, queryParameters: query, options: Options(headers: headers));
    } catch (e) {
      if (e is DioException) {
        // The request was made and the server responded with a status code
        // that falls out of the range of 2xx and is also not 304.
        throw DioException(
          requestOptions: e.requestOptions,
          response: e.response,
          type: e.type,
          error: e.error,
        );
      } else if (e is SocketException) {
        // Error was caught during SEND/RETRIEVE CYCLE of Setup + Request (Network)
        throw SocketException("Check your internet connection");
      } else {
        throw Exception("There was a generic networking error $e");
      }
    }
  }

  Future<Response> delete(url, {headers, query}) async {
    return await _dio!.delete(url,
        queryParameters: query, options: Options(headers: headers));
  }

  Future<dynamic> postTranslation(url, {body, headers, query}) async {
    try {
      _dio?.options.headers.clear();
      _dio?.options.headers.addAll({"content-Type": "application/json"});
      var headers = {
        "Content-Type": "application/json",
        "Authorization": EnvironmentVariables.deepLToken,
      };
      var response = await http.post(Uri.parse(DeeplTranslateUrl.translateUrl),
          body: json.encode(body), headers: headers);
      return response;
    } catch (e) {
      if (e is DioException) {
        print(e.toString());
        ;
        // The request was made and the server responded with a status code
        // that falls out of the range of 2xx and is also not 304.
        throw Exception("${e.message}");
      } else if (e is SocketException) {
        // Error was caught during SEND/RETRIEVE CYCLE of Setup + Request (Network)
        throw SocketException("Check your internet connection");
      } else {
        throw Exception("There was a generic networking error $e");
      }
    }
  }

  Future<dynamic> postOpenAIRequest(body) async {
    try {
      _dio?.options.headers.clear();
      var headers = {
        "Content-Type": "application/json",
        "Authorization": EnvironmentVariables.openAIToken
      };
      return await http.post(Uri.parse(OpenAIUrl.url),
          headers: headers, body: json.encode(body));
    } catch (e) {
      if (e is DioException) {
        print(e.response.toString());
        // The request was made and the server responded with a status code
        // that falls out of the range of 2xx and is also not 304.
        throw Exception("${e.message}");
      } else if (e is SocketException) {
        // Error was caught during SEND/RETRIEVE CYCLE of Setup + Request (Network)
        throw SocketException("Check your internet connection");
      } else {
        throw Exception("There was a generic networking error $e");
      }
    }
  }
}
