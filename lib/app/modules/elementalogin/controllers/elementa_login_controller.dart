import 'dart:convert';
import 'dart:io' as io;

import 'package:dio/dio.dart';
import 'package:elementa/app/app_api_url.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:elementa/app/services/elementa_service.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:elementa/app/services/notification_service.dart';
import 'package:elementa/app/services/platform_service.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ElementaLoginController extends GetxController {
  PlatformService platformService = Get.find();
  SettingsService settingsService = Get.find();
  ElementaService elementaService = Get.find();
  NetworkService networkService = Get.find();
  NotificationService notificationService = Get.find<NotificationService>();
  String username = "";
  String password = "";
  String organization = "";
  bool loadingState = false;
  bool checkBox = false;
  bool spinnerStop = false;
  bool passwordSpinner = false;
  bool tutorialVirgin = true;
  @override
  void onInit() async {
    stateWatcher();
    tutorialVirgin = settingsService.gettutorialVirgin();
    username = settingsService.getElementaUsername();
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
    if (accessToken != "" && savedUsername != "") {
      try {
        print("Attempting to Auto-Login with saved Access Token..");
        elementaService.initializeElementaConfig(accessToken,
            organization); //Must provide the service with its own copy
        bool res = await elementaService.validate(
            savedUsername, savedOrganization, accessToken);
        if (res) redirect();
        return;
      } catch (e) {
        print(e);
        notificationService.notifyClientError("Security Token expired!");
      }
    } else {
      print("User didnt have saved accesstoken username combo");
    }
  }

  Future<void> newLogin() async {
    try {
      //bubbles up a DioError for Notifications
      var response = await elementaService.elementaLogin(
          username.replaceAll(' ', ''), organization, password); //Throwable
      if (response.statusCode != 201) {
        return;
      } else {
        spinnerStop = true;
        update();
        print(response.data);
        if (response.data != null) {
          var accessToken = response.data['access_token']!;
          print("Access Token: $accessToken");
          elementaService.initializeElementaConfig(accessToken, organization);
          settingsService.setElementaUsername(username);
          settingsService.setElementaToken(accessToken);
          settingsService.setOrganization(organization);
          settingsService.saveCredentials();
          elementaService.fillUserSchema(username, organization);
          redirect();
        } else {
          throw Exception("Server responded with null data");
        }
      }
    } catch (e) {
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

  void resetPassword(String email) async {
    var params = {
      "email": email,
    };
    try {
      var response = await networkService.post(ElementaApi.requestPassword,
          body: jsonEncode(params));
      print(response);
    } catch (e) {
      print(e);
    }
  }

  void notifyClient(String category, String message, Color c) async {
    await Future.delayed(Duration(seconds: 1));
    Get.snackbar(
      category, message,
      backgroundColor: c,
      colorText: Colors.white,
      snackPosition: SnackPosition.TOP,
      shouldIconPulse: true,
      duration: (Duration(seconds: 1)),
      //animationDuration: (Duration(seconds: 1))
    );
  }
}
