import 'package:elementa/app/data/models/settings_model.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:get/get.dart';

class AgreementController extends GetxController {
  SettingsService settingsService = Get.find();


  @override
  void onInit() async {
    super.onInit();
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {}

  void agreed() async {
    settingsService.setAgreementSigned(true);
    settingsService.saveSettings();
    if(settingsService.getSurveyVirgin()){
      Get.offAllNamed(Routes.SURVEY);
    } else {
      Get.offAllNamed(Routes.ELEMENTALOGIN);
    }
  }

}
