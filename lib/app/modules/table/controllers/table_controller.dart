import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/modules/table/views/dynamic_cells_datatable.dart';
import 'package:get/get.dart';

class TableController extends GetxController {
  int selectedIndex = 0;

  List<int> fillingCells = [];
  List<int> staticCells = [];
  List<int> dynamicCells = [];

  // Hardcoded values
  int columnLength = 4;
  List<String> tableData = [
    "Dynamic",
    "PH",
    "Height",
    "Weight",
    "Sample 1",
    "4",
    "8",
    "2",
    "Sample 2",
    "3",
    "8",
    "5",
    "Sample 3",
    "3",
    "8",
    "5",
    "Sample 4",
    "3",
    "8",
    "5",
  ];

  // Settings
  // TODO: Make settings work based on SettingsTab
  int selectMode = 2;
  int buildDirectionIndex = 2;
  bool isAutoSkip = false;
  bool isAutoMode = false;
  bool isOnlyNumbers = false;

  // TODO: Make this work based on the buildDirectionIndex
  TableDirection buildDirection = TableDirection.leftToRight;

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

  void navigate(int step) {
    this.selectedIndex = selectedIndex + step;
    update();
  }

  void clearAllLists() {
    fillingCells.clear();
    staticCells.clear();
    dynamicCells.clear();
  }

  void handleTap(int index, CellType cellType) {
    List<int> list = getListType(cellType);
    list.contains(index) ? list.remove(index) : list.add(index);
  }

  void handleLongPress(int index, int rowIndex, CellType cellType,
      {List<String>? expandedTable}) {
    List<int> list = getListType(cellType);
    switch (buildDirection) {
      case TableDirection.leftToRight:
        handleLeftToRight(index, rowIndex, list);
        break;
      case TableDirection.rightToLeft:
        handleRightToLeft(index, rowIndex, list);
        break;
      case TableDirection.bottomToTop:
        handleBottomToTop(index, expandedTable!, list);
        break;
      case TableDirection.topToBottom:
        handleTopToBottom(index, expandedTable!, list);
        break;
    }
  }

  List<int> getListType(CellType cellType) {
    switch (cellType) {
      case CellType.fillingCell:
        return fillingCells;

      case CellType.dynamicCell:
        return dynamicCells;
      case CellType.staticCell:
        return staticCells;
    }
  }

  void handleLeftToRight(int index, int rowIndex, List<int> list) {
    for (var i = 0; i < columnLength - rowIndex; i++) {
      list.add(index + i);
    }
    list.toSet().toList();
  }

  void handleRightToLeft(int index, int rowKey, List<int> list) {
    for (var i = index; i > index - rowKey - 1; i--) {
      list.add(i);
    }

    list.toSet().toList();
  }

  void handleBottomToTop(
      int index, List<String> iterableTable, List<int> list) {
    list.addAll(iterableTable
        .asMap()
        .entries
        .toList()
        .everyNthReversed(columnLength, index)
        .map((e) => e.key)
        // toSet is used to filter out duplicates
        .toSet()
        .toList());
  }

  void handleTopToBottom(
      int index, List<String> iterableTable, List<int> list) {
    list.addAll(iterableTable
        .asMap()
        .entries
        .toList()
        .everyNth(columnLength, index)
        .map((e) => e.key)
        // toSet is used to filter out duplicates
        .toSet()
        .toList());
  }
}

enum CellType {
  fillingCell,
  dynamicCell,
  staticCell;
}
