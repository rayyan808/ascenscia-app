import 'package:ascenscia/app/modules/table/table_controller.dart';
import 'package:get/get.dart';

class TableBinding extends Bindings {
  @override
  void dependencies() {
     Get.lazyPut<TableController>(
      () => TableController(),
    );
  }
}
