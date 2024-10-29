import 'dart:convert';
import 'dart:io' as io;

import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:ascenscia/app/app_api_url.dart';
import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/platform_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';

class ElementaLoginController with ChangeNotifier {
  final PlatformService platformService;
  final SettingsService settingsService;
  final ElementaService elementaService;
  final NetworkService networkService;
  final NotificationService notificationService;

  String inputUsername= "";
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

  ElementaLoginController({
    required this.platformService,
    required this.settingsService,
    required this.elementaService,
    required this.networkService,
    required this.notificationService,
  }) {
    onInit();
  }

  Future<void> onInit() async {
    loadingState = true;
    notifyListeners();  // Notify UI of loading state
    await stateWatcher();
    if (io.Platform.isAndroid) {
      platformService.checkAllPermissions();
    }
    loadingState = false;
    notifyListeners();
  }

  void flip() {
    checkBox = !checkBox;
    notifyListeners();
  }

  Future<void> stateWatcher() async {
    String accessToken = settingsService.getElementaToken();
    String savedUsername = settingsService.getElementaUsername();
    String savedOrganization = settingsService.getElementaOrganization();
    String savedUrl = settingsService.getElementaUrl();
    bool onPremiseMode = settingsService.getOnPremiseMode();
    String onPremiseUrl = settingsService.getonPremiseURL();

    if (accessToken.isNotEmpty && savedUsername.isNotEmpty && savedOrganization.isNotEmpty) {
      try {
        debugPrint("Attempting to Auto-Login with saved Access Token..");
        elementaService.initializeElementaConfig(savedOrganization, savedUrl);

        var response = await elementaService.verifySession(
            savedUsername, savedOrganization, accessToken, savedUrl);

        if (response.statusCode == 200) {
          await loadConfig(
              accessToken, null, savedUsername, savedOrganization, savedUrl, onPremiseMode, onPremiseUrl);
          loadingState = false;
          notifyListeners();
        } else {
          throw "Expired Token";
        }
      } catch (e) {
        loadingState = false;
        notifyListeners();
        notificationService.notifyClientError("Security Token expired!");
      }
    } else {
      loadingState = false;
      notifyListeners();
    }
  }

  void testSpinner(){
    spinnerStop = true;
    notifyListeners();
  }

  Future<void> newLogin(BuildContext context) async {
    inputUrl = inputUrl.trim();
    inputUsername = inputUsername.trim();
    inputOrganization = inputOrganization.trim();
    inputPassword = inputPassword.trim();

    if (switcherValue == 'Cloud') {
      inputUrl = AppConfig.ascensciaRootUrl;
    }

    try {
      var response = await elementaService.elementaLogin(
          inputUsername, inputOrganization, inputPassword, inputUrl);

      if (response.statusCode != 201) {
        throw "Login failed: Please check your organization and credentials";
      }

      spinnerStop = true;
      notifyListeners();

      if (response.data != null) {
        var accessToken = response.data['accessToken'];
        var refreshToken = response.data['refreshToken'];

        await loadConfig(accessToken, refreshToken, inputUsername, inputOrganization, inputUrl,
            inputonPremiseMode, inputonPremiseURL);

        settingsService.setOrganizationName(inputOrganization);
        redirect(context);
      } else {
        throw Exception("Server responded with null data");
      }
    } catch (e) {
      handleError(e);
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
    if (refreshToken != null) settingsService.setElementaRefreshToken(refreshToken);
    if (accessToken != null) settingsService.setElementaToken(accessToken);
    settingsService.setElementaUsername(username);
    settingsService.setOnPremiseMode(onPremiseMode);
    settingsService.setonPremiseURL(onPremiseURL);
    settingsService.setElementaOrganization(organization);
    settingsService.setElementaUrl(url);
    settingsService.saveCredentials();

    elementaService.initializeElementaConfig(organization, url);
  }

  void setOnPremiseMode(bool value) {
    settingsService.setOnPremiseMode(value);
    notifyListeners();
  }

  void redirect(BuildContext context) {
    Navigator.restorablePushNamedAndRemoveUntil(context, Routes.ELN, (route) => false);
  }

  Future<void> resetPassword(BuildContext context, String email) async {
    var params = {
      "email": email.trim(),
      "organization": inputOrganization.trim(),
    };
    try {
      var response = await networkService
          .post(inputUrl + ElementaApi.requestPassword, body: jsonEncode(params));
      if (response.data == "true") {
        passwordSent = true;
        notifyListeners();
      }
    } catch (e) {
      handleError(e);
    }
  }

  void handleError(Object e) {
    if (e is DioException) {
      notificationService.notifyClientError(e.response?.data.toString() ?? "Unknown Dio error");
    } else {
      notificationService.notifyClientError(e.toString());
    }
  }
}
