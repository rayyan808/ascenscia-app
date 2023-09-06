import 'package:ascenscia/app/modules/protocols/controllers/protocols_controller.dart';
import 'package:get/get.dart';

class ProtocolsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProtocolsController>(
      () => ProtocolsController(),
    );
  }
}
