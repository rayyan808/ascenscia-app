import 'package:elementa/app/data/api/auth_api.dart';
import 'package:elementa/app/modules/elementalogin/controllers/elementa_login_controller.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:get/get.dart';

class ElementaLoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ElementaLoginController>(
      () => ElementaLoginController(),
    );
    Get.lazyPut<AuthApi>(
      () => AuthApi(),
    );
    Get.lazyPut<SettingsService>(
      () => SettingsService(),
    );
  }
}
