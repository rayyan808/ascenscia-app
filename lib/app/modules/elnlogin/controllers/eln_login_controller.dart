import 'dart:convert';

import 'package:ascenscia/app/app_api_url.dart';
import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/api/notebook_api.dart';
import 'package:ascenscia/app/data/api/notebooks/biovia/constants.dart';
import 'package:ascenscia/app/data/api/notebooks/labfolder/constants.dart';
import 'package:ascenscia/app/data/api/notebooks/labguru/constants.dart';
import 'package:ascenscia/app/data/api/notebooks/laboperator/constants.dart';
import 'package:ascenscia/app/routes/app_routes.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/main.dart';
import 'package:flutter/material.dart';
import 'package:sprintf/sprintf.dart';
import 'package:app_links/app_links.dart';
import 'package:url_launcher/url_launcher.dart';

// To make a new connection, add

class ElnLoginController extends ChangeNotifier {
  final AppLinks _appLinks = AppLinks();
  NotebookAPI notebookAPI = getIt<NotebookAPI>();
  SettingsService settingsService = getIt<SettingsService>();
  NetworkService networkService = getIt<NetworkService>();
  NotificationService notificationService = getIt<NotificationService>();

  String username = "";
  String password = "";

  String token = "";
  String apiKey = "";
  String secret = "";

  String inputURL = "";

  String orgName = "";
  String appid = "";

  String qrCode = "";

  String authCode = "";
  String domainPrefix = "";

  void login(Eln elnType, BuildContext context) async {
    String accessToken = token;
    String rootURL = inputURL;
    switch (elnType) {
      case Eln.ElabJournal:
        (accessToken, rootURL) = authenticateElabJournal();
        break;
      case Eln.RSpace:
        // Inputs token directly
        break;
      case Eln.Biovia:
        (accessToken, rootURL) = authenticateBiovia();
        break;
      case Eln.ElabFTW:
        accessToken = apiKey;
        break;
      case Eln.LabFolder:
        (accessToken, rootURL) =
            await authenticateLabForward(Eln.LabFolder.name, context);
        break;
      case Eln.LabOperator:
        (accessToken, rootURL) =
            await authenticateLabForward(Eln.LabOperator.name, context);
        break;
      case Eln.SciNote:
        // Inputs token directly
        break;
      case Eln.LabGuru:
        (accessToken, rootURL) = await authenticateLabGuru();
        break;
       case Eln.ClickUp:
        break;
    }
    loginEln(elnType.name, accessToken, rootURL, context);
  }

  void loginEln(
      String eln, String token, String rootURL, BuildContext context) async {
    var auth = await notebookAPI.loadAPI(eln, rootURL, token);
    if (!auth) {
      loginFailed(eln, token, rootURL, context);
      return;
    }
    settingsService.setElnCredentials(eln, notebookAPI.getToken(), rootURL);
    print('TOKEN! ${notebookAPI.getToken()}');
    settingsService.saveCredentials();

    loginSucceeded(context);
  }

  Future<(String accessToken, String rootURL)> authenticateLabForward(
      String product, BuildContext context) async {
    Map<String, String> params = LabOperatorAPI.authObject;
    params['client_secret'] = EnvironmentVariables.labOperatorClientSecret;
    params['client_id'] = EnvironmentVariables.labOperatorClientID;
    params['grant_type'] = "authorization_code";
    params['redirect_uri'] = NativeConfigs.callBackSchema;
    params['scope'] = "openid+profile+offline_access";
    var requestUrl = sprintf(LabOperatorAPI.oAuthLogin, [
      EnvironmentVariables.labOperatorClientID,
      NativeConfigs.callBackSchema
    ]);
    await launchUrl(
      Uri.parse(sprintf(LabOperatorAPI.oAuthLogin, [
        EnvironmentVariables.labOperatorClientID,
        NativeConfigs.callBackSchema
      ])),
      mode: LaunchMode.externalApplication,
    );

   Uri? link;
    try {
      link = await _appLinks.uriLinkStream.firstWhere((u) => u != null).timeout(
        const Duration(seconds: 60),
        onTimeout: () => throw "Timed out waiting for auth callback",
      );
    } catch (e) {
      loginFailed(product, token, LabOperatorAPI.oAuthExchange, context);
      rethrow;
    }

      final authCode = link!.queryParameters['code']!;
        params['code'] = authCode;
        try {
          var response = await networkService.post(LabOperatorAPI.oAuthExchange,
              body: params,
              headers: {"Content-Type": "application/x-www-form-urlencoded"});

          if (response.statusCode != 200) throw "Token Invalid";
          String token = response.data['access_token']!;
          settingsService.setRefreshToken(response.data['refresh_token']!);
          settingsService.setELNOrganization(orgName);
          switch (product) {
            case "LabFolder":
              return (token, LabFolderAPI.defaultURL);
            case "LabOperator":
              return (token, sprintf(LabOperatorAPI.defaultURL, [orgName]));
          }
        } catch (e) {
          loginFailed(product, token, LabOperatorAPI.oAuthExchange, context);
          print("CAUGHT EXCEPTION HERE.");
        }
    return ("failure", "failure");
  }

  (String accessToken, String rootURL) authenticateElabJournal() {
    print("Recieved raw QR value: " + qrCode);
    int midPoint = qrCode.lastIndexOf(';');
    String rootURL = qrCode.substring(0, midPoint);
    String accessToken = qrCode.substring(midPoint + 1, qrCode.length);
    rootURL = "https://" + rootURL + "/api/v1/";
    return (accessToken, rootURL);
  }

  (String accessToken, String rootURL) authenticateBiovia() {
    var bytes = utf8.encode("$username:$password");
    return (base64.encode(bytes), BioviaAPI.defaultURL);
  }

  Future<(String accessToken, String rootURL)> authenticateLabGuru() async {
    try {
      var body = json.encode({
        "login": username,
        "password": password,
      });
      var response = await networkService
          .post(LabGuruAPI.defaultURL + LabGuruAPI.login, body: body);

      String token = response.data['token'];
      return (token, LabGuruAPI.defaultURL);
    } catch (e) {
      return ("failure", "failure");
    }
  }

  void loginSucceeded(BuildContext context) {
    notificationService.notifyClientSuccess(
        context, SnackBarMessage.loginSucceeded);

    Navigator.restorablePushNamedAndRemoveUntil(
      context,
      Routes.HOME,
      (Route<dynamic> route) => false, // Remove all previous routes
    );
    settingsService.saveCredentials();
  }

  void loginFailed(
      String eln, String accessToken, String rootURL, BuildContext context) {
    print(
        "ELN: $eln failed with \n Token $accessToken \n and Root URL: \n $rootURL");
    notificationService.notifyClientError(context, SnackBarMessage.loginFailed);
    settingsService.setElnCredentials("empty", "empty", "empty");
    settingsService.setAPI("empty");
    settingsService.saveSettings();

    Navigator.restorablePushNamedAndRemoveUntil(
        context, Routes.ELN, (route) => false);
  }
}
