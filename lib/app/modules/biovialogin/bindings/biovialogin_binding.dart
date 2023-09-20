import 'package:ascenscia/app/modules/biovialogin/controllers/biovialogin_controller.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:get/get.dart';

class BioviaLoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BioviaLoginController>(
          () => BioviaLoginController(),
    );
    Get.lazyPut<SettingsService>(
          () => SettingsService(),
    );
  }
}