import 'package:elementa/app/data/api/auth_api.dart';
import 'package:get/get.dart';
import 'package:elementa/app/modules/qr/controllers/qr_controller.dart';

class QRLoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<QRLoginController>(
      () => QRLoginController(),
    );
    Get.lazyPut<AuthApi>(
      () => AuthApi(),
    );
  }
}
