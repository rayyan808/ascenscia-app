import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:dio/dio.dart' as network;
import 'package:ascenscia/app/app_api_url.dart';
import 'package:ascenscia/app/data/models/timeline_event_model.dart';
import 'package:ascenscia/app/prisma/activitySchema.dart';
import 'package:ascenscia/app/prisma/timelineEventSchema.dart';
import 'package:ascenscia/app/prisma/timelineSchema.dart';
import 'package:ascenscia/app/prisma/userSchema.dart';
import 'package:dio/io.dart';
import 'package:get/get.dart';
import 'package:sprintf/sprintf.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

import 'package:flutter/foundation.dart';

import '../app_constants.dart';

class ElementaService extends GetxService {
  SettingsService settingsService = Get.find<SettingsService>();
  FirebaseAnalytics? analytics;
  ActivitySchema? currentActivity;
  String? elementaURL;
  String? elementaToken;
  String? organization;
  UserSchema? user;
  bool retry = false;
  var retryCounter = 0;
  network.Dio retryDio = network.Dio(network.BaseOptions(
      connectTimeout: new Duration(seconds: 60), // 60 seconds
      receiveTimeout: new Duration(seconds: 60) // 60 seconds
      ));
  network.Dio _dio = network.Dio(network.BaseOptions(
      connectTimeout: new Duration(seconds: 60), // 60 seconds
      receiveTimeout: new Duration(seconds: 60) // 60 seconds
      ));
  @override
  void onInit() async {
    super.onInit();
    this
        ._dio
        .interceptors
        .add(network.InterceptorsWrapper(onError: (error, handler) async {
      print(error.requestOptions.path);
      if (retry) {
        handler.resolve(error.response!);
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
            debugPrint(
                "Response from attempt refresh: ${response.statusCode!.toString()}");
            if (response.data['refreshToken'] == null ||
                response.data['accessToken'] == null) {
              throw "Failed to Refresh Token! Handle Fallback logic";
            } else {
              debugPrint("Updating Access and Refresh Tokens...");
              var refreshToken = response.data['refreshToken'];
              settingsService.setElementaRefreshToken(refreshToken!);
              var elementaToken = response.data['accessToken'];
              settingsService.setElementaToken(elementaToken!);
              await settingsService.saveCredentials();
              print("Retrying original query...");
              var newRequestOptions = error.requestOptions;
              newRequestOptions.headers['Authorization'] =
                  'Bearer ' + elementaToken!;
              var retryAttemptResponse = await _retry(newRequestOptions);
              handler.resolve(retryAttemptResponse);
              return;
            }
          }
        } catch (e) {
          debugPrint(e.toString());
          debugPrint("Failed to Refresh Token, calling Handler.resolve");
          if (error.response == null) {
            handler.resolve(
                new network.Response(requestOptions: network.RequestOptions()));
          } else {
            handler.resolve(error.response!);
          }
          return;
        }
      }
      if (error.response == null) {
        handler.resolve(
            new network.Response(requestOptions: network.RequestOptions()));
      } else {
        handler.resolve(error.response!);
      }
    }));
    iniFirebase();
    currentActivity = new ActivitySchema(
        organization: "empty",
        user_id: 'empty',
        timelines: [],
        complete: false,
        started_at: DateTime.now(),
        experiment_views: 0);

    _dio.httpClientAdapter = IOHttpClientAdapter(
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
  }

  Future<network.Response<dynamic>> _retry(
      network.RequestOptions requestOptions) async {
    final options = new network.Options(
      method: requestOptions.method,
      headers: requestOptions.headers,
    );
    return retryDio.request<dynamic>(requestOptions.path,
        data: requestOptions.data,
        queryParameters: requestOptions.queryParameters,
        options: options);
  }

  Future<network.Response<dynamic>> attemptRefreshToken() async {
    final username = settingsService.getElementaUsername();
    final organization = settingsService.getElementaOrganization();
    final refreshToken = settingsService.getElementaRefreshToken();
    _dio.options.headers.addAll({
      "Accept": "application/json",
      "Content-Type": 'application/json',
      "Access-Control-Allow-Origin": '*',
      "Authorization": 'Bearer ' + refreshToken
    });
    Map<String, String> body = {
      "username": username,
      "refreshToken": refreshToken,
      "organization": organization
    };
    debugPrint(
        "sending to ${elementaURL! + ElementaApi.refreshToken} with $refreshToken $username $organization...");
    try {
      return await _dio.post(elementaURL! + ElementaApi.refreshToken,
          data: body, queryParameters: null);
    } catch (e) {
      if (e is network.DioError) {
        // The request was made and the server responded with a status code
        // that falls out of the range of 2xx and is also not 304.
        debugPrint("Caught inside AttemptRefresh catch");
        debugPrint(e.message);
        throw e;
      } else if (e is SocketException) {
        // Error was caught during SEND/RETRIEVE CYCLE of Setup + Request (Network)
        throw SocketException("Check your internet connection");
      } else {
        throw Exception("Error during validate: $e");
      }
    }
  }

  Future<network.Response> elementaLogin(
      String email, String organization, String password, String url) async {
    Map<String, String> body = {
      "username": email,
      "password": password,
      "organization": organization
    };
    try {
      _dio.options.headers.addAll({
        "Accept": "application/json",
        "Content-Type": 'application/json',
        "Access-Control-Allow-Origin": '*'
      });
      return await _dio.post(url + ElementaApi.login,
          data: body, queryParameters: null);
    } catch (e) {
      if (e is network.DioError) {
        // The request was made and the server responded with a status code
        // that falls out of the range of 2xx and is also not 304.
        throw e;
      } else if (e is SocketException) {
        // Error was caught during SEND/RETRIEVE CYCLE of Setup + Request (Network)
        throw SocketException("Check your internet connection");
      } else {
        throw Exception("Error during validate: $e");
      }
    }
  }

  Future<network.Response> verifySession(String username, String organization,
      String accessToken, String url) async {
    try {
      _dio.options.headers.addAll({
        "Accept": "application/json",
        "Content-Type": 'application/json',
        "Access-Control-Allow-Origin": '*',
        "Authorization": 'Bearer ' + settingsService.getElementaToken(),
      });
      return await _dio.get(url + ElementaApi.verifySession);
    } catch (e) {
      if (e is network.DioError) {
        print(e.response);
        // The request was made and the server responded with a status code
        // that falls out of the range of 2xx and is also not 304.
        throw Exception("${e.message}");
      } else if (e is SocketException) {
        // Error was caught during SEND/RETRIEVE CYCLE of Setup + Request (Network)
        throw SocketException("Check your internet connection");
      } else {
        throw Exception("Error during validate: $e");
      }
    }
  }

  void iniFirebase() {
    analytics = FirebaseAnalytics.instance;
  }

  void initializeElementaConfig(String organization, String elementaURL) {
    this.organization = organization;
    this.currentActivity!.organization = organization;
    this.elementaURL = elementaURL;
  }

  void fillUserSchema(String username, String organization) async {
    try {
      _dio.options.headers.addAll({
        "Authorization": 'Bearer ' + settingsService.getElementaToken(),
        "Accept": "application/json",
        "Content-Type": 'application/json',
        "Access-Control-Allow-Origin": '*',
      });
      debugPrint("[Elementa Service-setUser] Getting User Data Model..");
      var queryUrl = sprintf(elementaURL! + ElementaApi.getUserByUsername,
          [organization, username]);
      var res = await _dio.get(queryUrl);
      debugPrint("Parsing Data Model into Schema");
      var user = UserSchema.fromJson(res.data!);
      this.currentActivity!.user_id = user.id;
    } catch (e) {
      print(e);
    }
  }

  void addTimelineToActivity(List<TimelineEventModel> timeline) {
    TimelineSchema timelineSchema =
        new TimelineSchema(events: timeline.map((e) => f(e)).toList());
    currentActivity?.timelines.add(timelineSchema);
  }

  TimelineEventSchema f(TimelineEventModel e) {
    return new TimelineEventSchema(
        event: e.eventString, //@TODO: FIX 1974 TIMESTAMP
        //                         2022-12-12 14:48:07.000
        //  timestamp: DateTime.parse(e.timeStamp),
        type: e.eventType,
        timestamp: e.timeStamp);
  }

  Future<network.Response> uploadActivity() async {
    //@TODO: Check if elementaToken is still valid, if it isn't then send user to elementa login and pass in the activity
    //Reauthorize and then send
    _dio.options.headers.addAll({
      "Authorization": 'Bearer ' + settingsService.getElementaToken(),
      "Accept": "application/json",
      "Content-Type": 'application/json',
      "Access-Control-Allow-Origin": '*',
    });
    currentActivity?.complete = true;
    currentActivity?.ended_at = DateTime.now();
    dynamic json = currentActivity!.spread();
    debugPrint("UPLOADING ACTIVITIY...\n $json");

    var res = await _dio.post(elementaURL! + ElementaApi.uploadActivity,
        data: currentActivity!.spread(), queryParameters: null);

    debugPrint("Elementa API responsed with code: ${res.statusCode}");

    currentActivity = new ActivitySchema(
        organization: currentActivity!.organization,
        user_id: currentActivity!.user_id,
        timelines: [],
        complete: false,
        started_at: DateTime.now(),
        experiment_views: 0);
    return res;
  }

  void createEvent(String eventName, Map<String, dynamic> params) {
    debugPrint(" $eventName  | $params");
    analytics?.logEvent(name: eventName, parameters: params);
  }

  Future<void> uploadNoteAudio(String filePath, String transcript) async {
    throw "unimplemented";
  }

  Future<void> uploadString(String str, String folder) async {
    throw "unimplemented";
  }

  Future<void> uploadRatingFeedback(
      String str, String rating, String folder) async {
    throw "unimplemented";
  }

  String getRandString(int len) {
    var random = Random.secure();
    var values = List<int>.generate(len, (i) => random.nextInt(255));
    return base64UrlEncode(values);
  }

  void incrementExperimentViews() {
    debugPrint(
        "incrementing exp views from ${currentActivity!.experiment_views}");
    currentActivity!.experiment_views++;
  }
}
