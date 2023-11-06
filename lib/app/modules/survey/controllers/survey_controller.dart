import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:get/get.dart';
import 'package:flutter/foundation.dart';

import 'package:flutter/foundation.dart';

class SurveyController extends GetxController {
  SettingsService settingsService = Get.find();
  ElementaService elementaService = Get.find();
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
    elementaService.uploadString(surveyResults.toString(), "Surveys");
    debugPrint("User is no longer a survey virgin.");
    settingsService.setTutorialVirgin(false);
    settingsService.setResearchField(surveyResults[2]!);
    settingsService.saveSettings();
    Get.offAndToNamed(Routes.ELN);
  }
}
