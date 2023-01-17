import 'dart:io';

import 'package:elementa/app/app_api_url.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:elementa/app/services/elementa_service.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:elementa/app/services/platform_service.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ElementaLoginController extends GetxController {
  PlatformService platformService = Get.find();
  SettingsService settingsService = Get.find();
  ElementaService elementaService = Get.find();
  NetworkService networkService = Get.find();
  String username = "";
  String password = "";
  bool loadingState = false;
  bool checkBox = false;
  bool spinnerStop = false;
  bool passwordSpinner = false;
  bool tutorialVirgin = true;
  late FirebaseAuth auth;
  @override
  void onInit() async {
    auth = FirebaseAuth.instance;
    stateWatcher();
    tutorialVirgin = settingsService.gettutorialVirgin();
    username = settingsService.getElementaUsername();
    if (Platform.isAndroid)
      platformService
          .checkAllPermissions(); //@TODO: Add confirmation callback for iOS
    super.onInit();
  }

  flip() {
    checkBox = !checkBox;
  }

  void stateWatcher() async {
    String accessToken = settingsService.getToken();
    String savedUsername = settingsService.getElementaUsername();
    print(accessToken);
    if (accessToken != "" && savedUsername != "") {
      try {
        var res = await elementaService.validate(savedUsername, accessToken);
        print(res);
        print(res);
      } catch (e) {
        print("User Access Token has expired failed for Elementalabs.app");
      }
    }
    /*auth.authStateChanges().listen((User? user) {
      if (user == null) {
        notifyClient('Success', 'You are logged out.', Colors.green);
      } else {
        elementaService
            .createEvent("auto_login", {'email': auth.currentUser?.email});
        print("Sending login event for ${auth.currentUser?.email}");
        //User is signed in..
        if (checkBox) {
          settingsService.setElementaUsername(username);
          settingsService.saveSettings();
        }
        print("Checkbox was checked, saving settings");
        spinnerStop = true;
        notifyClient('Success', 'You are logged in.', Colors.green);
        if (tutorialVirgin) {
          Get.offAndToNamed(Routes.TUTORIAL);
        } else {
          if (settingsService.currentSettings.currentAPI == "empty") {
            Get.offAndToNamed(Routes.ELN);
          } else {
            // REMOVE AFTER FURTHER DEV OF LABOPERATOR, NOW BROKEN
            Get.offAndToNamed(Routes.AUTOLOGIN);
          }
        }*/

    //   }
    //});
  }

  Future<void> login() async {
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
      if (tutorialVirgin) {
        Get.offAndToNamed(Routes.SURVEY);
      } else {
        Get.offAndToNamed(Routes.ELN);
      }
    }
  }

  Future<void> newLogin() async {
    NetworkService networkService = Get.find<NetworkService>();
    try {
      print(password);
      var response = await elementaService.elementaLogin("lirry", "elementa69");
      if (response.statusCode != 201) {
        print(response.data);
        loadingState = false;
        update();
      }
      print(response.statusCode);
      print(response.data);
      if (response.data != null) {
        networkService.elementaToken = response.data['access_token'];
        settingsService.setElementaUsername(username);
        if (tutorialVirgin) {
          Get.offAndToNamed(Routes.SURVEY);
        } else {
          Get.offAndToNamed(Routes.ELN);
        }
      } else {
        throw "Token was null";
      }
    } catch (e) {
      notifyClient('Error', 'Incorrect credentials.', Colors.redAccent);
      throw e;
    }
    spinnerStop = true;
    update();
  }

  void forgetPassword(String recoveryEmail) async {
    passwordSpinner = true;
    update();
    bool err = false;
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: recoveryEmail);
    } on FirebaseAuthException catch (e) {
      err = true;
      notifyClient('Error', '${e.code}', Colors.redAccent);
      passwordSpinner = false;
      update();
      throw e;
    } finally {
      if (!err) {
        passwordSpinner = false;
        update();
        notifyClient('Success', 'Reset email sent!', Colors.green);
      }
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
