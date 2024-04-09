import 'package:ascenscia/app/app_api_url.dart';
import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/data/api/notebook_api.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:get/get.dart';
import 'package:flutter/foundation.dart';
import 'package:sprintf/sprintf.dart';
import 'package:uni_links/uni_links.dart';
import 'package:url_launcher/url_launcher.dart';

class SciNoteLoginController extends GetxController {
  NotebookAPI notebookAPI = Get.find<NotebookAPI>();
  SettingsService settingsService = Get.find();
  NetworkService networkService = Get.find();
  NotificationService notificationService = Get.find();
  String username = "";
  String password = "";
  String orgName = "";
  String appid = "";
  String secret = "";

  @override
  void onInit() {
    super.onInit();
  }

  void login() async {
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
          var response = await networkService.post(LabOperatorApi.oAuthExchange,
              body: params,
              headers: {"Content-Type": "application/x-www-form-urlencoded"});

          if (response.statusCode != 200) throw "Token Invalid";
          settingsService.setElnCredentials(
              "LabOperator",
              response.data['access_token']!,
              "https://laboperator.labforward.app/");
          settingsService.setRefreshToken(response.data['refresh_token']!);
          debugPrint(settingsService.getRefreshToken());
        } catch (e) {
          print("CAUGHT EXCEPTION HERE.");
        }

        break;
      }
    }
    var res = await notebookAPI
        .loadAPI("LabOperator", {"settingsService": settingsService});
    print("Result from loadAPI: $res");
    if (res) {
      settingsService.setElnCredentials("LabOperator", notebookAPI.getToken(),
          "https://laboperator.labforward.app/api/v2/$orgName/");
      settingsService.setELNOrganization(orgName);
      settingsService.saveCredentials();
      debugPrint('TOKEN! ${notebookAPI.getToken()}');

      // SET NEW ROOT URL BECAUSE WE LOGGED IN SUCCESFULLY
      AppConfig.rootUrl = "https://laboperator.labforward.app/api/v2/$orgName/";
      Get.offAndToNamed(Routes.HOME);
      settingsService.saveCredentials();
      uriLinkStream.drain();
      Get.delete<SciNoteLoginController>();
    } else {
      notificationService.notifyClientError("Login Failed.");
      settingsService.setElnCredentials("empty", "empty", "empty");
      Get.offAndToNamed(Routes.ELN);
    }
  }
}
