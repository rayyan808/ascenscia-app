import 'dart:convert';
import 'dart:io' as io;

import 'package:ascenscia/app/routes/app_routes.dart';
import 'package:ascenscia/app/services/navigation_service.dart';
import 'package:ascenscia/main.dart';
import 'package:dio/dio.dart';
import 'package:ascenscia/app/app_api_url.dart';
import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/platform_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/string_extensions.dart';

class ElementaLoginController extends ChangeNotifier {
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
  bool _loadingState = false;
  get loadingState => _loadingState;

  bool checkBox = false;
  bool _spinnerStop = false;
  bool _passwordSent = false;
  get spinnerStop => _spinnerStop;
  get passwordSent => _passwordSent;
  bool inputonPremiseMode = false;
  late BuildContext context;
  ElementaLoginController(BuildContext context) {
    this.context = context;
    inputOrganization = settingsService.getOrganizationName() ?? '';
    _loadingState = true;
    notifyListeners();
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
          bool? configLoaded = await loadConfig(null, null, savedUsername,
              savedOrganization, savedUrl, onPremiseMode, onPremiseUrl);
          if (configLoaded != null && configLoaded) {
            redirect();
            _loadingState = false;
            notifyListeners();
          }
        } else {
          throw "Expired Token";
        }
      } catch (e) {
        _loadingState = false;
        notifyListeners();
        print(e.toString());
        notificationService.notifyClientError(
            context, "Security Token expired!");
      }
    } else {
      _loadingState = false;
      print("User didnt have saved accesstoken username org combo");
      notifyListeners();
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
          print(inputUsername);
          print(inputOrganization);
          throw "Login failed: Please check your organization and credentials";
        }
        if (response.statusCode == null) {
          throw "Login failed: Please check your internet connection";
        } else {
          throw "Failed to login";
        }
      } else {
        _spinnerStop = true;
        notifyListeners();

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
          notificationService.notifyClientError(
              context, "${(e as DioException).response!.data!}");
          break;
        default:
          print(e.toString());
          notificationService.notifyClientError(context, e.toString());
          break;
      }
    }
  }

  Future<bool?> loadConfig(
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
      return true;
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
        NavigationService.navigatorKey.currentContext!,
        Routes.ELN,
        (route) => false);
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
        _passwordSent = true;
        notifyListeners();
      }
    } catch (e) {
      print(e.toString());
      notificationService.notifyClientError(context, e.toString());
    }
  }
}
