import 'package:elementa/app/modules/help/views/components/feedback_dialog.dart';
import 'package:elementa/app/services/elementa_service.dart';
import 'package:get/get.dart';

class HelpController extends GetxController {
  ElementaService elementaService = Get.find<ElementaService>();
  final count = 0.obs;
  @override
  void onInit() {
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
