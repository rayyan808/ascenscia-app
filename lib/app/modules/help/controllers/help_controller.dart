import 'package:ascenscia/app/modules/help/views/components/feedback_dialog.dart';
import 'package:ascenscia/app/services/ascenscia_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:get/get.dart';

class HelpController extends GetxController {
  AscensciaService ascensciaService = Get.find<AscensciaService>();
  SettingsService settingsService = Get.find<SettingsService>();
  var language = "";
  final count = 0.obs;
  @override
  void onInit() {
    language = settingsService.getLanguage();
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
    ascensciaService.uploadString(newText, "Feedback");
  }

  @override
  void onClose() {}
  void increment() => count.value++;
}
