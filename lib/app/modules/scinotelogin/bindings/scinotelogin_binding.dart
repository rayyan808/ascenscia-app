import 'package:ascenscia/app/modules/scinotelogin/controllers/scinotelogin_controller.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:get/get.dart';

class SciNoteLoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SciNoteLoginController>(
      () => SciNoteLoginController(),
    );
    Get.lazyPut<SettingsService>(
      () => SettingsService(),
    );
  }
}
