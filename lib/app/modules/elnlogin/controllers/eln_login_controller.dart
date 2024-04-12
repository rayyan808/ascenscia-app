import 'package:ascenscia/app/app_api_url.dart';
import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/api/notebook_api.dart';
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

  String url = "";

  String orgName = "";
  String appid = "";

  String qrCode = "";

  @override
  void onInit() {
    super.onInit();
  }

  void login(Eln elnType) async {
    switch (elnType) {
      case Eln.elabJournal:
        loginEln(elnType.name);
      case Eln.rSpace:
        loginEln(elnType.name,
            token: token.removeAllWhitespace, params: {"token": token});
      case Eln.biovia:
        loginEln(elnType.name, params: {
          "user": username.removeAllWhitespace,
          "password": password.removeAllWhitespace
        });
      case Eln.elabFTW:
        loginEln(elnType.name, token: apiKey.removeAllWhitespace);
      case Eln.labFolder:
        loginLabFolder();
      case Eln.labOperator:
      loginEln(elnType.name);
    }
  }

  void loginEln(String eln,
      {String? token, Map<String, dynamic>? params}) async {
    if (eln == "ElabJournal") {
      final (String accessToken, String rootURL) = qrCheck();
      if (securityCheck(accessToken)) {
        token = accessToken;
        url = rootURL;
      }
    } else if (eln == "LabOperator") {
      appid = appid.removeAllWhitespace;
      orgName = orgName.removeAllWhitespace.toLowerCase();

      Map<String, String> params = LabOperatorApi.authObject;
      params['client_secret'] = LabOperatorApi.clientSecret;
      params['client_id'] = LabOperatorApi.clientID;
      params['grant_type'] = "authorization_code";
      params['redirect_uri'] = NativeConfigs.callBackSchema;
      params['scope'] = "openid+profile+offline_access";
      var requestUrl = sprintf(LabOperatorApi.oAuthLogin,
          [LabOperatorApi.clientID, NativeConfigs.callBackSchema]);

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
            var response = await networkService.post(
                LabOperatorApi.oAuthExchange,
                body: params,
                headers: {"Content-Type": "application/x-www-form-urlencoded"});

            if (response.statusCode != 200) throw "Token Invalid";
            settingsService.setElnCredentials(
                "LabOperator",
                response.data['access_token']!,
                "https://laboperator.labforward.app/");
            settingsService.setRefreshToken(response.data['refresh_token']!);
            url = "https://laboperator.labforward.app/api/v2/$orgName/";
          } catch (e) {
            loginFailed();
            print("CAUGHT EXCEPTION HERE.");
          }
          break;
        }
      }
    }

    settingsService.setElnCredentials(eln, token ?? "empty", url);
    settingsService.saveCredentials();
    AppConfig.rootUrl = url;
    try {
      var auth = await notebookAPI.loadAPI(eln, params ?? null);
      if (!auth) throw "UNAUTHORIZED";

      if (eln != "ElabFTW" && eln != "ElabJournal") {
        settingsService.setElnCredentials(eln, notebookAPI.getToken(), url);
        eln == "LabOperator"
            ? settingsService.setElementaOrganization(orgName)
            : null;
        debugPrint('TOKEN! ${notebookAPI.getToken()}');
        eln == "LabOperator" ? uriLinkStream.drain() : null;
        settingsService.saveCredentials();
      }
      loginSucceeded();
    } catch (e) {
      loginFailed(exception: e.toString());
      return;
    }
  }

  void loginLabFolder() async {
    settingsService.setElnCredentials(
        "LabFolder", "empty", "https://labfolder.labforward.app/api/v2/");
    AppConfig.rootUrl = "https://labfolder.labforward.app/api/v2/";
    var res = await notebookAPI.loadAPI("LabFolder", {
      "user": username.removeAllWhitespace,
      "password": password.removeAllWhitespace
    });
    if (res) {
      settingsService.setElnCredentials("LabFolder", notebookAPI.getToken(),
          "https://labfolder.labforward.app/api/v2/");
      loginSucceeded();
    } else {
      loginFailed();
    }
  }

  (String accessToken, String rootURL) qrCheck() {
    debugPrint("Recieved raw QR value: " + qrCode);
    int midPoint = qrCode.lastIndexOf(';');
    String rootURL = qrCode.substring(0, midPoint);
    String accessToken = qrCode.substring(midPoint + 1, qrCode.length);
    rootURL = "https://" + rootURL + "/api/v1/"; //Clean-up

    return (accessToken, rootURL);
  }

  bool securityCheck(String accessToken) {
    //primitive length check security
    int len = accessToken.length;
    if (len == 32) {
      return true;
    } else {
      //ca5ce8584e398562e1fa16a8f5a2631
      return false;
    }
  }

  void loginSucceeded() {
    notificationService.notifyClientSuccess(SnackBarMessage.loginSucceeded);
    Get.offAndToNamed(Routes.HOME);
    Get.delete<ElnLoginController>();
  }

  void loginFailed({String? exception, String? errorMessage}) {
    if (exception != null) {
      debugPrint("CAUGHT: $exception");
    }
    AppConfig.rootUrl = "";
    notificationService
        .notifyClientError(errorMessage ?? SnackBarMessage.loginFailed);
    settingsService.setElnCredentials("empty", "empty", "empty");
    settingsService.setAPI("empty");
    settingsService.saveSettings();
    Get.delete<ElnLoginController>();
    Get.offAndToNamed(Routes.ELN);
  }
}


  // void loginLabOperator() async {
  //   appid = appid.removeAllWhitespace;
  //   orgName = orgName.removeAllWhitespace.toLowerCase();

  //   Map<String, String> params = LabOperatorApi.authObject;
  //   params['client_secret'] = LabOperatorApi.clientSecret;
  //   params['client_id'] = LabOperatorApi.clientID;
  //   params['grant_type'] = "authorization_code";
  //   params['redirect_uri'] = NativeConfigs.callBackSchema;
  //   params['scope'] = "openid+profile+offline_access";
  //   var requestUrl = sprintf(LabOperatorApi.oAuthLogin,
  //       [LabOperatorApi.clientID, NativeConfigs.callBackSchema]);

  //   await launchUrl(Uri.parse(requestUrl),
  //       mode: LaunchMode.externalApplication);
  //   await for (Uri? link in uriLinkStream) {
  //     if (link != null) {
  //       print("DEEP LINK: $link");
  //       print(link.queryParameters.toString());
  //       uriLinkStream.drain();
  //       final authCode = link.queryParameters["code"]!;
  //       params['code'] = authCode;
  //       print("Sending OAUTH Exchange..");
  //       try {
  //         var response = await networkService.post(LabOperatorApi.oAuthExchange,
  //             body: params,
  //             headers: {"Content-Type": "application/x-www-form-urlencoded"});

  //         if (response.statusCode != 200) throw "Token Invalid";
  //         settingsService.setElnCredentials(
  //             "LabOperator",
  //             response.data['access_token']!,
  //             "https://laboperator.labforward.app/");
  //         settingsService.setRefreshToken(response.data['refresh_token']!);
  //       } catch (e) {
  //         loginFailed();
  //         print("CAUGHT EXCEPTION HERE.");
  //       }

  //       break;
  //     }
  //   }

  //   var res = await notebookAPI
  //       .loadAPI("LabOperator", {"settingsService": settingsService});
  //   print("Result from loadAPI: $res");
  //   if (res) {
  //     settingsService.setElnCredentials("LabOperator", notebookAPI.getToken(),
  //         "https://laboperator.labforward.app/api/v2/$orgName/");
  //     settingsService.setELNOrganization(orgName);
  //     settingsService.saveCredentials();
  //     debugPrint('TOKEN! ${notebookAPI.getToken()}');

  //     // SET NEW ROOT URL BECAUSE WE LOGGED IN SUCCESFULLY
  //     AppConfig.rootUrl = "https://laboperator.labforward.app/api/v2/$orgName/";
  //     Get.offAndToNamed(Routes.HOME);
  //     settingsService.saveCredentials();
  //     uriLinkStream.drain();
  //     Get.delete<ElnLoginController>();
  //   } else {
  //     notificationService.notifyClientError("Login Failed.");
  //     settingsService.setElnCredentials("empty", "empty", "empty");
  //     Get.offAndToNamed(Routes.ELN);
  //   }
  // }
