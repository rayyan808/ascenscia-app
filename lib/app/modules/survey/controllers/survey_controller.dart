import 'package:get/get.dart';
import 'package:sentry/sentry.dart';

class SurveyController extends GetxController {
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

  Future<void> captureSentrySnapshot(String surveyResult) async {
    Future<SentryId> sentryId = Sentry.captureMessage(surveyResult);
    sentryId.then((value) {
      print("Capturing Snapshot..");
      final feedback = SentryUserFeedback(
        eventId: value,
        comments: surveyResult,
        email: 'feedback@elementalabs.com',
        name: 'Anonymous',
      );
      print("Capturing User Feedback Form");
      Sentry.captureUserFeedback(feedback);
    });
  }
}
