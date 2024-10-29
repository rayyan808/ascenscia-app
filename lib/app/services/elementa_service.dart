import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:ascenscia/app/app_api_url.dart';
import 'package:ascenscia/app/data/models/timeline_event_model.dart';
import 'package:ascenscia/app/prisma/activitySchema.dart';
import 'package:ascenscia/app/prisma/timelineEventSchema.dart';
import 'package:ascenscia/app/prisma/timelineSchema.dart';
import 'package:ascenscia/app/prisma/userSchema.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:dio/dio.dart' as network;
import 'package:dio/io.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:sprintf/sprintf.dart';

class ElementaService {
  final SettingsService settingsService;
  FirebaseAnalytics? analytics;
  ActivitySchema? currentActivity;
  String? elementaURL;
  String? elementaToken;
  String? organization;
  UserSchema? user;
  bool retry = false;
  int retryCounter = 0;

  final network.Dio retryDio = network.Dio(network.BaseOptions(
    connectTimeout: const Duration(seconds: 60), 
    receiveTimeout: const Duration(seconds: 60),
  ));

  final network.Dio _dio = network.Dio(network.BaseOptions(
    connectTimeout: const Duration(seconds: 60), 
    receiveTimeout: const Duration(seconds: 60),
  ));

  // Constructor to inject dependencies
  ElementaService({required this.settingsService}) {
    iniFirebase();
    _configureDio();
    currentActivity = ActivitySchema(
      organization: "empty",
      user_id: 'empty',
      timelines: [],
      complete: false,
      started_at: DateTime.now(),
      experiment_views: 0,
    );
  }

  void iniFirebase() {
    analytics = FirebaseAnalytics.instance;
  }

  void initializeElementaConfig(String organization, String elementaURL) {
    this.organization = organization;
    this.currentActivity?.organization = organization;
    this.elementaURL = elementaURL;
  }

  void _configureDio() {
    _dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        HttpClient client = HttpClient();
        client.badCertificateCallback = (X509Certificate cert, String host, int port) => true;
        return client;
      },
      validateCertificate: (X509Certificate? cert, String host, int port) => true,
    );

    _dio.interceptors.add(network.InterceptorsWrapper(
      onError: (error, handler) async {
        if (retry) {
          handler.resolve(error.response!);
          retry = false;
          return;
        }
        if (error.response?.statusCode == 401) {
          try {
            retry = true;
            final response = await attemptRefreshToken();
            retry = false;
            if (response.data['refreshToken'] != null && response.data['accessToken'] != null) {
              elementaToken = response.data['accessToken'];
              settingsService.setElementaToken(elementaToken!);
              settingsService.setElementaRefreshToken(response.data['refreshToken']);
              settingsService.saveCredentials();
              final newRequestOptions = error.requestOptions;
              newRequestOptions.headers['Authorization'] = 'Bearer $elementaToken';
              handler.resolve(await _retry(newRequestOptions));
            } else {
              throw "Failed to refresh token";
            }
          } catch (e) {
            handler.resolve(error.response!);
          }
        } else {
          handler.next(error);
        }
      },
    ));
  }

  Future<network.Response<dynamic>> _retry(network.RequestOptions requestOptions) async {
    final options = network.Options(
      method: requestOptions.method,
      headers: requestOptions.headers,
    );
    return retryDio.request<dynamic>(requestOptions.path, data: requestOptions.data, options: options);
  }

  Future<network.Response<dynamic>> attemptRefreshToken() async {
    final refreshToken = settingsService.getElementaRefreshToken();
    final username = settingsService.getElementaUsername();
    final organization = settingsService.getElementaOrganization();
    _dio.options.headers['Authorization'] = 'Bearer $refreshToken';
    final body = {
      "username": username,
      "refreshToken": refreshToken,
      "organization": organization,
    };
    return await _dio.post(elementaURL! + ElementaApi.refreshToken, data: body);
  }

  Future<network.Response> elementaLogin(String email, String organization, String password, String url) async {
    final body = {
      "username": email,
      "password": password,
      "organization": organization,
    };
    _dio.options.headers.addAll({
      "Accept": "application/json",
      "Content-Type": 'application/json',
    });
    return await _dio.post(url + ElementaApi.login, data: body);
  }

  Future<network.Response> verifySession(String username, String organization, String accessToken, String url) async {
    _dio.options.headers['Authorization'] = 'Bearer ${settingsService.getElementaToken()}';
    return await _dio.get(url + ElementaApi.verifySession);
  }

  void fillUserSchema(String username, String organization) async {
    try {
      _dio.options.headers['Authorization'] = 'Bearer ${settingsService.getElementaToken()}';
      final queryUrl = sprintf(elementaURL! + ElementaApi.getUserByUsername, [organization, username]);
      final response = await _dio.get(queryUrl);
      user = UserSchema.fromJson(response.data);
      currentActivity?.user_id = user!.id;
    } catch (e) {
      debugPrint("Error loading user schema: $e");
    }
  }

  Future<network.Response> uploadActivity() async {
    _dio.options.headers['Authorization'] = 'Bearer ${settingsService.getElementaToken()}';
    currentActivity?.complete = true;
    currentActivity?.ended_at = DateTime.now();
    return await _dio.post(elementaURL! + ElementaApi.uploadActivity, data: currentActivity!.spread());
  }

  void createEvent(String eventName, Map<String, dynamic> params) {
    analytics?.logEvent(name: eventName, parameters: params);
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
    print("incrementing exp views from ${currentActivity!.experiment_views}");
    currentActivity!.experiment_views++;
  }
}
