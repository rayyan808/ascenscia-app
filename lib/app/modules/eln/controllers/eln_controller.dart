import 'package:elementa/app/data/models/settings_model.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:get/get.dart';


class ElnController extends GetxController {
  SettingsService settingsService = Get.find<SettingsService>();
  var settingsModel = Get.find<SettingsModel>();
  final count = 0.obs;

  @override
  void onInit() {
    super.onInit();
  }

  void choose() {
    print("OnInit in the ELN controller..");
    print("straight from the model yo" + settingsModel.accessToken);
    print(settingsModel.rootURL);
    if (settingsService.currentSettings.accessToken == "empty" ||
        settingsService.currentSettings.rootURL == "empty") {
      print("Invalid QR credentials [" +
          settingsService.currentSettings.accessToken +
          " | " +
          settingsService.currentSettings.rootURL +
          "], user must use QR");
    } else {
      print(
          "User credentials verified from previous session...Automatically logging in");
    }
  }



  @override
  void onReady() {
    print("OnReady in the ELN controller..");
  }

  @override
  void onClose() {}

  void increment() => count.value++;
}
