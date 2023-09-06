import 'package:ascenscia/app/modules/labfolderlogin/controllers/labfolderlogin_controller.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:get/get.dart';

class LabFolderLoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LabFolderController>(
          () => LabFolderController(),
    );
    Get.lazyPut<SettingsService>(
          () => SettingsService(),
    );
  }
}