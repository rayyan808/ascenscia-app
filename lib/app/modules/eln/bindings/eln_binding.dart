import 'package:get/get.dart';
import 'package:elementa/app/modules/eln/controllers/eln_controller.dart';

class ElnBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ElnController>(
      () => ElnController(),
    );
  }
}
