import 'package:ascenscia/app/modules/laboperatorlogin/controllers/laboperatorlogin_controller.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:get/get.dart';

class LabOperatorLoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LabOperatorController>(
      () => LabOperatorController(),
    );
    Get.lazyPut<SettingsService>(
      () => SettingsService(),
    );
  }
}
