import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/modules/help/views/components/feedback_dialog.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/main.dart';
import 'package:get/get.dart';

class HelpController extends GetxController {
  ElementaService elementaService = getIt<ElementaService>();
  SettingsService settingsService = getIt<SettingsService>();
  var helpType = HelpType.experiment;
  var language = "";
  final count = 0.obs;
  @override
  void onInit() {
    helpType = Get.arguments as HelpType;
    language = settingsService.getVoiceInputLanguage();
    update();
    super.onInit();
  }

  @override
  void onReady() {
    super.onReady();
  }

  Future<void> getFeedback() async {
    await Get.dialog(FeedbackDialog());
    Get.back();
  }

  Future<void> uploadFeedback(String newText) async {
    elementaService.uploadString(newText, "Feedback");
  }

  @override
  void onClose() {}
  void increment() => count.value++;
}
