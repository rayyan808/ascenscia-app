import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/data/api/notebook_api.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:get/get.dart';

class LabFolderController extends GetxController {
  NotebookAPI notebookAPI = Get.find<NotebookAPI>();
  SettingsService settingsService = Get.find();
  NetworkService networkService = Get.find();
  NotificationService notificationService = Get.find();
  String username = "";
  String password = "";

  @override
  void onInit() {
    super.onInit();
  }

  void login() async {
    settingsService.setElnCredentials(
        "LabFolder", "empty", "https://labfolder.labforward.app/api/v2/");
    const rootUrl = "https://labfolder.labforward.app/api/v2/";
    var res = await notebookAPI.loadAPI("LabFolder", rootUrl, {
      "user": username.removeAllWhitespace,
      "password": password.removeAllWhitespace
    });
    if (res) {
      settingsService.setElnCredentials("LabFolder", notebookAPI.getToken(),
          "https://labfolder.labforward.app/api/v2/");
      Get.offAndToNamed(Routes.HOME);
      Get.delete<LabFolderController>();
    } else {
      notificationService.notifyClientError("Login Failed.");
      settingsService.setElnCredentials("empty", "empty", "empty");
      Get.offAndToNamed(Routes.ELN);
    }
  }
}
