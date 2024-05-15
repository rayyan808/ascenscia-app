import 'package:get/get.dart';

class TableController extends GetxController {
  int selectedIndex = 0;

  // TODO: Create setter for fillingCells, dynamicCells & staticCells
  List<int> fillingCells = [];
  List<int> dynamicCells = [];
  List<int> staticCells = [];
  int columnLength = 4;

  void setFillingCells() {}

  void setDynamicCells() {}
  
  void setStaticCells() {}

  void navigate(int step) {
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
