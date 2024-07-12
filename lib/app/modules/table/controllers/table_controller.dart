import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/models/table_model.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/services/activity_service.dart';
import 'package:ascenscia/app/services/flutter_ui_api_service.dart';
import 'package:ascenscia/app/services/platform_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/services/table_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class TableController extends GetxController {
  PlatformService platformService = Get.find<PlatformService>();
  SettingsService settingsService = Get.find<SettingsService>();
  TableService tableService = Get.find<TableService>();
  ExperimentController experimentController = Get.find<ExperimentController>();
  ActivityService voiceService = Get.find<ActivityService>();
  FlutterUIService flutterUIService = Get.find<FlutterUIService>();

  List<List<String>> table = [];
  List<int> fillingCells = [];
  List<int> guidanceCells = [];
  List<int> currentGuidanceCells = [];

  List<FocusNode> focusNodes = [];
  List<TextEditingController> controllers = [];

  int selectedIndex = 0;
  int? currentCell;
  int numberOfRows = 0; // Will be calculated onInit
  int numberOfColumns = 0; // Get this at onInit
  List<dynamic> tableData = [];
  TableModel? _table;
  String title = '';
  int selectedTableIndex = 0;

  // Voice related
  bool spinnerState = false;
  bool stopButton = false;
  bool speechActive = false;
  // TableSettings
  final box = GetStorage();
  late TableDirection tableDirection;
  late TableMode tableMode;

  @override
  void onInit() {
    super.onInit();
    tabsTitle(selectedIndex);
    selectedTableIndex = Get.arguments;
    loadSettings();

    if (loadTable()) {
      selectedIndex = 0;
      focusNodes =
          List.generate(table.length * table.first.length, (i) => FocusNode());
      controllers = List.generate(
          table.length * table.first.length, (i) => TextEditingController());

      currentCellStatus();
      update();
    }
  }

  @override
  void onReady() {
    super.onReady();
    flutterUIService.latchTableController(this);
    voiceService.latchTableController(this);
    tableService.latchTableController(this);
    update();
  }

  @override
  void onClose() {
    super.onClose();
    selectedIndex = 0;
    tableData = [];
    controllers.clear();
  }

  bool isReadMode() {
    return tableMode == TableMode.readMode;
  }

  int selectCurrentCell() {
    return isReadMode()
        ? guidanceCells.isNotEmpty
            ? guidanceCells[0]
            : 0
        : fillingCells.isNotEmpty
            ? fillingCells[0]
            : 0;
  }

  bool loadTable() {
    try {
      _table = experimentController.experimentModel.tables[selectedTableIndex];
      tableData = _table?.matrix ?? [];
      numberOfColumns = _table?.numberOfColumns ?? 0;
      numberOfRows = _table?.numberOfRows ?? 0;
      table = getTable();
    } catch (e) {
      print("ERROR LOADING TABLE IN TABLE MODE" +
          e.toString()); // TODO MAKE A WARNING
      return false;
    }
    return true;
  }

  void saveTable() {
    var newTable = [];
    for (var controller in controllers) {
      newTable.add(controller.text);
    }
    if (_table != null) {
      tableData = newTable;
      table = createListOfLists(newTable, numberOfColumns);
      _table!.setMatrix(newTable);
    }
  }

  List<List<String>> createListOfLists(List<dynamic> singleList, int columns) {
    if (columns <= 0) {
      throw ArgumentError("Number of columns must be greater than zero");
    }

    List<List<String>> listOfLists = [];
    int rows = (singleList.length ~/ columns);

    for (int i = 0; i < rows; i++) {
      List<String> row = [];
      for (int j = 0; j < columns; j++) {
        int index = i * columns + j;
        if (index < singleList.length) {
          row.add(singleList[index]);
        }
      }
      listOfLists.add(row);
    }
    return listOfLists;
  }

  @override
  void onReady() {
    super.onReady();
    flutterUIService.latchTableController(this);
    voiceService.latchTableController(this);
    update();
  }

  @override
  void onClose() {
    super.onClose();
    selectedIndex = 0;
    tableData = [];
    controllers.clear();
  }

  void navigateTabs(int step) async {
    this.selectedIndex = selectedIndex + step;
    if (selectedIndex == 3) {
      var wakewordCancelled = await platformService.cancelWakeword();
      print("[Table Controller] Wakeword Cancelled: $wakewordCancelled");
      platformService.startTableMode(settingsService.getLanguage(),
          "519cf9a1-6394-40ae-aa20-a3ab11009b2d");
    }

    tabsTitle(selectedIndex);

    update();
  }

  void tabsTitle(int step) {
    switch (step) {
      case 0:
        title = 'Settings Table';
      case 1:
        title = 'Filling cells';
      case 2:
        title = 'Guidance cells';
      case 3:
        title = 'Live table';
    }
  }

  void clearCellSelection() {
    fillingCells.clear();
    guidanceCells.clear();
  }

  // LiveTable
  void nextCell() {
    if (tableDirection == TableDirection.leftToRight ||
        tableDirection == TableDirection.rightToLeft) {
      nextColumn();
    } else if (tableDirection == TableDirection.topToBottom ||
        tableDirection == TableDirection.bottomToTop) {
      nextRow();
    }
  }

  void previousCell() {
    if (currentCell != null) {
      if (tableDirection == TableDirection.leftToRight ||
          tableDirection == TableDirection.rightToLeft) {
        previousColumn();
      } else if (tableDirection == TableDirection.topToBottom ||
          tableDirection == TableDirection.topToBottom) {
        previousRow();
      }
    }
  }

  void nextColumn() {
    if (currentCell != null) {
      int nextCell = TableMode.readMode == tableMode
          ? guidanceCells.where((cellIndex) => cellIndex > currentCell!).first
          : fillingCells.where((cellIndex) => cellIndex > currentCell!).first;
      selectCell(nextCell);
    }
  }

  void previousColumn() {
    if (currentCell != null) {
      int previousCell = TableMode.readMode == tableMode
          ? guidanceCells.where((cellIndex) => cellIndex < currentCell!).last
          : fillingCells.where((cellIndex) => cellIndex < currentCell!).last;
      selectCell(previousCell);
    }
  }

  void nextRow() {
    List<int> tableColumns = getTableColumns();
    int currentIndex = tableColumns.indexOf(currentCell!);
    int nextCell = tableColumns[currentIndex + 1];
    selectCell(nextCell);
  }

  void previousRow() {
    List<int> tableColumns = getTableColumns();
    int currentIndex = tableColumns.indexOf(currentCell!);
    int previousColumn = tableColumns[currentIndex - 1];
    selectCell(previousColumn);
  }

  void selectCell(int nextCell) {
    if (tableMode != TableMode.readMode && fillingCells.contains(nextCell)) {
      currentCell = nextCell;
    } else if (tableMode == TableMode.readMode &&
        guidanceCells.contains(nextCell)) {
      currentCell = nextCell;
    } else {
      print('Row/column is not available, refocusing on current cell');
    }
    focusNodes[currentCell!].requestFocus();
    update();
  }

  List<int> getRowIndices(List<dynamic> table, int columnCount, int target) {
    for (int index = 0; index < table.length; index++) {
      if (index == target) {
        int row = index ~/ columnCount;
        int startIndex = row * columnCount;
        int endIndex = startIndex + columnCount;
        List<int> rowIndices = [];
        for (int i = startIndex; i < endIndex; i++) {
          rowIndices.add(i);
        }
        return rowIndices;
      }
    }
    return []; // Return an empty list if the value is not found
  }

  List<int> getColumnIndices(List<dynamic> table, int columnCount, int target) {
    for (int index = 0; index < table.length; index++) {
      if (index == target) {
        int column = index % columnCount;
        List<int> columnIndices = [];
        for (int i = column; i < table.length; i += columnCount) {
          columnIndices.add(i);
        }
        return columnIndices;
      }
    }
    return []; // Return an empty list if the value is not found
  }

  List<String> currentCellStatus([bool? example]) {
    List<String> currentCellStatus = [];
    List<int> _currentGuidanceCells = [];
    int? cellToCheck = -1;
    if (example != null) {
      if (TableMode.readMode != tableMode && fillingCells.isNotEmpty) {
        cellToCheck = fillingCells[0];
      } else if (TableMode.readMode == tableMode && guidanceCells.isNotEmpty) {
        cellToCheck = guidanceCells[0];
      }
    } else {
      cellToCheck = currentCell;
    }

    if (cellToCheck != null) {
      var rowIndices = getRowIndices(tableData, numberOfColumns,
          cellToCheck); // Get the row indices for the selected cell
      var columnIndices = getColumnIndices(tableData, numberOfColumns,
          cellToCheck); // Get the column indices for the selected cell

      for (int index in rowIndices) {
        if (guidanceCells.contains(index)) {
          if (index != currentCell) {
            currentCellStatus.add(tableData[index]);
            _currentGuidanceCells.add(index);
          }
        }
      }

      for (int index in columnIndices) {
        if (guidanceCells.contains(index)) {
          if (index != currentCell) {
            currentCellStatus.add(tableData[index]);
            _currentGuidanceCells.add(index);
          }
        }
      }
    }
    currentGuidanceCells = _currentGuidanceCells;
    return currentCellStatus;
  }

  String removeTrailingPeriod(String input) {
    if (input.isNotEmpty && input.endsWith('.')) {
      return input.substring(0, input.length - 1);
    }
    return input;
  }

  void changeCellValue(String value) {
    if (currentCell != null) {
      controllers[currentCell!].text = removeTrailingPeriod(value);
    }
    update();
  }

  void handleTap(int index, CellType cellType) {
    List<dynamic> checkCells = [];
    checkCells.add(index);

    switch (cellType) {
      case CellType.fillingCell:
        selectFillingCells(checkCells);
        break;
      case CellType.guidanceCells:
        selectGuidanceCells(checkCells);
        break;
    }
  }

  void handleLongPress(int index, int rowIndex, CellType cellType) {
    List<String> expandedTable = expandTable();
    switch (tableDirection) {
      case TableDirection.leftToRight:
        handleLeftToRight(index, rowIndex, cellType);
        break;
      case TableDirection.rightToLeft:
        handleRightToLeft(index, rowIndex, cellType);
        break;
      case TableDirection.bottomToTop:
        handleBottomToTop(index, expandedTable, cellType);
        break;
      case TableDirection.topToBottom:
        handleTopToBottom(index, expandedTable, cellType);
        break;
    }
  }

  void handleLeftToRight(int index, int rowIndex, CellType cellType) {
    List<dynamic> checkCells = [];
    switch (cellType) {
      case CellType.fillingCell:
        for (var i = 0; i < numberOfColumns - rowIndex; i++) {
          checkCells.add(index + i);
        }

        selectFillingCells(checkCells);
        break;
      case CellType.guidanceCells:
        for (var i = 0; i < numberOfColumns - rowIndex; i++) {
          checkCells.add(index + i);
        }

        selectGuidanceCells(checkCells);
        break;
    }
  }

  void handleRightToLeft(int index, int rowKey, CellType cellType) {
    List<dynamic> checkCells = [];

    switch (cellType) {
      case CellType.fillingCell:
        for (var i = index; i > index - rowKey - 1; i--) {
          checkCells.add(i);
        }

        selectFillingCells(checkCells);
        break;
      case CellType.guidanceCells:
        for (var i = index; i > index - rowKey - 1; i--) {
          checkCells.add(i);
        }

        selectGuidanceCells(checkCells);
        break;
    }
  }

  void handleBottomToTop(
      int index, List<String> iterableTable, CellType cellType) {
    List<dynamic> checkCells = [];
    switch (cellType) {
      case CellType.fillingCell:
        checkCells.addAll(iterableTable
            .asMap()
            .entries
            .toList()
            .everyNthReversed(numberOfColumns, index)
            .map((e) => e.key)
            .toList());

        selectFillingCells(checkCells);
        break;
      case CellType.guidanceCells:
        checkCells.addAll(iterableTable
            .asMap()
            .entries
            .toList()
            .everyNthReversed(numberOfColumns, index)
            .map((e) => e.key)
            .toList());

        selectGuidanceCells(checkCells);
        break;
    }
  }

  void handleTopToBottom(
      int index, List<String> iterableTable, CellType cellType) {
    List<dynamic> checkCells = [];

    switch (cellType) {
      case CellType.fillingCell:
        checkCells.addAll(iterableTable
            .asMap()
            .entries
            .toList()
            .everyNth(numberOfColumns, index)
            .map((e) => e.key)
            .toList());

        selectFillingCells(checkCells);
        break;
      case CellType.guidanceCells:
        checkCells.addAll(iterableTable
            .asMap()
            .entries
            .toList()
            .everyNth(numberOfColumns, index)
            .map((e) => e.key)
            .toList());

        selectGuidanceCells(checkCells);
        break;
    }
  }

  void selectFillingCells(List<dynamic> checkCells) {
    fillingCells.contains(checkCells[0])
        ? checkCells.forEach((element) {
            fillingCells.remove(element);
          })
        : checkCells.forEach((element) {
            if (!guidanceCells.contains(element)) {
              fillingCells.add(element);
            }
          });

    fillingCells.sort((a, b) => a.compareTo(b));
    fillingCells = deduplicateList(fillingCells);
  }

  void selectGuidanceCells(List<dynamic> checkCells) {
    guidanceCells.contains(checkCells[0])
        ? checkCells.forEach((element) {
            guidanceCells.remove(element);
          })
        : checkCells.forEach((element) {
            if (!fillingCells.contains(element)) {
              guidanceCells.add(element);
            }
          });

    guidanceCells.sort((a, b) => a.compareTo(b));
    guidanceCells = deduplicateList(guidanceCells);
  }

  String getExampleCellValue(CellType cellType) {
    switch (cellType) {
      case CellType.fillingCell:
        return '';
      case CellType.guidanceCells:
        var dynamicCell =
            (guidanceCells.isNotEmpty) ? tableData[guidanceCells[0]] : '...';
        return '$dynamicCell, ...';
    }
  }

  // Generic functions
  List<String> expandTable() {
    return table.expand((row) => row).toList();
  }

  List<int> deduplicateList(List<int> list) {
    return [...list].toSet().toList();
  }

  int getCurrentCellRow() {
    if (currentCell != null) {
      return currentCell! ~/ numberOfColumns;
    } else {
      // TODO: rewrite to null, refactor this
      return 0;
    }
  }

  int getCurrentCellColumn() {
    if (currentCell != null) {
      return currentCell! % numberOfColumns;
    } else {
      // TODO: rewrite to null, refactor this
      return 0;
    }
  }

  List<List<String>> getTable() {
    List<List<String>> tableRows = [];
    // Build the DataRow widgets
    for (int i = 0; i < numberOfRows; i++) {
      List<String> cells = [];
      for (int j = 0; j < numberOfColumns; j++) {
        cells.add(tableData[i * numberOfColumns + j]);
      }
      tableRows.add(cells);
    }

    return tableRows;
  }

  List<String> getHeaders() {
    List<String> headers = [];
    for (var i = 0; i < numberOfColumns; i++) {
      headers.add('value');
    }
    return headers;
  }

  List<int> getTableColumns() {
    List<List<int>> tableColumns = [];
    for (var i = 0; i < numberOfColumns; i++) {
      tableColumns.add(tableData
          .asMap()
          .entries
          .toList()
          .everyNth(numberOfColumns, i)
          .map((e) => e.key)
          .toList());
    }

    List<int> expandedTableColumns;
    if (TableMode.readMode != tableMode) {
      expandedTableColumns = tableColumns
          .expand((element) => element)
          .where((element) => fillingCells.contains(element))
          .toList();
    } else {
      expandedTableColumns = tableColumns
          .expand((element) => element)
          .where((element) => guidanceCells.contains(element))
          .toList();
    }

    return expandedTableColumns;
  }

  bool hasFillingTableEnded() {
    return fillingCells[fillingCells.length - 1] == currentCell;
  }

  // Settings
  // TODO: Move this to SettingsService
  int tableModeIndex = 2;
  int tableDirectionIndex = 2;

  bool isAutoSkip = false;
  bool isAutoMode = false;
  bool isOnlyNumbers = false;

  void setTableMode(int tableModeIndex) {
    box.write('tableModeIndex', tableModeIndex);

    switch (tableModeIndex) {
      case 2:
        this.tableModeIndex = 2;
        this.tableMode = TableMode.checkMode;
        break;
      case 3:
        this.tableModeIndex = 3;
        this.tableMode = TableMode.readMode;
        setAutoMode(false);
        setAutoSkip(false);
        break;
      case 4:
        this.tableModeIndex = 4;
        this.tableMode = TableMode.fillingMode;
        break;
      default:
        this.tableModeIndex = 2;
        this.tableMode = TableMode.checkMode;
    }
    update();
  }

  int getTableModeIndex() {
    return this.tableModeIndex;
  }

  void setTableDirection(int tableDirectionIndex) {
    box.write('tableDirectionIndex', tableDirectionIndex);

    switch (tableDirectionIndex) {
      case 2:
        this.tableDirectionIndex = 2;
        this.tableDirection = TableDirection.topToBottom;
      case 3:
        this.tableDirectionIndex = 3;
        this.tableDirection = TableDirection.bottomToTop;
      case 4:
        this.tableDirectionIndex = 4;
        this.tableDirection = TableDirection.rightToLeft;
      case 5:
        this.tableDirectionIndex = 5;
        this.tableDirection = TableDirection.leftToRight;
    }
  }

  int getTableDirectionIndex() {
    return this.tableDirectionIndex;
  }

  void setAutoSkip(bool autoSkip) {
    this.isAutoSkip = autoSkip;
    box.write('autoSkip', autoSkip);
  }

  bool getAutoSkip() {
    return this.isAutoSkip;
  }

  void setAutoMode(bool autoMode) {
    this.isAutoMode = autoMode;
    box.write('autoMode', autoMode);
  }

  bool getAutoMode() {
    return this.isAutoMode;
  }

  void setOnlyNumbers(bool onlyNumbers) {
    this.isOnlyNumbers = onlyNumbers;
  }

  bool getOnlyNumbers() {
    return this.isOnlyNumbers;
  }

  void loadSettings() {
    tableModeIndex = box.read('tableModeIndex');
    setTableMode(tableModeIndex);
    tableDirectionIndex = box.read('tableDirectionIndex');
    setTableDirection(tableDirectionIndex);
    isAutoSkip = box.read('autoSkip');
    setAutoSkip(isAutoSkip);
    isAutoMode = box.read('autoMode');
    setAutoMode(isAutoMode);
  }

  Future<void> saveSettings() async {
    box.write('tableModeIndex', this.tableModeIndex);
    box.write('tableDirectionIndex', this.tableDirectionIndex);
    box.write('autoSkip', this.isAutoSkip);
    box.write('autoMode', this.isAutoMode);
  }

  // Voice recogniction
  void onMicTap() {
    spinnerState = true;
    update();
    voiceService.invokeMethod("overrideWakeword", null); // Add to service
  }

  void onStopButtonTap() {
    stopButton = false;
    update();
    voiceService.invokeMethod("stopNote", null); // Add to service
  }

  void onStopTTSTap() {
    voiceService.invokeMethod("stopTTS", null); // Add to service
    update();
  }

  void manuallyStopIntentRecognizer() {
    spinnerState = false;
    update();
    voiceService.invokeMethod("stopASR", null); // Add to service
  }
}

// TODO: Move to extensions.dart
extension X<T> on List<T> {
  List<T> everyNth(int n, int index) =>
      [for (var i = index; i < this.length; i += n) this[i]];
  List<T> everyNthReversed(int n, int index) =>
      [for (var i = index; i >= 0; i -= n) this[i]];
}
