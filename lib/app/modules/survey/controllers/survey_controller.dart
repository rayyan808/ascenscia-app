import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/services/ascenscia_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:get/get.dart';

class SurveyController extends GetxController {
  SettingsService settingsService = Get.find();
  AscensciaService ascensciaService = Get.find();
  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {}

  Future<void> uploadSurvey(List<String?> surveyResults) async {
    ascensciaService.uploadString(surveyResults.toString(), "Surveys");
    print("User is no longer a survey virgin.");
    settingsService.setTutorialVirgin(false);
    settingsService.setResearchField(surveyResults[2]!);
    settingsService.saveSettings();
    Get.offAndToNamed(Routes.ELN);
  }
}
