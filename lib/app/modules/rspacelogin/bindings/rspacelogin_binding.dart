import 'package:elementa/app/modules/rspacelogin/controllers/rspacelogin_controller.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:get/get.dart';

class RSpaceLoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RSpaceLoginController>(
          () => RSpaceLoginController(),
    );
    Get.lazyPut<SettingsService>(
          () => SettingsService(),
    );
  }
}