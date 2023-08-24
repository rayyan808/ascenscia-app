import 'package:get/get.dart';
import 'package:ascenscia/app/modules/qr/controllers/qr_controller.dart';

class QRLoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<QRLoginController>(
      () => QRLoginController(),
    );
  }
}
