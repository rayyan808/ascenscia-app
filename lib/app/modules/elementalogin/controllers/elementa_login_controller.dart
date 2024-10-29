import 'dart:convert';
import 'dart:io' as io;

import 'package:ascenscia/main.dart';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:ascenscia/app/app_api_url.dart';
import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/platform_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ElementaLoginController extends GetxController {
  PlatformService platformService = getIt<PlatformService>();
  SettingsService settingsService = getIt<SettingsService>();
  ElementaService elementaService = getIt<ElementaService>();
  NetworkService networkService = getIt<NetworkService>();
  NotificationService notificationService = getIt<NotificationService>();

  String inputUsername = "";
  String inputPassword = "";
  String inputOrganization = "";
  String inputUrl = AppConfig.ascensciaRootUrl;
  String inputonPremiseURL = "onpremdev.westeurope.cloudapp.azure.com";
  final List<String> options = ['Cloud', 'Local'];
  String switcherValue = 'Cloud';

  bool loadingState = false;
  bool checkBox = false;
  bool spinnerStop = false;
  bool passwordSent = false;
  bool inputonPremiseMode = false;

  @override
  void onInit() async {
    super.onInit();
    loadingState = true;
    stateWatcher();
    if (io.Platform.isAndroid)
      platformService
          .checkAllPermissions(); //@TODO: Add confirmation callback for iOS
  }

  flip() {
    checkBox = !checkBox;
  }

  void stateWatcher() async {
    String accessToken = settingsService.getElementaToken();
    String savedUsername = settingsService.getElementaUsername();
    String savedOrganization = settingsService.getElementaOrganization();
    String savedUrl = settingsService.getElementaUrl();
    bool onPremiseMode = settingsService.getOnPremiseMode();
    String onPremiseUrl = settingsService.getonPremiseURL();

    if (accessToken != "" && savedUsername != "" && savedOrganization != "") {
      try {
        debugPrint("Attempting to Auto-Login with saved Access Token..");
        elementaService.initializeElementaConfig(savedOrganization,
            savedUrl); //Must provide the service with its own copy

        var response = await elementaService.verifySession(
            savedUsername, savedOrganization, accessToken, savedUrl);
        print("Response from verify Session: ${response.statusCode}");
        if (response.statusCode == 200) {
          //DIO Interceptor has injected the new tokens, we dont need to re-save
          await loadConfig(null, null, savedUsername, savedOrganization,
              savedUrl, onPremiseMode, onPremiseUrl);
          redirect();
          loadingState = false;
          update();
        } else {
          throw "Expired Token";
        }
      } catch (e) {
        loadingState = false;
        update();
        print(e.toString());
        notificationService.notifyClientError("Security Token expired!");
      }
    } else {
      loadingState = false;
      print("User didnt have saved accesstoken username org combo");
      update();
    }
  }

  Future<void> newLogin() async {
    inputUrl = inputUrl.removeAllWhitespace;
    inputUsername = inputUsername.removeAllWhitespace;
    inputOrganization = inputOrganization.removeAllWhitespace;
    inputPassword = inputPassword.removeAllWhitespace;

    if (switcherValue == 'Cloud') {
      inputUrl = AppConfig.ascensciaRootUrl;
    }
    AppConfig.ascensciaRootUrl = inputUrl;
    try {
      //bubbles up a DioError for Notifications
      var response = await elementaService.elementaLogin(
          inputUsername,
          inputOrganization,
          inputPassword,
          AppConfig.ascensciaRootUrl); //Throwable
      if (response.statusCode != 201) {
        if (response.statusCode == 400 || response.statusCode == 500) {
          throw "Login failed: Please check your organization and credentials";
        }
        if (response.statusCode == null) {
          throw "Login failed: Please check your internet connection";
        } else {
          throw "Failed to login";
        }
      } else {
        spinnerStop = true;
        update();

        if (response.data != null) {
          debugPrint("reading accessToken");
          var accessToken = response.data['accessToken']!;
          var refreshToken = response.data['refreshToken']!;
          await loadConfig(
              accessToken,
              refreshToken,
              inputUsername,
              inputOrganization,
              inputUrl,
              inputonPremiseMode,
              inputonPremiseURL);
          settingsService.setOrganizationName(inputOrganization);
          redirect();
        } else {
          throw Exception("Server responded with null data");
        }
      }
    } catch (e) {
      print(e.toString());
      switch (e.runtimeType) {
        case DioException:
          notificationService
              .notifyClientError("${(e as DioException).response!.data!}");
          break;
        default:
          print(e.toString());
          notificationService.notifyClientError(e.toString());
          break;
      }
    }
  }

  Future<void> loadConfig(
      String? accessToken,
      String? refreshToken,
      String username,
      String organization,
      String url,
      bool onPremiseMode,
      String onPremiseURL) async {
    if (refreshToken != null)
      settingsService.setElementaRefreshToken(refreshToken);
    if (accessToken != null) settingsService.setElementaToken(accessToken);
    settingsService.setElementaUsername(username);
    settingsService.setOnPremiseMode(onPremiseMode);
    settingsService.setonPremiseURL(onPremiseURL);
    settingsService.setElementaOrganization(organization);
    settingsService.setElementaUrl(url);
    settingsService.saveCredentials();
    elementaService.initializeElementaConfig(organization, url);
    try {
      elementaService.fillUserSchema(username, organization);
    } catch (e) {
      print("Failed to load User Schema. Redirecting to Login!");
      throw "Failed to load User Schema!";
    }
  }

  void setOnPremiseMode(value) {
    settingsService.setOnPremiseMode(value);
  }

  void redirect() {
    Navigator.restorablePushNamedAndRemoveUntil(
        Get.context!, Routes.ELN, (route) => false);
    Get.delete<ElementaLoginController>();
  }

  void resetPassword(String email, String organization, String url) async {
    var params = {
      "email": email.removeAllWhitespace,
      "organization": organization.removeAllWhitespace,
    };
    try {
      var response = await networkService
          .post(url + ElementaApi.requestPassword, body: jsonEncode(params));
      if (response.data == "true") {
        passwordSent = true;
        update();
      }
    } catch (e) {
      print(e.toString());
      notificationService.notifyClientError(e.toString());
    }
  }
}
