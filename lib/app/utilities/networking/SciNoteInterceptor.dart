import 'dart:io';

import 'package:ascenscia/app/app_api_url.dart';
import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/app_errors.dart';
import 'package:ascenscia/app/data/api/notebook_api.dart';
import 'package:ascenscia/app/data/api/notebooks/scinote/constants.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/main.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class SciNoteInterceptor extends InterceptorsWrapper {
  NotebookAPI notebookAPI = getIt<NotebookAPI>();
  Dio retryDio = Dio(BaseOptions(
      connectTimeout: new Duration(seconds: 20),
      receiveTimeout: new Duration(seconds: 20)));
  Dio _dio = Dio(BaseOptions(
      connectTimeout: new Duration(seconds: 20),
      receiveTimeout: new Duration(seconds: 20)));
  bool retry = false;
  SettingsService settingsService = getIt<SettingsService>();

  @override
  void onError(DioException error, ErrorInterceptorHandler handler) async {}
  late String rootURL;
  SciNoteInterceptor(String rootURL) {
    this.rootURL = rootURL;
    _dio.interceptors.add(InterceptorsWrapper(onError: (error, handler) async {
      if (retry) {
        handler.resolve(
            error.response ?? _createEmptyResponse(error.requestOptions));
        retry = false;
        return;
      }
      if (error.response?.statusCode == 403 ||
          error.response?.statusCode == 401) {
        debugPrint("Access Token no longer valid! Let's get a new one..");
        try {
          if (!retry) {
            retry = true;
            var response = await attemptRefreshToken();
            retry = false;
            if (response.data['access_token'] == null ||
                response.data['refresh_token'] == null) {
              throw "Failed to Refresh Token! Handle Fallback logic";
            } else {
              debugPrint("Updating Access and Refresh Tokens...");
              print(response.data);
              var refreshToken = response.data['refresh_token'];
              settingsService.setRefreshToken(refreshToken!);
              var accessToken = response.data['access_token'];
              settingsService.setAccessToken(accessToken!);
              notebookAPI.updateAccessToken();
              settingsService.saveCredentials();
              debugPrint("Retrying original query...");
              var newRequestOptions = error.requestOptions;
              debugPrint("THIS WAS CALLED");
              newRequestOptions.headers['Authorization'] =
                  'Bearer ' + accessToken!;
              var retryAttemptResponse = await _retry(newRequestOptions);
              handler.resolve(retryAttemptResponse);
              return;
            }
          }
        } catch (e) {
          print(e.toString());
          debugPrint("Failed to Refresh Token, calling Handler.resolve");
          if (error.response == null) {
            handler.resolve(new Response(requestOptions: RequestOptions()));
          } else {
            handler.resolve(
                error.response ?? _createEmptyResponse(error.requestOptions));
          }
          return;
        }
      }
      if (error.response == null) {
        handler.resolve(new Response(requestOptions: RequestOptions()));
      } else {
        handler.resolve(
            error.response ?? _createEmptyResponse(error.requestOptions));
      }
    }));
  }

  Future<Response<dynamic>> attemptRefreshToken() async {
    final refreshToken = settingsService.getRefreshToken();
    _dio.options.headers.addAll({
      "Content-Type": 'application/x-www-form-urlencoded',
    });
    var data = {
      'client_secret': '${SciNoteApi.clientSecret}',
      'client_id': '${SciNoteApi.clientID}',
      'refresh_token': '$refreshToken',
      'redirect_uri': '${SciNoteApi.redirectUri}',
      'grant_type': 'refresh_token'
    };
    print(
        "sending to $rootURL${SciNoteApi.oAuthExchange} with $refreshToken ...");
    print("$data");

    // Make new retry url without "/api/"
    var retryURL = rootURL.substring(0, rootURL.length - 5) + "/";
    try {
      return await _dio.post("$retryURL${SciNoteApi.oAuthExchange}",
          data: data, queryParameters: null);
    } catch (e) {
      if (e is DioError) {
        // The request was made and the server responded with a status code
        // that falls out of the range of 2xx and is also not 304.
        debugPrint("Caught inside AttemptRefresh catch");
        print(e.message);
        throw e;
      } else if (e is SocketException) {
        // Error was caught during SEND/RETRIEVE CYCLE of Setup + Request (Network)
        throw SocketException("Check your internet connection");
      } else {
        throw Exception("Error during validate: $e");
      }
    }
  }

  Future<Response<dynamic>> _retry(RequestOptions requestOptions) async {
    final options = new Options(
      method: requestOptions.method,
      headers: requestOptions.headers,
    );
    return retryDio.request<dynamic>(requestOptions.path,
        data: requestOptions.data,
        queryParameters: requestOptions.queryParameters,
        options: options);
  }

  Future<Response> get(url, {headers, query}) async {
    try {
      return await _dio!
          .get(url, queryParameters: query, options: Options(headers: headers));
    } catch (e) {
      if (e is DioError) {
        switch (e.response?.statusCode) {
          case 400:
            print(e.message);
            throw ELNRequestSyntax(e.requestOptions.path);
          default:
            throw e;
        }
      } else if (e is SocketException) {
        // Error was caught during SEND/RETRIEVE CYCLE of Setup + Request (Network)
        throw SocketException("Check your internet connection");
      } else {
        throw Exception("There was a generic networking error $e");
      }
    }
  }

  Future<Response> post(url, {body, headers, query}) async {
    try {
      return await _dio!.post(url,
          data: body,
          queryParameters: query,
          options: Options(headers: headers));
    } catch (e) {
      if (e is DioError) {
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

  Future<Response> patch(url, {body, headers, query}) async {
    try {
      return await _dio.patch(url,
          data: body,
          queryParameters: query,
          options: Options(headers: headers));
    } catch (e) {
      if (e is DioError) {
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

  Response _createEmptyResponse(RequestOptions requestOptions) {
    return Response(
      requestOptions: requestOptions,
      statusCode:
          500, // Indicate server error or define a status code as needed
      data: {"message": "Unknown error occurred, no response available."},
    );
  }
}
