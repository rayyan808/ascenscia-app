import 'package:ascenscia/app/data/api/notebook_api.dart';
import 'package:get/get.dart';
import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(
      () => HomeController(), fenix: true
    );
    Get.find<NotebookAPI>();
  }
}
