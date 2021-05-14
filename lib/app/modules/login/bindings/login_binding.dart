import 'package:elementa/app/data/api/auth_api.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:get/get.dart';
import 'package:elementa/app/modules/login/controllers/login_controller.dart';

class LoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LoginController>(
      () => LoginController(),
    );
    Get.lazyPut<AuthApi>(
      () => AuthApi(),
    );
    Get.lazyPut<SettingsService>(
      () => SettingsService(),
    );
  }
}
