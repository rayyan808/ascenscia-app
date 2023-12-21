import 'package:ascenscia/app/modules/elabftwlogin/controllers/elabftwlogin_controller.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:get/get.dart';

class ElabFTWLoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ElabFTWLoginController>(
          () => ElabFTWLoginController(),
    );
    Get.lazyPut<SettingsService>(
          () => SettingsService(),
    );
  }
}