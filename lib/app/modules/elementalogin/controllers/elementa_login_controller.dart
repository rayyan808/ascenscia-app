import 'package:elementa/app/data/api/auth_api.dart';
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
  var settingsService = Get.find<SettingsService>();
  String username = "TestLogin";
  String password = "0000000000";
  bool qrOpen = false;

  flip() {
    qrOpen = !qrOpen;
  }

  Future<void> login() async {
    //@TODO: Intepret json  HEADER
    try {
      FirebaseAuth auth = FirebaseAuth.instance;
      auth.authStateChanges().listen((User? user) {
        if (user == null) {
          notifyClient('You are logged out.');
        } else {
          notifyClient('You are logged in.');
          Get.offAndToNamed(Routes.ELN);
        }
      });
      UserCredential _ = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: username, password: password);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        notifyClient('No user found for that email.');
      } else if (e.code == 'wrong-password') {
        notifyClient('Wrong password provided for that user.');
      }
    }
  }

  void notifyClient(String s) async {
    await Future.delayed(Duration(seconds: 1));
    Get.snackbar("Elementa info", s,
        backgroundColor: UiConstants.primaryColor,
        colorText: UiConstants.redAccent,
        snackPosition: SnackPosition.BOTTOM);
  }
}
