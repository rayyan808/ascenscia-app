import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:dio/adapter.dart';
import 'package:dio/dio.dart' as network;
import 'package:ascenscia/app/app_api_url.dart';
import 'package:ascenscia/app/app_config.dart';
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

class ElementaService extends GetxService {
  SettingsService settingsService = Get.find<SettingsService>();
  FirebaseAnalytics? analytics;
  ActivitySchema? currentActivity;
  String? elementaToken;
  String? organization;
  UserSchema? user;
  network.Dio? _dio = network.Dio(network.BaseOptions(
      baseUrl: AppConfig.ascensciaRootUrl,
      connectTimeout: new Duration(seconds: 60), // 60 seconds
      receiveTimeout: new Duration(seconds: 60) // 60 seconds
      ));
  @override
  void onInit() {
    super.onInit();
    this
        ._dio!
        .interceptors
        .add(network.InterceptorsWrapper(onError: (error, handler) async {
      if (error.response?.statusCode == 403 ||
          error.response?.statusCode == 401) {
        await refreshToken();
        var retryAttemptResponse = await _retry(error.requestOptions);
        handler.resolve(retryAttemptResponse);
      }
      handler.resolve(error.response!);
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
    _dio!.httpClientAdapter = IOHttpClientAdapter(
        validateCertificate: (X509Certificate? cert, String host, int port) =>
            true);
  }

  Future<network.Response<dynamic>> _retry(
      network.RequestOptions requestOptions) async {
    final options = new network.Options(
      method: requestOptions.method,
      headers: requestOptions.headers,
    );
    return _dio!.request<dynamic>(requestOptions.path,
        data: requestOptions.data,
        queryParameters: requestOptions.queryParameters,
        options: options);
  }

  Future<void> refreshToken() async {
    final refreshToken = settingsService.getElementaRefreshToken();
    final username = settingsService.getElementaUsername();
    final organization = settingsService.getOrganization();

    final response = await _dio!
        .post(AppConfig.ascensciaRootUrl + ElementaApi.refreshToken, data: {
      'refreshToken': refreshToken,
      'username': username,
      'organization': organization
    });

    if (response.statusCode == 200) {
      settingsService.setElementaRefreshToken(response.data['refreshToken']);
      elementaToken = response.data['accessToken'];
      settingsService.setElementaToken(elementaToken!);
    }
  }

  Future<network.Response<dynamic>> _retry(
      network.RequestOptions requestOptions) async {
    final options = new network.Options(
      method: requestOptions.method,
      headers: requestOptions.headers,
    );
    return _dio!.request<dynamic>(requestOptions.path,
        data: requestOptions.data,
        queryParameters: requestOptions.queryParameters,
        options: options);
  }

  Future<void> refreshToken() async {
    final refreshToken = settingsService.getElementaRefreshToken();
    final username = settingsService.getElementaUsername();
    final organization = settingsService.getOrganization();

    final response = await _dio!
        .post(AppConfig.ascensciaRootUrl + ElementaApi.refreshToken, data: {
      'refreshToken': refreshToken,
      'username': username,
      'organization': organization
    });

    if (response.statusCode == 200) {
      settingsService.setElementaRefreshToken(response.data['refreshToken']);
      elementaToken = response.data['accessToken'];
      settingsService.setElementaToken(elementaToken!);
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
      _dio!.options.headers.addAll({
        "Accept": "application/json",
        "Content-Type": 'application/json',
        "Access-Control-Allow-Origin": '*'
      });
      debugPrint("URL : ${AppConfig.ascensciaRootUrl}");
      return await _dio!.post(AppConfig.ascensciaRootUrl + ElementaApi.login,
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

  Future<bool> verifySession(String username, String organization,
      String accessToken, String url) async {
    try {
      _dio!.options.headers.addAll({
        //"Authorization": 'Bearer ' + elementaToken!,
        "Accept": "application/json",
        "Content-Type": 'application/json',
        "Access-Control-Allow-Origin": '*',
      });
      Map<String, String> body = {
        "username": username,
        "accessToken": accessToken,
        "organization": organization
      };
      var res = await _dio!.post(url + ElementaApi.verifySession, data: body);
      if (res.statusCode != 201) {
        throw "Login failed";
      }
      return true;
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

  void initializeElementaConfig(String token, String organization) {
    this.elementaToken = token;
    this.organization = organization;
    this.currentActivity!.access_token = token;
    this.currentActivity!.organization = organization;
  }

  void fillUserSchema(String username, String organization) async {
    try {
      _dio!.options.headers.addAll({
        "Authorization": 'Bearer ' + elementaToken!,
        "Accept": "application/json",
        "Content-Type": 'application/json',
        "Access-Control-Allow-Origin": '*',
      });
      debugPrint("[Elementa Service-setUser] Getting User Data Model..");
      var queryUrl = sprintf(
          AppConfig.ascensciaRootUrl + ElementaApi.getUserByUsername,
          [organization, username]);
      var res = await _dio!.get(queryUrl);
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
    _dio!.options.headers.addAll({
      "Authorization": 'Bearer ' + elementaToken!,
      "Accept": "application/json",
      "Content-Type": 'application/json',
      "Access-Control-Allow-Origin": '*',
    });
    currentActivity?.complete = true;
    currentActivity?.ended_at = DateTime.now();
    dynamic json = currentActivity!.spread();
    debugPrint("UPLOADING ACTIVITIY...\n $json");

    var res = await _dio!.post(
        AppConfig.ascensciaRootUrl + ElementaApi.uploadActivity,
        data: currentActivity!.spread(),
        queryParameters: null);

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
