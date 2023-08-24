
import 'package:elementa/app/modules/autologin/controllers/autologin_controller.dart';
import 'package:get/get.dart';


class AutoLoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AutoLoginController>(
          () => AutoLoginController(),
    );
  }
}