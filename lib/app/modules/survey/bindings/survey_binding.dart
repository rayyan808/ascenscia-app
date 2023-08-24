import 'package:ascenscia/app/modules/survey/controllers/survey_controller.dart';
import 'package:get/get.dart';

class SurveyBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SurveyController>(
          () => SurveyController(),
    );
  }
}