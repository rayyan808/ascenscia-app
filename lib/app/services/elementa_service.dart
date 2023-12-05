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
  String? refreshToken;
  String? organization;
  UserSchema? user;
  var retryCounter = 0;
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
      if (retryCounter < AppConstants.RETRY_LIMIT) {
        if (error.response?.statusCode == 403 ||
            error.response?.statusCode == 401) {
          debugPrint("INTERCEPTOR WILL TRY TO USE REFRESH TOKEN..");
          try {
            retryCounter++;
            var success = await attemptRefreshToken();
            debugPrint("Result from attempt: $success");
            if (success) {
              //New Refresh Token, retry original query
              var retryAttemptResponse = await _retry(error.requestOptions);
              handler.resolve(retryAttemptResponse);
            } else {
              //Failed to Refresh Token, let's try again till we reach RETRY_LIMIT
              handler.next(error);
            }
            return;
          } catch (e) {
            handler.next(error);
          }
        }
      } else {
        //Pass back the original failure response
        debugPrint("Failed to Refresh Token!");
        retryCounter = 0;
        handler.next(error);
      }
    }));
    iniFirebase();
    currentActivity = new ActivitySchema(
        organization: "empty",
        user_id: 'empty',
        timelines: [],
        complete: false,
        started_at: DateTime.now(),
        access_token: "",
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
    return _dio.request<dynamic>(requestOptions.path,
        data: requestOptions.data,
        queryParameters: requestOptions.queryParameters,
        options: options);
  }

  Future<bool> attemptRefreshToken() async {
    final username = settingsService.getElementaUsername();
    final organization = settingsService.getOrganization();
    _dio.options.headers.addAll({
      "Accept": "application/json",
      "Content-Type": 'application/json',
      "Access-Control-Allow-Origin": '*'
    });
    debugPrint(
        "sending to $elementaURL with $refreshToken $username $organization...");
    final response =
        await _dio.post(elementaURL! + ElementaApi.refreshToken, data: {
      'refreshToken': refreshToken,
      'username': username,
      'organization': organization,
    });
    debugPrint(response.data);
    debugPrint(response.statusCode!.toString());
    if (response.statusCode == 200) {
      refreshToken = response.data['refreshToken'];
      settingsService.setElementaRefreshToken(refreshToken!);
      elementaToken = response.data['accessToken'];
      settingsService.setElementaToken(elementaToken!);
      return true;
    } else {
      return false;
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
        "Authorization": 'Bearer ' + elementaToken!,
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

  void initializeElementaConfig(String token, String refreshToken,
      String organization, String elementaURL) {
    this.elementaToken = token;
    this.refreshToken = refreshToken;
    this.organization = organization;
    this.currentActivity!.access_token = token;
    this.currentActivity!.organization = organization;
    this.elementaURL = elementaURL;
  }

  void fillUserSchema(String username, String organization) async {
    try {
      _dio.options.headers.addAll({
        "Authorization": 'Bearer ' + elementaToken!,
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

  void uploadActivity() async {
    //@TODO: Check if elementaToken is still valid, if it isn't then send user to elementa login and pass in the activity
    //Reauthorize and then send
    _dio.options.headers.addAll({
      "Authorization": 'Bearer ' + elementaToken!,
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
        access_token: currentActivity!.access_token,
        experiment_views: 0);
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
