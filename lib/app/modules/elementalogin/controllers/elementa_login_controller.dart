import 'dart:convert';
import 'dart:io' as io;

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
    if (accessToken != "" && savedUsername != "") {
      try {
        bool res = await elementaService.validate(savedUsername, accessToken);
        if (res) redirect();
        return;
      } catch (e) {
        print("User Access Token has expired failed for Elementalabs.app");
      }
    }
  }

  /* Future<void> login() async {
    //@TODO: Intepret json  HEADER
    if (username != "rayyanhasabigdick") {
      try {
        UserCredential _ = await FirebaseAuth.instance
            .signInWithEmailAndPassword(email: username, password: password);
      } on FirebaseAuthException catch (e) {
        if (e.code == 'user-not-found') {
          notifyClient(
              'Error', 'No user found for that email.', Colors.redAccent);
          spinnerStop = true;
        } else if (e.code == 'wrong-password') {
          notifyClient('Error', 'Wrong password provided for that user.',
              Colors.redAccent);
          spinnerStop = true;
        }
      }
    } else {
      settingsService.makeAdmin();
      notifyClient('Success', 'Hey big daddy.', Colors.green);
      spinnerStop = true;
      redirect();
    }
  } */

  Future<void> newLogin() async {
    try {
      var response = await elementaService.elementaLogin(username, password);
      if (response.statusCode != 201) {
        print(response.data);
        loadingState = false;
        update();
      }
      print(response.statusCode);
      print(response.data);
      if (response.data != null) {
        print('came till here!');
        elementaService.setUser(username);
        elementaService.initializeToken(response.data['access_token']);
        settingsService.setElementaUsername(username);
        settingsService.setElementaToken(response.data['access_token']);
        settingsService.saveCredentials();
        redirect();
      } else {
        throw "Token was null";
      }
    } catch (e) {
      notificationService.notifyClientError('Incorrect credentials.');
      throw e;
    }
    spinnerStop = true;
    update();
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

  Future<void> changeOrganization(String orgString) async {
    try {
      elementaService.reiniMongo(orgString);
      print('noice');
    } catch (e) {
      print('ERROR + $e');
    }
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
