import 'package:ascenscia/app/modules/ascenscialogin/controllers/ascenscia_login_controller.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:get/get.dart';

class AscensciaLoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AscensciaLoginController>(
      () => AscensciaLoginController(),
    );
    Get.lazyPut<SettingsService>(
      () => SettingsService(),
    );
  }
}
