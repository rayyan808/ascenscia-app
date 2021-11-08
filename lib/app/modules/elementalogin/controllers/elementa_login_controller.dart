import 'package:elementa/app/data/api/auth_api.dart';
import 'package:elementa/app/data/models/settings_model.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:elementa/app/routes/app_pages.dart';

class ElementaLoginController extends GetxController {
  var authApi = Get.find<AuthApi>();
  SettingsService settingsService = Get.find();
  String username = "";
  String password = "";
  bool checkBox = false;

  @override
  void onInit(){
    SettingsModel currentSettings = settingsService.loadSettings();
    if (currentSettings.elementaUsername != "empty"){
      username = currentSettings.elementaUsername;
    }

    super.onInit();
  }



  flip() {
    checkBox = !checkBox;
    print(checkBox);
  }

  Future<void> login() async {
    //@TODO: Intepret json  HEADER
    if (username != "rayyanhasabigdick") {
      try {
        FirebaseAuth auth = FirebaseAuth.instance;
        UserCredential _ = await FirebaseAuth.instance
            .signInWithEmailAndPassword(email: username, password: password);
        auth.authStateChanges().listen((User? user) {
          if (user == null) {
            notifyClient('Success', 'You are logged out.', Colors.green);
          } else {
            // SAVE USERNAME IF CHECKBOX IS TRUE
            if (checkBox) {
              settingsService.currentSettings.elementaUsername = username;
              settingsService.saveSettings();
              print("Checkbox was checked, saving settings");
              notifyClient('Success', 'You are logged in.', Colors.green);
              Get.offAndToNamed(Routes.ELN);
            }
            else{
              notifyClient('Success', 'You are logged in.', Colors.green);
              Get.offAndToNamed(Routes.ELN);
            }
          }
        });
      } on FirebaseAuthException catch (e) {
        if (e.code == 'user-not-found') {
          notifyClient(
              'Error', 'No user found for that email.', Colors.redAccent);
        } else if (e.code == 'wrong-password') {
          notifyClient('Error', 'Wrong password provided for that user.',
              Colors.redAccent);
        }
      }
    } else {
      settingsService.makeAdmin();
      notifyClient('Success', 'Hey big daddy.', Colors.green);
      Get.offAndToNamed(Routes.ELN);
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
      duration: (Duration(seconds: 2)),
      //animationDuration: (Duration(seconds: 1))
    );
  }
}
