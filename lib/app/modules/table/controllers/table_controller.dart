import 'package:get/get.dart';

class TableController extends GetxController {

  int selectedIndex = 0;


  void navigate(int step){
    this.selectedIndex = selectedIndex + step;
    update();
  }


  @override
  void onInit() {
    super.onInit();
    selectedIndex = 0;
  }

  @override
  void onReady() {
    super.onReady();
  }


  @override
  void onClose() {
    super.onClose();
  }

}
