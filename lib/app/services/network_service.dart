import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:dio/io.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:dio/dio.dart';
import 'package:ascenscia/app/app_api_url.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:get/get.dart' hide Response, MultipartFile, FormData;
import 'package:http_parser/http_parser.dart';
import 'package:ua_client_hints/ua_client_hints.dart';
import '../app_config.dart';
import 'package:flutter/foundation.dart';

class NetworkService extends GetxService {
  SettingsService settingsService = Get.find<SettingsService>();
  Dio? _dio = Dio(BaseOptions(
      baseUrl: AppConfig.rootUrl,
      connectTimeout: new Duration(seconds: 60), // 60 seconds
      receiveTimeout: new Duration(seconds: 60) // 60 seconds
      ));
  void resetDIO() {
    _dio?.interceptors.clear();
    _dio?.close();
    _dio = null;
    _dio = new Dio(BaseOptions(
        baseUrl: AppConfig.rootUrl,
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
  @override
  void onClose() {
    debugPrint("Network Service closed.");
    _dio?.close(force: true);
    _dio = null;
    super.onClose();
  }

  void ini() {
    resetDIO();
    _dio!.httpClientAdapter = IOHttpClientAdapter(
        createHttpClient: () {
          HttpClient client = HttpClient();
          //root checker (HORRIBLY INSECURE WORKAROUND)
          client.badCertificateCallback =
              (X509Certificate? cert, String host, int port) => true;
          return client;
        },
        //leaf checker
        validateCertificate: (X509Certificate? cert, String host, int port) =>
            true);
    _dio?.interceptors.add(
        InterceptorsWrapper(onRequest: (RequestOptions options, handler) async {
      //options.path = AppConfig.rootUrl;

      // if (settingsService.currentSettings.accessToken != "empty") {
      var tok = settingsService.getAPI();
      options.headers.addAll(await userAgentClientHintsHeader());
      switch (tok) {
        case "RSpace":
          options.headers
              .addAll({'apiKey': settingsService.currentSettings.accessToken});
          break;
        case "ElabFTW":
          options.headers.addAll(
              {'Authorization': settingsService.currentSettings.accessToken});
          break;
        case "ElabJournal":
          options.headers.addAll(
              {'Authorization': settingsService.currentSettings.accessToken});
          break;
        case "LabFolder":
          // ONLY ADD AUTHORIZATION HEADER WHEN LOGGED IN
          if (settingsService.currentSettings.accessToken != 'empty') {
            options.headers.addAll({
              'Authorization':
                  'Token ' + settingsService.currentSettings.accessToken
            });
          }

          break;
        case "LabOperator":
          options.headers.addAll({
            'Authorization':
                'Bearer ' + settingsService.currentSettings.accessToken
          });
          break;

        case "Biovia":
          options.headers.addAll({
            'Cookie': 'AuthorizationEln = ' +
                settingsService.currentSettings.accessToken
          });
          break;
      }

      // } else {
      //   debugPrint("USER TRIED LOGGING IN WITH NO ACCESS TOKEN SET");
      //  }
      Map<String, dynamic> requestInfo = options.headers;
      /*options.headers.entries.forEach((element) {
        print(element);
      });
      options.queryParameters.forEach((key, value) {
        debugPrint("$key: $value");
      });
      options.headers.forEach((key, value) {
        print(value);
      });
      debugPrint("Requesting ${options.path.toString()}");
      debugPrint("Base url: ${options.baseUrl}");
      print(options.method);*/
      //  requestInfo.addAll({'url': options.path.toString()});
      handler.next(options);
    }));
    print(_dio?.interceptors.length);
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
      if (e is DioError) {
        print(e.response);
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

  Future<Response> postBiovia(url, {body, headers, query}) async {
    try {
      _dio!.options.headers.addAll({"content-Type": "application/json"});
      _dio!.options.headers
          .addAll({"referer": "https://sandbox.sciencecloud.com/"});
      return await _dio!.post(url,
          data: body,
          queryParameters: query,
          options: Options(headers: headers));
    } catch (e) {
      if (e is DioError) {
        print(e.response);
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

  Future<Response> postBioviaImg(url, {body, headers, query}) async {
    try {
      _dio!.options.headers.addAll({"content-Type": "application/xml"});
      _dio!.options.headers
          .addAll({"referer": "https://sandbox.sciencecloud.com/"});
      return await _dio!.post(url,
          data: body,
          queryParameters: query,
          options: Options(headers: headers));
    } catch (e) {
      if (e is DioError) {
        print(e.response);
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
      _dio?.options.headers.addAll({"content-Type": "image/jpeg"});

      return await _dio!.post(url,
          data: body,
          queryParameters: query,
          options: Options(headers: {'Content-Type': 'image/jpeg'}));
    } catch (e) {
      if (e is DioError) {
        print(e.response);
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
    var formData = FormData.fromMap({
      // RSpace and ElabFTW use different namings for the caption
      settingsService.getAPI() == "RSpace" ? 'caption' : 'comment': caption,
      'file': await MultipartFile.fromFile(img,
          filename: img.split('/').last,
          contentType: new MediaType("image", "jpeg"))
    });
    return await _dio!.post(url,
        data: formData,
        queryParameters: query,
        options: Options(headers: {'Content-Type': 'image/jpeg'}));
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
      return await _dio!
          .get(url, queryParameters: query, options: Options(headers: headers));
    } catch (e) {
      if (e is DioException) {
        // The request was made and the server responded with a status code
        // that falls out of the range of 2xx and is also not 304.
        print("${e.response!.data['httpCode']} error : ${e.response!.data['message']}");
        throw DioException( requestOptions: e.requestOptions,
        response: e.response,
        type: e.type,
        error: e.error,);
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
        "Authorization": dotenv.env['DEEPL_TOKEN'].toString(),
      };
      var response = await http.post(Uri.parse(DeeplTranslateUrl.translateUrl),
          body: json.encode(body), headers: headers);
      return response;
    } catch (e) {
      if (e is DioError) {
        print(e);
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
        "Authorization": dotenv.env['OPEN_AI_TOKEN'].toString(),
      };
      return await http.post(Uri.parse(OpenAIUrl.openAIUrl),
          headers: headers, body: json.encode(body));
    } catch (e) {
      if (e is DioError) {
        print(e.response);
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
