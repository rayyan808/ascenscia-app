import 'dart:convert';

import 'package:ascenscia/app/app_api_url.dart';
import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/api/notebook_api.dart';
import 'package:ascenscia/app/data/api/notebooks/biovia/constants.dart';
import 'package:ascenscia/app/data/api/notebooks/labfolder/constants.dart';
import 'package:ascenscia/app/data/api/notebooks/laboperator/constants.dart';
import 'package:ascenscia/app/data/api/notebooks/scinote/constants.dart';
import 'package:ascenscia/app/modules/elnlogin/widgets/eln_login.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sprintf/sprintf.dart';
import 'package:uni_links/uni_links.dart';
import 'package:url_launcher/url_launcher.dart';

// To make a new connection, add

class ElnLoginController extends GetxController {
  NotebookAPI notebookAPI = Get.find<NotebookAPI>();
  SettingsService settingsService = Get.find();
  NetworkService networkService = Get.find();
  NotificationService notificationService = Get.find();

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

  @override
  void onInit() {
    super.onInit();
  }

  void login(Eln elnType) async {
    String accessToken = token;
    String rootURL = inputURL;
    switch (elnType) {
      case Eln.ElabJournal:
        (accessToken, rootURL) = authenticateElabJournal();
        break;
      case Eln.RSpace:
        //The only ELN which inputs tokens directly
        break;
      case Eln.Biovia:
        (accessToken, rootURL) = authenticateBiovia();
        break;
      case Eln.ElabFTW:
        accessToken = apiKey;
        break;
      case Eln.LabFolder:
        (accessToken, rootURL) =
            await authenticateLabForward(Eln.LabFolder.name);
        break;
      case Eln.LabOperator:
        (accessToken, rootURL) =
            await authenticateLabForward(Eln.LabOperator.name);
        break;
      case Eln.SciNote:
        (accessToken, rootURL) = await authenticateScinote();
        break;
    }
    loginEln(elnType.name, accessToken, rootURL);
  }

  void loginEln(String eln, String token, String rootURL) async {
    var auth = await notebookAPI.loadAPI(eln, rootURL, token);
    if (!auth) {
      loginFailed(eln, token, rootURL);
      return;
    }
    settingsService.setElnCredentials(eln, notebookAPI.getToken(), rootURL);
    debugPrint('TOKEN! ${notebookAPI.getToken()}');
    settingsService.saveCredentials();

    loginSucceeded();
  }

  Future<(String accessToken, String rootURL)> authenticateLabForward(
      String product) async {
    Map<String, String> params = LabOperatorAPI.authObject;
    params['client_secret'] = LabOperatorAPI.clientSecret;
    params['client_id'] = LabOperatorAPI.clientID;
    params['grant_type'] = "authorization_code";
    params['redirect_uri'] = NativeConfigs.callBackSchema;
    params['scope'] = "openid+profile+offline_access";
    var requestUrl = sprintf(LabOperatorAPI.oAuthLogin,
        [LabOperatorAPI.clientID, NativeConfigs.callBackSchema]);

    await launchUrl(Uri.parse(requestUrl),
        mode: LaunchMode.externalApplication);
    await for (Uri? link in uriLinkStream) {
      if (link != null) {
        print("DEEP LINK: $link");
        print(link.queryParameters.toString());
        uriLinkStream.drain();
        final authCode = link.queryParameters["code"]!;
        params['code'] = authCode;
        print("Sending OAUTH Exchange..");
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
          loginFailed(product, token, LabOperatorAPI.oAuthExchange);
          print("CAUGHT EXCEPTION HERE.");
        }
      }
    }
    return ("failure", "failure");
  }

  (String accessToken, String rootURL) authenticateElabJournal() {
    debugPrint("Recieved raw QR value: " + qrCode);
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

  Future<(String accessToken, String rootURL)> authenticateScinote() async {
    Map<String, String> params = {};
    params['client_secret'] = SciNoteApi.clientSecret;
    params['client_id'] = SciNoteApi.clientID;
    params['code'] = "$authCode"; //@TODO: Input from ELN_login_view
    params['grant_type'] = "authorization_code";
    params['redirect_uri'] = SciNoteApi.redirectUri;

    var requestUrl = sprintf(SciNoteApi.defaultUrl, [
      domainPrefix
    ]); //@TODO: Link this re-usable variable for Scinote url input (This is jsut the pre-fix domain)
    print(params);
    var response = await networkService.post(
        requestUrl + SciNoteApi.oAuthExchange,
        body: params,
        headers: {"Content-Type": "application/x-www-form-urlencoded"});
    debugPrint("RESPONSE $response");
    if (response.statusCode != 200) throw "Token Invalid";
    settingsService.setRefreshToken(response.data['refresh_token']);
    settingsService.setAccessToken(response.data['access_token']);
    debugPrint("GOT TOKENS!");
    debugPrint("REFRESH TOKEN ${settingsService.getRefreshToken()}");
    return (settingsService.getAccessToken(), requestUrl + 'api/');
  }

  void getSciNoteAuthorizationCode() async {
    var requestUrl = sprintf(SciNoteApi.defaultUrl + SciNoteApi.oAuthAuthorize,
        [domainPrefix, SciNoteApi.clientID, SciNoteApi.redirectUri]);
    print(requestUrl);
    await launchUrl(Uri.parse(requestUrl),
        mode: LaunchMode.externalApplication);
  }

  void loginSucceeded() {
    notificationService.notifyClientSuccess(SnackBarMessage.loginSucceeded);
    Get.offAndToNamed(Routes.HOME);
    settingsService.saveCredentials();
    uriLinkStream.drain();
    Get.delete<ElnLoginController>();
  }

  void loginFailed(String eln, String accessToken, String rootURL) {
    debugPrint(
        "ELN: $eln failed with \n Token $accessToken \n and Root URL: \n $rootURL");
    notificationService.notifyClientError(SnackBarMessage.loginFailed);
    settingsService.setElnCredentials("empty", "empty", "empty");
    settingsService.setAPI("empty");
    settingsService.saveSettings();
    Get.delete<ElnLoginController>();
    Get.offAndToNamed(Routes.ELNSELECTION);
  }
}
