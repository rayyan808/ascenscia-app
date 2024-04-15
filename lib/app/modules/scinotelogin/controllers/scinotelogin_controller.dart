import 'dart:convert';

import 'package:ascenscia/app/app_api_url.dart';
import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/data/api/notebook_api.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:flutter/foundation.dart';
import 'package:sprintf/sprintf.dart';
import 'package:url_launcher/url_launcher.dart';

class SciNoteLoginController extends GetxController {
  NotebookAPI notebookAPI = Get.find<NotebookAPI>();
  SettingsService settingsService = Get.find();
  NetworkService networkService = Get.find();
  NotificationService notificationService = Get.find();
  String orgName = "";
  String appid = "";
  String secret = "";
  String serverName = "https://ascenscia-test.scinote.net/";
  String authCode = "";

  @override
  void onInit() {
    super.onInit();
  }

  void getAuthCode() async {
    var requestUrl = sprintf(
        "https://ascenscia-test.scinote.net/" + SciNoteApi.oAuthAuthorize,
        [SciNoteApi.clientID, SciNoteApi.redirectUri]);
    print(requestUrl);
    await launchUrl(Uri.parse(requestUrl), mode: LaunchMode.externalApplication);
  }

  void login() async {
    try {
      Map<String, String> params = {};
      params['client_secret'] = SciNoteApi.clientSecret;
      params['client_id'] = SciNoteApi.clientID;
      params['code'] = "$authCode";
      params['grant_type'] = "authorization_code";
      params['redirect_uri'] = SciNoteApi.redirectUri;

      var requestUrl = serverName;
      print(params);
      var response = await networkService.post(
          requestUrl + SciNoteApi.oAuthExchange,
          body: params,
          headers: {"Content-Type": "application/x-www-form-urlencoded"});
      debugPrint("RESPONSE $response");
      if (response.statusCode != 200) throw "Token Invalid";
      AppConfig.rootUrl = serverName + "api/";
      settingsService.setElnCredentials(
          "SciNote", response.data['access_token']!, AppConfig.rootUrl);
      settingsService.setELNRefreshToken(response.data['refresh_token']!);

      debugPrint("GOT TOKENS!");
      debugPrint("ACCESS TOKEN ${settingsService.getELNAccessToken()}");
      debugPrint("REFRESH TOKEN ${settingsService.getELNRefreshToken()}");

      var auth = await notebookAPI
          .loadAPI("SciNote", {"token": settingsService.getELNAccessToken()});
      if (auth) {
        Get.offAndToNamed(Routes.HOME);
        settingsService.saveCredentials();
        Get.delete<SciNoteLoginController>();
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }
}
