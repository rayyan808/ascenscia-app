import 'package:ascenscia/app/app_enum.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TableController extends GetxController {
  int selectedIndex = 0;
  int currentCell = 0;
  int rowCount = 0;

  List<List<String>> table = [];
  List<int> fillingCells = [];
  List<int> staticCells = [];
  List<int> dynamicCells = [];

  List<FocusNode> focusNodes = [];
  List<TextEditingController> controllers = [];

  // Hardcoded values
  int columnCount = 8;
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
  int selectMode = 2;
  // TODO: Put in function GetSettings()
  bool isAutoSkip = false;
  bool isAutoMode = false;
  bool isOnlyNumbers = false;

  int tableDirectionIndex = 2;
  TableDirection tableDirection = TableDirection.leftToRight;

  @override
  void onInit() {
    super.onInit();
    selectedIndex = 0;
    rowCount = tableData.length ~/ columnCount;
    table = getTable();

    focusNodes =
        List.generate(table.length * table.first.length, (i) => FocusNode());
    controllers = List.generate(
        table.length * table.first.length, (i) => TextEditingController());
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    super.onClose();
    columnCount = 0;
    tableData = [];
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

  void nextCell() {
    if (tableDirection == TableDirection.leftToRight ||
        tableDirection == TableDirection.rightToLeft) {
      if (currentCell != fillingCells.last) {
        currentCell =
            fillingCells.where((cellIndex) => cellIndex > currentCell).first;

        if (fillingCells.contains(currentCell)) {
          focusNodes[currentCell].requestFocus();
        }
      }
      focusNodes[currentCell].requestFocus();
    } else if (tableDirection == TableDirection.topToBottom ||
        tableDirection == TableDirection.bottomToTop) {
      List<int> tableColumns = getTableColumns();
      int currentIndex = tableColumns.indexOf(currentCell);
      int nextCell = tableColumns[currentIndex + 1];

      if (fillingCells.contains(nextCell)) {
        currentCell = nextCell;
        focusNodes[currentCell].requestFocus();
      } else {
        print('Row/column is not available, refocusing on current cell');
        focusNodes[currentCell].requestFocus();
      }
    }
  }

  void previousCell() {
    if (tableDirection == TableDirection.leftToRight ||
        tableDirection == TableDirection.rightToLeft) {
      if (currentCell != fillingCells.first) {
        currentCell =
            fillingCells.where((cellIndex) => cellIndex < currentCell).last;
        if (fillingCells.contains(currentCell)) {
          focusNodes[currentCell].requestFocus();
        }
      }
      focusNodes[currentCell].requestFocus();
    } else if (tableDirection == TableDirection.topToBottom ||
        tableDirection == TableDirection.topToBottom) {
      List<List<int>> tableColumns = [];
      for (var i = 0; i < columnCount; i++) {
        tableColumns.add(tableData
            .asMap()
            .entries
            .toList()
            .everyNth(columnCount, i)
            .map((e) => e.key)
            .toList());
      }

      List<int> expandedTableColumns = tableColumns
          .expand((element) => element)
          .where((element) => fillingCells.contains(element))
          .toList();

      int currentIndex = expandedTableColumns.indexOf(currentCell);
      int previousCell = expandedTableColumns[currentIndex - 1];

      if (fillingCells.contains(previousCell)) {
        currentCell = previousCell;
        focusNodes[currentCell].requestFocus();
      } else {
        print('Row/column is not available, refocusing on current cell');
        focusNodes[currentCell].requestFocus();
      }
    }
  }

  void nextTuple() {
    if (tableDirection == TableDirection.leftToRight ||
        tableDirection == TableDirection.rightToLeft) {
      nextColumn();
    } else if (tableDirection == TableDirection.topToBottom ||
        tableDirection == TableDirection.bottomToTop) {
      nextRow();
    }
  }

  void previousTuple() {
    if (tableDirection == TableDirection.leftToRight ||
        tableDirection == TableDirection.rightToLeft) {
      previousColumn();
    } else if (tableDirection == TableDirection.topToBottom ||
        tableDirection == TableDirection.bottomToTop) {
      previousRow();
    }
  }

  void nextColumn() {
    var cellRow = getCurrentCellRow();

    var cellKeyTable = table[cellRow]
        .asMap()
        .entries
        .map((index) => cellRow * columnCount + index.key);

    int cellKey = cellKeyTable
        .map((cell) =>
            fillingCells.where((cellIndex) => cellIndex > currentCell).first)
        .first;

    if (cellKeyTable.contains(cellKey)) {
      currentCell = cellKey;
      focusNodes[currentCell].requestFocus();
    } else {
      // TODO: show message that this cell is not available
      print('Row/column is not available, refocusing on current cell');
      focusNodes[currentCell].requestFocus();
    }
  }

  void nextRow() {
    var nextCellRow = getCurrentCellRow() + 1;
    var currentCellColumn = getCurrentCellColumn();
    int index = nextCellRow * columnCount + currentCellColumn;

    List<int> tableEveryNth = tableData
        .asMap()
        .entries
        .toList()
        .everyNth(columnCount, index)
        .map((e) => e.key)
        .toList();

    int nextCell =
        tableEveryNth.firstWhere((element) => fillingCells.contains(element));

    if (fillingCells.contains(nextCell)) {
      currentCell = nextCell;
      focusNodes[currentCell].requestFocus();
    } else {
      // TODO: show message that this cell is not available
      print('Row/column is not available, refocusing on current cell');
      focusNodes[currentCell].requestFocus();
    }
  }

  void previousColumn() {
    var cellRow = getCurrentCellRow();

    var cellKeyTable = table[cellRow]
        .asMap()
        .entries
        .map((index) => cellRow * columnCount + index.key);

    int cellKey = cellKeyTable
        .map((cell) =>
            fillingCells.where((cellIndex) => cellIndex < currentCell).last)
        .last;

    if (cellKeyTable.contains(cellKey)) {
      currentCell = cellKey;
      focusNodes[currentCell].requestFocus();
    } else {
      // TODO: show message that this cell is not available
      print('Row/column is not available, refocusing on current cell');
      focusNodes[currentCell].requestFocus();
    }
  }

  void previousRow() {
    var nextCellRow = getCurrentCellRow() - 1;
    var currentCellColumn = getCurrentCellColumn();

    int index = nextCellRow * columnCount + currentCellColumn;

    List<int> tableEveryNthRev = tableData
        .asMap()
        .entries
        .toList()
        .everyNthReversed(columnCount, index)
        .map((e) => e.key)
        .toList();

    int nextCell = fillingCells
        .firstWhere((element) => tableEveryNthRev.contains(element));

    if (fillingCells.contains(nextCell)) {
      currentCell = nextCell;
      focusNodes[currentCell].requestFocus();
    } else {
      print('Row/column is not available, refocusing on current cell');
      focusNodes[currentCell].requestFocus();
    }
  }

  String getExampleCellValue(CellType cellType) {
    switch (cellType) {
      case CellType.fillingCell:
        return '';
      case CellType.dynamicCell:
        var dynamicCell =
            (dynamicCells.isNotEmpty) ? tableData[dynamicCells[0]] : '...';
        return '$dynamicCell, ...';
      case CellType.staticCell:
        var dynamicCell =
            (dynamicCells.isNotEmpty) ? tableData[dynamicCells[0]] : '...';
        var staticCell =
            (staticCells.isNotEmpty) ? tableData[staticCells[0]] : '...';
        return '$dynamicCell, $staticCell';
    }
  }

  String currentCellLocation() {
    int currentRow = getCurrentCellRow();
    int currentColumn = getCurrentCellColumn();

    return '${table[currentRow][0]}, ${table[0][currentColumn]}';
  }

  int getCurrentCellRow() {
    return currentCell ~/ columnCount;
  }

  int getCurrentCellColumn() {
    return currentCell % columnCount;
  }

  List<List<String>> getTable() {
    List<List<String>> tableRows = [];
    // Build the DataRow widgets
    for (int i = 0; i < rowCount; i++) {
      List<String> cells = [];
      for (int j = 0; j < columnCount; j++) {
        cells.add(tableData[i * columnCount + j]);
      }
      tableRows.add(cells);
    }

    return tableRows;
  }

  List<String> getHeaders() {
    List<String> headers = [];
    for (var i = 0; i < columnCount; i++) {
      headers.add('value');
    }
    return headers;
  }

  List<int> getTableColumns() {
    // Todo: check if I can refactor this
    List<List<int>> tableColumns = [];
    for (var i = 0; i < columnCount; i++) {
      tableColumns.add(tableData
          .asMap()
          .entries
          .toList()
          .everyNth(columnCount, i)
          .map((e) => e.key)
          .toList());
    }

    List<int> expandedTableColumns = tableColumns
        .expand((element) => element)
        .where((element) => fillingCells.contains(element))
        .toList();

    return expandedTableColumns;
  }

  void handleTap(int index, CellType cellType) {
    switch (cellType) {
      case CellType.fillingCell:
        fillingCells.contains(index)
            ? fillingCells.remove(index)
            : fillingCells.add(index);
        fillingCells.sort((a, b) => a.compareTo(b));
        break;
      case CellType.dynamicCell:
        dynamicCells.contains(index)
            ? dynamicCells.remove(index)
            : dynamicCells.add(index);
        dynamicCells.sort((a, b) => a.compareTo(b));
        break;
      case CellType.staticCell:
        staticCells.contains(index)
            ? staticCells.remove(index)
            : staticCells.add(index);
        staticCells.sort((a, b) => a.compareTo(b));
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
    // TODO: refactor switch case
    switch (cellType) {
      case CellType.fillingCell:
        for (var i = 0; i < columnCount - rowIndex; i++) {
          fillingCells.add(index + i);
        }
        fillingCells.sort((a, b) => a.compareTo(b));
        fillingCells = deduplicateList(fillingCells);
        break;
      case CellType.dynamicCell:
        for (var i = 0; i < columnCount - rowIndex; i++) {
          dynamicCells.add(index + i);
        }
        dynamicCells.sort((a, b) => a.compareTo(b));
        dynamicCells = deduplicateList(dynamicCells);
        break;
      case CellType.staticCell:
        for (var i = 0; i < columnCount - rowIndex; i++) {
          staticCells.add(index + i);
        }
        staticCells.sort((a, b) => a.compareTo(b));
        staticCells = deduplicateList(staticCells);
        break;
    }
  }

  void handleRightToLeft(int index, int rowKey, CellType cellType) {
    // TODO: refactor switch case
    switch (cellType) {
      case CellType.fillingCell:
        for (var i = index; i > index - rowKey - 1; i--) {
          fillingCells.add(i);
        }
        fillingCells.sort((a, b) => a.compareTo(b));
        fillingCells = deduplicateList(fillingCells);
        break;
      case CellType.dynamicCell:
        for (var i = index; i > index - rowKey - 1; i--) {
          dynamicCells.add(i);
        }
        dynamicCells.sort((a, b) => a.compareTo(b));
        dynamicCells = deduplicateList(dynamicCells);
        break;
      case CellType.staticCell:
        for (var i = index; i > index - rowKey - 1; i--) {
          staticCells.add(i);
        }
        staticCells.sort((a, b) => a.compareTo(b));
        staticCells = deduplicateList(staticCells);
        break;
    }
  }

  void handleBottomToTop(
      int index, List<String> iterableTable, CellType cellType) {
    // TODO: refactor switch case
    switch (cellType) {
      case CellType.fillingCell:
        fillingCells.addAll(iterableTable
            .asMap()
            .entries
            .toList()
            .everyNthReversed(columnCount, index)
            .map((e) => e.key)
            .toList());
        fillingCells.sort((a, b) => a.compareTo(b));
        fillingCells = deduplicateList(fillingCells);
        break;
      case CellType.dynamicCell:
        dynamicCells.addAll(iterableTable
            .asMap()
            .entries
            .toList()
            .everyNthReversed(columnCount, index)
            .map((e) => e.key)
            .toList());
        dynamicCells.sort((a, b) => a.compareTo(b));
        dynamicCells = deduplicateList(dynamicCells);
        break;
      case CellType.staticCell:
        staticCells.addAll(iterableTable
            .asMap()
            .entries
            .toList()
            .everyNthReversed(columnCount, index)
            .map((e) => e.key)
            .toList());
        staticCells.sort((a, b) => a.compareTo(b));
        staticCells = deduplicateList(staticCells);
        break;
    }
  }

  void handleTopToBottom(
      int index, List<String> iterableTable, CellType cellType) {
    switch (cellType) {
      case CellType.fillingCell:
        fillingCells.addAll(iterableTable
            .asMap()
            .entries
            .toList()
            .everyNth(columnCount, index)
            .map((e) => e.key)
            .toList());
        fillingCells.sort((a, b) => a.compareTo(b));
        fillingCells = deduplicateList(fillingCells);
        break;
      case CellType.dynamicCell:
        dynamicCells.addAll(iterableTable
            .asMap()
            .entries
            .toList()
            .everyNth(columnCount, index)
            .map((e) => e.key)
            .toList());
        dynamicCells.sort((a, b) => a.compareTo(b));
        dynamicCells = deduplicateList(dynamicCells);
        break;
      case CellType.staticCell:
        staticCells.addAll(iterableTable
            .asMap()
            .entries
            .toList()
            .everyNth(columnCount, index)
            .map((e) => e.key)
            .toList());
        staticCells.sort((a, b) => a.compareTo(b));
        staticCells = deduplicateList(staticCells);
        break;
    }
  }

  List<String> expandTable() {
    return table.expand((row) => row).toList();
  }

  List<int> deduplicateList(List<int> list) {
    return [...list].toSet().toList();
  }

  void setTableDirectionIndex(int tableDirection) {
    this.tableDirectionIndex = tableDirection;
    setTableDirection(tableDirection);
  }

  void setTableDirection(int tableDirection) {
    switch (tableDirection) {
      case 2:
        this.tableDirection = TableDirection.topToBottom;
      case 3:
        this.tableDirection = TableDirection.bottomToTop;
      case 4:
        this.tableDirection = TableDirection.rightToLeft;
      case 5:
        this.tableDirection = TableDirection.leftToRight;
      default:
        this.tableDirection = TableDirection.topToBottom;
    }
  }

  int getTableDirectionIndex() {
    return this.tableDirectionIndex;
  }
}

extension X<T> on List<T> {
  List<T> everyColumn(int n, int index, int length) =>
      [for (var i = index; i > length; i += n) this[i]];
  List<T> everyNth(int n, int index) =>
      [for (var i = index; i < this.length; i += n) this[i]];
  List<T> everyNthReversed(int n, int index) =>
      [for (var i = index; i >= 0; i -= n) this[i]];
}
