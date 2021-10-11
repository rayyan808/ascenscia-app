import 'package:elementa/app/modules/help/views/components/feedback_dialog.dart';
import 'package:get/get.dart';
import 'package:sentry/sentry.dart';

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

  Future<void> captureSentrySnapshot(String newText) async {
    Future<SentryId> sentryId = Sentry.captureMessage(newText);
    sentryId.then((value) {
      print("Capturing Snapshot..");
      final feedback = SentryUserFeedback(
        eventId: value,
        comments: newText,
        email: 'logs@elementalabs.com',
        name: 'Anonymous', //@TODO: If user email needed, pull from ELN
      );
      print("Capturing User Feedback Form");
      Sentry.captureUserFeedback(feedback);
    });
  }

  @override
  void onClose() {}
  void increment() => count.value++;
}
