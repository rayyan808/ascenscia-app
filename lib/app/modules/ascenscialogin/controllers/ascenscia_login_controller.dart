import 'dart:convert';
import 'dart:io' as io;

import 'package:dio/dio.dart';
import 'package:ascenscia/app/app_api_url.dart';
import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/services/ascenscia_service.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/platform_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:get/get.dart';

class AscensciaLoginController extends GetxController {
  PlatformService platformService = Get.find();
  SettingsService settingsService = Get.find();
  AscensciaService ascensciaService = Get.find();
  NetworkService networkService = Get.find();
  NotificationService notificationService = Get.find<NotificationService>();

  String inputUsername = "";
  String inputPassword = "";
  String inputOrganization = "";
  String inputUrl = "https://ascenscia.app/";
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
    String accessToken = settingsService.getascensciaToken();
    String savedUsername = settingsService.getascensciaUsername();
    String savedOrganization = settingsService.getOrganization();
    String savedUrl = settingsService.getascensciaUrl();

    if (accessToken != "" && savedUsername != "" && savedOrganization != "") {
      try {
        print("Attempting to Auto-Login with saved Access Token..");
        ascensciaService.initializeascensciaConfig(accessToken,
            savedOrganization); //Must provide the service with its own copy
        bool res = await ascensciaService.validate(
            savedUsername, savedOrganization, accessToken, savedUrl);
        if (res) {
          loadConfig(accessToken, savedUsername, savedOrganization, savedUrl);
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
      print("User didnt have saved accesstoken username org combo");
      update();
    }
  }

  Future<void> newLogin() async {
    if (switcherValue == 'Cloud') {
      inputUrl = 'https://ascenscialabs.app/';
    }
    AppConfig.ascensciaRootUrl = inputUrl;
    try {
      //bubbles up a DioError for Notifications
      var response = await ascensciaService.ascensciaLogin(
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
          print("Access Token: $accessToken");
          loadConfig(accessToken, inputUsername, inputOrganization, inputUrl);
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

  void loadConfig(
      String accessToken, String username, String organization, String url) {
    ascensciaService.initializeascensciaConfig(accessToken, organization);
    settingsService.setascensciaUsername(username);
    settingsService.setascensciaToken(accessToken);
    settingsService.setOrganization(organization);
    settingsService.setascensciaUrl(url);
    settingsService.saveCredentials();
    ascensciaService.fillUserSchema(username, organization);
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
    Get.delete<AscensciaLoginController>();
  }

  void resetPassword(String email, String organization, String url) async {
    var params = {
      "email": email,
      "organization": organization,
    };
    try {
      var response = await networkService
          .post(url + ascensciaApi.requestPassword, body: jsonEncode(params));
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
