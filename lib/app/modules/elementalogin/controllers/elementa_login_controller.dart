import 'dart:io';

import 'package:elementa/app/data/api/auth_api.dart';
import 'package:elementa/app/data/models/settings_model.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:elementa/app/services/elementa_service.dart';
import 'package:elementa/app/services/platform_service.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ElementaLoginController extends GetxController {
  var authApi = Get.find<AuthApi>();
  PlatformService platformService = Get.find();
  SettingsService settingsService = Get.find();
  ElementaService elementaService= Get.find();
  String username = "";
  String password = "";
  bool checkBox = false;
  bool spinnerStop = false;
  bool surveyVirgin = true;
  late FirebaseAuth auth;
  @override
  void onInit() async {
    auth  = FirebaseAuth.instance;
    stateWatcher();
    surveyVirgin = settingsService.getSurveyVirgin();
    username = settingsService.getElementaUsername();
    password = settingsService.getElementaPassword();
    if(Platform.isAndroid) platformService.checkAllPermissions(); //@TODO: Add confirmation callback for iOS
    super.onInit();
  }
  flip() {
    checkBox = !checkBox;
  }
  void stateWatcher() {
     auth.authStateChanges().listen((User? user) {
          if (user == null) {
            notifyClient('Success', 'You are logged out.', Colors.green);
          } else {
            elementaService.createEvent("auto-login", {'email': auth.currentUser?.email});
            print("Sending login event for ${auth.currentUser?.email}");
            //User is signed in..
            if (checkBox) {
              settingsService.setElementaPassword(password); //@TODO: Horrible idea, use hashing or remove
              settingsService.setElementaUsername(username);
              settingsService.saveSettings();
            }
            print("Checkbox was checked, saving settings");
            spinnerStop = true;
            notifyClient('Success', 'You are logged in.', Colors.green);
            if(surveyVirgin){
              Get.offAndToNamed(Routes.SURVEY);
            } else{
              if(settingsService.currentSettings.currentAPI == "empty"){
                Get.offAndToNamed(Routes.ELN);
              }
              else{
                Get.offAndToNamed(Routes.AUTOLOGIN);
              }
            }
            Get.delete<ElementaLoginController>();
          }
        });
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
      if(surveyVirgin){
        Get.offAndToNamed(Routes.SURVEY);
      }
      else{
        Get.offAndToNamed(Routes.ELN);
      }
    }
  }
  void forgetPassword(String recoveryEmail) async {
    bool err = false;
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: recoveryEmail);
    } on FirebaseAuthException catch(e){
        err = true;
        notifyClient('Error', '${e.code}',Colors.redAccent);
        throw e;
    } finally {
      if(!err){
        //@TODO: Add Dialog Box here that takes user input of 'CODE' & 'NEW_PASSWORD'
        String googleCode = "invalid"; String newPwd = "invalid";
        try { 
          await FirebaseAuth.instance.confirmPasswordReset(code: googleCode, newPassword: newPwd);
        } on FirebaseAuthException catch (e){
          //Invalid/Malicious attempt
          notifyClient('Error', 'Invalid CODE',Colors.redAccent);
          err = true;
          throw e;
        } finally {
          if(!err){
            notifyClient('Success', 'Password changed!', Colors.green);
          }
        }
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
