import 'dart:convert';
import 'dart:io' as io;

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
import 'package:get/get.dart';

class ElementaLoginController extends GetxController {
  PlatformService platformService = Get.find();
  SettingsService settingsService = Get.find();
  ElementaService elementaService = Get.find();
  NetworkService networkService = Get.find();
  NotificationService notificationService = Get.find<NotificationService>();

  String inputUsername = "";
  String inputPassword = "";
  String inputOrganization = "";
  String inputUrl = AppConfig.ascensciaRootUrl;
  final List<String> options = ['Cloud', 'Local'];
  String switcherValue = 'Cloud';

  bool loadingState = false;
  bool checkBox = false;
  bool spinnerStop = false;
  bool passwordSent = false;
  bool tutorialVirgin = true;

  @override
  void onInit() async {
    loadingState = true;
    stateWatcher();
    tutorialVirgin = settingsService.gettutorialVirgin();
    if (io.Platform.isAndroid)
      platformService
          .checkAllPermissions(); //@TODO: Add confirmation callback for iOS
    super.onInit();
  }

  flip() {
    checkBox = !checkBox;
  }

  void stateWatcher() async {
    String accessToken = settingsService.getElementaToken();
    String savedUsername = settingsService.getElementaUsername();
    String savedOrganization = settingsService.getOrganization();
    String savedUrl = settingsService.getElementaUrl();

    if (accessToken != "" && savedUsername != "" && savedOrganization != "") {
      try {
        debugPrint("Attempting to Auto-Login with saved Access Token..");
        elementaService.initializeElementaConfig(accessToken,
            savedOrganization); //Must provide the service with its own copy
        bool res = await elementaService.verifySession(
            savedUsername, savedOrganization, accessToken, savedUrl);
        if (res) {
          await loadConfig(
              accessToken, savedUsername, savedOrganization, savedUrl);
          redirect();
          loadingState = false;
          update();
        }
        return;
      } catch (e) {
        loadingState = false;
        update();
        print(e);
        notificationService
            .notifyClientError("Security Token expired! $loadingState");
      }
    } else {
      loadingState = false;
      debugPrint("User didnt have saved accesstoken username org combo");
      update();
    }
  }

  Future<void> newLogin() async {
    if (switcherValue == 'Cloud') {
      inputUrl = AppConfig.ascensciaRootUrl;
    }
    AppConfig.ascensciaRootUrl = inputUrl;
    try {
      //bubbles up a DioError for Notifications
      var response = await elementaService.elementaLogin(
          inputUsername.replaceAll(' ', ''),
          inputOrganization,
          inputPassword,
          inputUrl); //Throwable
      if (response.statusCode != 201) {
        return;
      } else {
        spinnerStop = true;
        update();
        print(response.data);
        if (response.data != null) {
          var accessToken = response.data['access_token']!;
          debugPrint("Access Token: $accessToken");
          await loadConfig(
              accessToken, inputUsername, inputOrganization, inputUrl);
          redirect();
        } else {
          throw Exception("Server responded with null data");
        }
      }
    } catch (e) {
      print(e);
      switch (e.runtimeType) {
        case DioError:
          notificationService
              .notifyClientError("${(e as DioError).response!.data!}");
          break;
        default:
          print(e);
          notificationService.notifyClientError(e.toString());
          break;
      }
    }
  }

  Future<void> loadConfig(String accessToken, String username,
      String organization, String url) async {
    elementaService.initializeElementaConfig(accessToken, organization);
    settingsService.setElementaUsername(username);
    settingsService.setElementaToken(accessToken);
    settingsService.setOrganization(organization);
    settingsService.setElementaUrl(url);
    await settingsService.saveCredentials();
    elementaService.fillUserSchema(username, organization);
  }

  void redirect() {
    if (tutorialVirgin) {
      if (io.Platform.isAndroid) {
        Get.offAndToNamed(Routes.ELN);
      } else {
        Get.offAndToNamed(Routes.TUTORIAL);
      }
    } else {
      Get.offAndToNamed(Routes.ELN);
    }
    Get.delete<ElementaLoginController>();
  }

  void resetPassword(String email, String organization, String url) async {
    var params = {
      "email": email,
      "organization": organization,
    };
    try {
      var response = await networkService
          .post(url + ElementaApi.requestPassword, body: jsonEncode(params));
      if (response.data == "true") {
        passwordSent = true;
        update();
      }
    } catch (e) {
      print(e);
      notificationService.notifyClientError(e.toString());
    }
  }
}
