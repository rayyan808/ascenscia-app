import 'package:elementa/app/data/api/experiment_api.dart';
import 'package:get/get.dart';
import 'package:elementa/app/modules/home/controllers/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(
      () => HomeController(),
    );
    Get.lazyPut<ExperimentAPI>(
      () => ExperimentAPI(),
    );
  }
}
