import 'package:elementa/app/services/settings_service.dart';
import 'package:get/get.dart';
import 'package:sentry/sentry.dart';

class SurveyController extends GetxController {
  SettingsService settingsService = Get.find<SettingsService>();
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
    }).whenComplete(() => {
          print("User is no longer a survey virgin."),
          settingsService.currentSettings.surveyVirgin = false,
          settingsService.saveSettings()
        });
  }
}
