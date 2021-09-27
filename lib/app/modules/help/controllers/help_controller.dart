
import 'package:elementa/app/modules/help/views/components/feedback_dialog.dart';
import 'package:get/get.dart';

class HelpController extends GetxController {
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


  @override
  void onClose() {}
  void increment() => count.value++;
}
