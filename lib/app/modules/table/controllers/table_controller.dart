import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/api/notebook_api.dart';
import 'package:ascenscia/app/data/models/table_model.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/experiment/state/experiment_state.dart';
import 'package:ascenscia/app/modules/experiment/views/components/overlay_locked_screen_table.dart';
import 'package:ascenscia/app/modules/table/controllers/helpers/table_settings.dart';
import 'package:ascenscia/app/services/activity_service.dart';
import 'package:ascenscia/app/services/flutter_ui_api_service.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/platform_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/services/table_service.dart';
import 'package:ascenscia/app/utilities/type_extensions.dart';
import 'package:ascenscia/main.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

class TableController extends ChangeNotifier {
  PlatformService platformService = getIt<PlatformService>();
  SettingsService settingsService = getIt<SettingsService>();
  TableService tableService = getIt<TableService>();
  ActivityService voiceService = getIt<ActivityService>();
  FlutterUIService flutterUIService = getIt<FlutterUIService>();
  NotebookAPI notebookAPI = getIt<NotebookAPI>();
  NotificationService notificationService = getIt<NotificationService>();
  NetworkService networkService = getIt<NetworkService>();
  late BuildContext context;
  late ExperimentController experimentController;
  late RestorableExperimentState experimentState;

  // Table
  int currentCell = 0;
  int numberOfRows = 0;
  int numberOfColumns = 0;

  TableModel? _tableModel;
  List<dynamic> tableList = [];
  List<List<dynamic>> tableMatrix = [];

  // Table assistance
  List<int> fillingCells = [];
  List<int> guidanceCells = [];
  List<int> currentGuidanceCells = [];

  // Table cells
  List<FocusNode> focusNodes = [];
  List<TextEditingController> controllers = [];

  bool autoLoadTable = false;
  bool screenLocked = false;

  // Tab related
  int selectedIndex = 0;
  String title = '';

  // Voice related
  bool _spinnerState = false;
  bool get spinnerState => _spinnerState;

  set spinnerState(bool value) {
    if (_spinnerState != value) {
      _spinnerState = value;
      notifyListeners();
    }
  }

  bool stopButton = false;
  bool speechActive = false;
  String intentFilter = "";
  String lastIntent = "";

  // Automode
  bool isPaused = false;

  // Settings related
  final box = GetStorage();
  late TableDirection tableDirection;
  late TableMode tableMode;
  int tableModeIndex = 2; // 2:'Read mode', 3:'Filling in mode'
  int tableDirectionIndex = 2;
  // Check & filling mode
  bool isAutoMode = false;
  int autoModeSilenceCycles = 3;
  int autoModeSilenceCyclesIndex = 2;
  // Read-only mode
  bool showColumnGuidanceCells = false;
  bool showRowGuidanceCells = false;
  // Not used
  bool isOnlyNumbers = false;

  // Mute table
  bool isMutedTable = false;

  // Loading screens
  LoadingState sendToElnState = LoadingState.done;
  LoadingState loadingTable = LoadingState.done;

  // Sync
  TableModelServerState tableServerState = TableModelServerState.unsent;

  TableController(
      BuildContext context,
      RestorableExperimentState experimentState,
      ExperimentController experimentController) {
    this.context = context;
    this.experimentController = experimentController;
    this.experimentState = experimentState;
    flutterUIService.latchTableController(this);
    voiceService.latchTableController(this);
    tableService.latchTableController(this);

    notifyListeners();

    tabsTitle(selectedIndex);

    loadSettings();
    if (loadTable(experimentState)) {
      selectedIndex = 0;
      focusNodes = List.generate(
          tableMatrix.length * tableMatrix.first.length, (i) => FocusNode());
      controllers = List.generate(tableMatrix.length * tableMatrix.first.length,
          (i) => TextEditingController());

      // if (!experimentState.value.selectedTableIsNormalTable) {
      //   debugPrint("AUTOLOAD TABLE");

      //   // SET DIRECTION AND MODE
      //   tableDirection = TableDirection.topToBottom;
      //   tableMode = TableMode.fillingMode;

      //   // Find all cells containing '{changeData}' using `where`
      //   List<int> foundIndices = tableList
      //       .asMap()
      //       .entries
      //       .where((entry) => entry.value.contains('{changeData}'))
      //       .map((entry) => entry.key)
      //       .toList();

      //   List<int> foundGuidanceIndices = tableList
      //       .asMap()
      //       .entries
      //       .where((entry) => !entry.value.contains('{changeData}'))
      //       .map((entry) => entry.key)
      //       .toList();

      //   if (foundIndices.isNotEmpty) {
      //     debugPrint('Filling cells specified, loading in FillingMode');

      //     // Handle all cells that have '{changeData}'
      //     foundIndices.forEach((index) {
      //       handleLongPress(index, -1, CellType.fillingCell);
      //     });

      //     // Handle guidance cells (those without '{changeData}')
      //     selectCells(CellType.guidanceCells, foundGuidanceIndices);
      //     currentCell = fillingCells[1];
      //   } else {
      //     debugPrint(
      //         'No filling cells specified, loading with all guidance cells');
      //     tableMode = TableMode.readMode;
      //     setShowColumnGuidanceCells(false);

      //     // Since no filling cells were found, all cells are guidance cells
      //     List<int> allCells =
      //         List<int>.generate(tableList.length, (index) => index);
      //     selectCells(CellType.guidanceCells, allCells);
      //   }
      //   // SET MODE
      //   navigateTabs(3);
      // }
      currentCellStatus();

      if (screenLocked) {
        WakelockPlus.enable();
        showDialog(
            context: context,
            builder: (context) => LockedScreenOverlayTable(
                  tableController: this,
                ));
      }
      notifyListeners();
    }
  }

/*  @override
  void onClose() {
    super.onClose();
    selectedIndex = 0;
    controllers.clear();
  }*/

  // Table save & load
  bool loadTable(RestorableExperimentState experimentState) {
    try {
      if (experimentState.value.selectedTableIsNormalTable) {
        _tableModel = experimentState.value.experimentModel
            .tables[experimentState.value.selectedTableIndex];
      } else {
        // TAKE THE NORMAL TABLE
        _tableModel = experimentState
            .value
            .experimentModel
            .protocols[experimentState.value.protocolIndex]
            .descriptions[experimentState.value.selectedTableIndex]
            .tableData;
      }

      tableList =
          _tableModel?.matrix.expand((element) => element).toList() ?? [];
      tableMatrix = _tableModel?.matrix ?? [];
      numberOfColumns = _tableModel?.numberOfColumns ?? 0;
      numberOfRows = _tableModel?.numberOfRows ?? 0;
      _tableModel!.changedCells = [];
      return true;
    } catch (e) {
      debugPrint("ERROR LOADING TABLE IN TABLE MODE" +
          e.toString()); // TODO MAKE A WARNING
      return false;
    }
  }

  Future<bool> syncTableWithELN() async {
    try {
      //saveTable();
      print("got out of herer");
      print(experimentState.value.experimentModel.experimentID);
      sendToElnState = LoadingState.waiting;
      notifyListeners();
      bool jobDone = await notebookAPI.sendTableToServer(
          experimentState.value.experimentModel, _tableModel!);
      print("JOB DONE");
      print(jobDone);
      if (jobDone == true) {
        tableServerState = TableModelServerState.editedSent;
        try {
          experimentState
              .value
              .protocolModel
              .descriptions[experimentState.value.selectedStep]
              .tableData!
              .serverState = tableServerState;
        } catch (e) {
          debugPrint("no table found");
        }

        return true;
      } else {
        notificationService.notifyClientError(context, 'Failed to upload');
        return false;
      }
    } catch (e) {
      notificationService.notifyClientError(context, 'Failed to upload: $e');
    } finally {
      sendToElnState = LoadingState.done;
      notifyListeners();
    }
    return true;
  }

  void exitTableMode() async {
    spinnerState = false;
    await platformService.stopTableMode();
    experimentController.changeTab(0);
  }

  void setTableModel(TableModel tableModel) {
    _tableModel = tableModel;
  }

  void saveTable() {
    print("whats going onnnn");
    var newTable = [];
    for (var controller in controllers) {
      newTable.add(controller.text);
    }
    if (_tableModel != null) {
      tableList = newTable;
      tableMatrix = getTable(tableList);
      _tableModel!.setMatrix(tableMatrix);
      try {
        experimentState
            .value
            .protocolModel
            .descriptions[experimentState.value.selectedStep]
            .tableData!
            .matrix = getTable(tableList);
        //  experimentController.//update();
        //    debugPrint('SAVED');
      } catch (e) {
        print(e);
      }
    }
    notifyListeners();
  }

  // Tabs navigation
  Future<void> navigateTabs(int step) async {
    this.selectedIndex = selectedIndex + step;
    if (selectedIndex == 3) {
      if (fillingCells.isNotEmpty) {
        print("FILLING CELLS NOT EMPTY");
        currentCell = fillingCells[0];
      } else {
        currentCell = 0;
      }
      var wakewordCancelled = await platformService.stopProtocolMode();
      debugPrint("[Table Controller] Wakeword Cancelled: $wakewordCancelled");
      await startTableMode();
      if (!experimentState.value.selectedTableIsNormalTable) {
        tableService.speakTTS("First row " + currentCellStatus().toString());
      }
    }
    tabsTitle(selectedIndex);
    notifyListeners();
  }

  Future<void> startTableMode() async {
    experimentState.value.tableModeActive = true;
    setupLanguageValues();
    await platformService
        .startTableMode("519cf9a1-6394-40ae-aa20-a3ab11009b2d");
  }

  void setupLanguageValues() {
    voiceService.invokeMethod("setVoiceInputLanguage", "en-US");
    voiceService.invokeMethod("setLanguageTTS", "en-US");
    voiceService.invokeMethod("setSSMLLanguage", "en-US");
    voiceService.invokeMethod("setSSMLSpeaker", "en-US-JennyNeural");
    voiceService.invokeMethod("setTTSSpeaker", "en-US-JennyNeural");
    settingsService.saveSettings();
  }

  void tabsTitle(int step) {
    switch (step) {
      case 0:
        title = 'Choose settings';
      case 1:
        title = 'Select Filling cells';
      case 2:
        title = 'Select Guidance cells';
      case 3:
        title = 'Table voice mode';
    }
  }

  // Table navigation
  Future<int> nextCell() async {
    return isColumnBased() ? nextColumn() : nextRow();
  }

  int previousCell() {
    return isColumnBased() ? previousColumn() : previousRow();
  }

  int nextColumn() {
    List<int> cellList = getCellListByTableMode();
    int old = cellList.indexOf(currentCell);
    int newIndex = old + 1;

    return checkIndexOfListAddition(newIndex, cellList);
  }

  int previousColumn() {
    List<int> cellList = getCellListByTableMode();
    int old = cellList.indexOf(currentCell);
    int newIndex = old - 1;

    return checkIndexOfListSubtraction(newIndex, cellList);
  }

  int nextRow() {
    List<int> tableColumns = getTableColumns(tableList);

    int currentIndex = tableColumns.indexOf(currentCell);
    int newIndex = currentIndex + 1;

    return checkIndexOfListAddition(newIndex, tableColumns);
  }

  int previousRow() {
    List<int> tableColumns = getTableColumns(tableList);
    int currentIndex = tableColumns.indexOf(currentCell);
    int newIndex = currentIndex - 1;

    return checkIndexOfListSubtraction(newIndex, tableColumns);
  }

  void setTableHasBeenChanged() {
    _tableModel!.serverState = TableModelServerState.editedNotSent;
    tableServerState = TableModelServerState.editedNotSent;
    notifyListeners();
  }

  // Skip X Cells
  int? skipXCells(int number) {
    return isColumnBased() ? skipXColumnsCells(number) : skipXRowCells(number);
  }

  int skipXRowCells(int number) {
    List<int> tableColumns = getTableColumns(tableList);
    int currentIndex = tableColumns.indexOf(currentCell);
    int newIndex = currentIndex + number;

    return checkIndexOfListAddition(newIndex, tableColumns);
  }

  int skipXColumnsCells(int number) {
    List<int> cellList = getCellListByTableMode();
    int old = cellList.indexOf(currentCell);
    int newIndex = old + number;

    return checkIndexOfListAddition(newIndex, cellList);
  }

  int checkIndexOfListAddition(int newIndex, List<dynamic> list) {
    return newIndex >= list.length ? -99 : list[newIndex];
  }

  int checkIndexOfListSubtraction(int newIndex, List<dynamic> list) {
    return newIndex < 0 ? -99 : list[newIndex];
  }

  int selectCurrentCell() {
    var cellList = getCellListByTableMode();
    return cellList.isNotEmpty ? cellList[0] : 0;
  }

  void selectCell(int selectCell) {
    (fillingCellsCheck(selectCell) || guidanceCellsCheck(selectCell))
        ? currentCell = selectCell
        : debugPrint('Row/column is not available, refocusing on current cell');
    notifyListeners();
  }

  List<int> getColumnIndices(List<dynamic> table, int columnCount, int target) {
    if (columnCount <= 0) {
      throw ArgumentError("Number of columns must be greater than zero");
    }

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

    int cellToCheck = -1;
    print("EXAMPLE");
    print(example);
    if (example != null) {
      if (TableMode.readMode != tableMode && fillingCells.isNotEmpty) {
        print("THIS SHOULD BE CELL TO CHECK");
        cellToCheck = fillingCells[0];
      } else if (TableMode.readMode == tableMode && guidanceCells.isNotEmpty) {
        print("ITS FIRING THIS ");
        cellToCheck = guidanceCells[0];
      }
    } else {
      print("THIS??");
      cellToCheck = currentCell;
    }
    List<int> columnIndices = [];
    List<int> rowIndices = [];
    if (tableMode == TableMode.readMode) {
      if (showColumnGuidanceCells) {
        columnIndices = getColumnIndices(tableList, numberOfColumns,
            cellToCheck); // Get the column indices for the selected cell
      }
      if (showRowGuidanceCells) {
        rowIndices = getRowIndices(tableList, numberOfColumns,
            cellToCheck); // Get the row indices for the selected cell
      }
    } else {
      columnIndices = getColumnIndices(tableList, numberOfColumns,
          cellToCheck); // Get the column indices for the selected cell
      rowIndices = getRowIndices(tableList, numberOfColumns,
          cellToCheck); // Get the row indices for the selected cell
    }

    var (rowCellStatus, rowGuidanceCells) = getCellStatus(rowIndices);
    var (columnCellStatus, columnGuidanceCells) = getCellStatus(columnIndices);

    currentCellStatus.addAll([...rowCellStatus, ...columnCellStatus]);
    _currentGuidanceCells.addAll([...rowGuidanceCells, ...columnGuidanceCells]);

    if (!experimentState.value.selectedTableIsNormalTable) {
      if (tableMode == TableMode.fillingMode) {
        _currentGuidanceCells.add(currentCell);
        currentCellStatus.add(tableList[currentCell]);
      }
    }

    currentGuidanceCells = _currentGuidanceCells;
    return currentCellStatus;
  }

  (List<String>, List<int>) getCellStatus(List<int> indices) {
    List<String> currentCellStatus = [];
    List<int> _currentGuidanceCells = [];

    for (int index in indices) {
      if (guidanceCells.contains(index)) {
        if (isReadMode()) {
          currentCellStatus.add(tableList[index]);
          _currentGuidanceCells.add(index);
        } else {
          if (index != currentCell) {
            currentCellStatus.add(tableList[index]);
            _currentGuidanceCells.add(index);
          }
        }
      }
    }
    return (currentCellStatus, _currentGuidanceCells);
  }

  void handleTap(int index, CellType cellType) {
    selectCells(cellType, [index]);
  }

  void handleLongPress(int index, int rowIndex, CellType cellType) {
    List<dynamic> expandedTable = expandTable();
    List<dynamic> checkCells = [];

    switch (tableDirection) {
      case TableDirection.leftToRight:
        checkCells = handleLeftToRight(rowIndex, index);
        break;
      case TableDirection.rightToLeft:
        checkCells = handleRightToLeft(rowIndex, index);
        break;
      case TableDirection.bottomToTop:
        checkCells = handleBottomToTop(expandedTable, index);
        break;
      case TableDirection.topToBottom:
        checkCells = handleTopToBottom(expandedTable, index);
        break;
    }
    selectCells(cellType, checkCells);
  }

  List<dynamic> handleLeftToRight(int rowIndex, int index) {
    var checkCells = [];
    for (var i = 0; i < numberOfColumns - rowIndex; i++) {
      checkCells.add(index + i);
    }
    return checkCells;
  }

  List<dynamic> handleRightToLeft(int rowIndex, int index) {
    var checkCells = [];
    for (var i = index; i > index - rowIndex - 1; i--) {
      checkCells.add(i);
    }
    return checkCells;
  }

  List<dynamic> handleBottomToTop(List<dynamic> expandedTable, int index) {
    var checkCells = [];
    checkCells.addAll(expandedTable
        .asMap()
        .entries
        .toList()
        .everyNthReversed(numberOfColumns, index)
        .map((e) => e.key)
        .toList());
    return checkCells;
  }

  List<dynamic> handleTopToBottom(List<dynamic> expandedTable, int index) {
    var checkCells = [];
    checkCells.addAll(expandedTable
        .asMap()
        .entries
        .toList()
        .everyNth(numberOfColumns, index)
        .map((e) => e.key)
        .toList());
    return checkCells;
  }

  void selectCells(
    CellType cellType,
    List<dynamic> checkCells,
  ) {
    // currentCellList is the list that you are currently selecting for
    var currentCellList = getCurrentCellList(cellType);
    // oppositeCellList is the list that you are NOT currently selecting for
    var oppositeCellList = getOppositeCellList(cellType);

    currentCellList.contains(checkCells[0])
        ? checkCells.forEach((element) {
            currentCellList.remove(element);
          })
        : checkCells.forEach((element) {
            if (!oppositeCellList.contains(element)) {
              currentCellList.add(element);
            }
          });

    currentCellList.sort((a, b) => a.compareTo(b));
    currentCellList = deduplicateList(currentCellList);
  }

  String getExampleCellValue(CellType cellType) {
    switch (cellType) {
      case CellType.fillingCell:
        return '';
      case CellType.guidanceCells:
        var dynamicCell =
            (guidanceCells.isNotEmpty) ? tableList[guidanceCells[0]] : '...';
        return '$dynamicCell, ...';
    }
  }

  // Editing table
  Future<bool> changeCellValue(String value) async {
    return await changeCellValueAtIndex(value, currentCell);
  }

  // Editing table at specific index
  Future<bool> changeCellValueAtIndex(String value, int cellIndex) async {
    if (value != "" && cellIndex >= 0 && cellIndex < controllers.length) {
      var useAI = settingsService.getAIMode();
      controllers[cellIndex].text =
          useAI ? await cleanInputWithAI(value) : cleanInputLocally(value);
      _tableModel!.changedCells.add(cellIndex);
      setTableHasBeenChanged();
      saveTable();
      notifyListeners();
    }
    return true;
  }

  void clearCellSelection() {
    fillingCells.clear();
    guidanceCells.clear();
  }

  // Helper functions
  bool isColumnBased() {
    return tableDirection == TableDirection.leftToRight ||
        tableDirection == TableDirection.rightToLeft;
  }

  String normalizeDecimal(String input) {
    final regex = RegExp(r'\b0(\d+)\b');
    return input.replaceAllMapped(regex, (match) {
      final digits = match.group(1)!;
      return '0.${digits}';
    });
  }

  String cleanInputLocally(String input) {
    input = normalizeDecimal(input);
    if (input.contains("microliter") ||
        input.contains("microliters") ||
        input.contains("micro liter")) {
      input = input
          .replaceAll("microliters", "μl")
          .replaceAll("microliter", "μl")
          .replaceAll("mirco liter", "μl");
    }
    if (input.contains("microgram") ||
        input.contains("micrograms") ||
        input.contains("micro gram")) {
      input = input
          .replaceAll("micrograms", "μg")
          .replaceAll("microgram", "μg")
          .replaceAll("micro gram", "μg");
    }
    if (input.contains("milliliter") || input.contains("milliliters")) {
      input =
          input.replaceAll("milliliters", "ml").replaceAll("milliliter", "ml");
    }
    if (input.contains("milligram") || input.contains("milligrams")) {
      input =
          input.replaceAll("milligrams", "mg").replaceAll("milligram", "mg");
    }
    if (input.contains("micromolar") ||
        input.contains("micro molar") ||
        input.contains("micromol") ||
        input.contains("micromole") ||
        input.contains("micro mole") ||
        input.contains("Micromoul")) {
      input = input
          .replaceAll("micro molar", "μM")
          .replaceAll("micromolar", "μM")
          .replaceAll("micromol", "μM")
          .replaceAll("micromole", "μM")
          .replaceAll("micro mole", "μM")
          .replaceAll("Micromoul", "μM");
    }
    if (input.isNotEmpty && input.endsWith('.')) {
      return input.substring(0, input.length - 1);
    }
    return input;
  }

  Future<String> cleanInputWithAI(String text) async {
    text = normalizeDecimal(text);
    String apiKey = '5e045030e418478dac73fa26712f0f5a';
    String endpoint =
        'https://azureopenaiascenscia.openai.azure.com/openai/deployments/ascenscia-gpt4o/chat/completions?api-version=2024-02-15-preview';

    final headers = {
      'Content-Type': 'application/json',
      "api-key": "$apiKey",
    };

    var prompt = {
      "messages": [
        {
          "role": "system",
          "content": [
            {
              "type": "text",
              "text":
                  '''Standardize the text by correcting misspellings, replacing variations of these terms with correct scientific abbreviations, and converting written numbers to digits:
              'micro molar' → 'μM'
              'nanoliter' → 'nL'
              'microliter' → 'μL'
              'millimolar' → 'mM'
              'milliliter' → 'mL'
              'nanomolar' → 'nM'
              'micrometer' → 'μm'
              'gram' → 'g'
              'milligram' → 'mg'
              'microgram' → 'μg'
              'nanogram' → 'ng'
              
              Clean the text I will send you.

              Ensure numbers are in numeric format and return the cleaned text. If something is wrong and you can't clean anything, return the original passed in text.'''
            }
          ]
        },
        {
          "role": "user",
          "content": [
            {"type": "text", "text": "$text"}
          ]
        }
      ],
      "temperature": 0.7,
      "top_p": 0.95,
      "max_tokens": 50
    };

    try {
      final response = await networkService.post(
        endpoint,
        headers: headers,
        body: prompt,
      );

      if (response.statusCode == 200) {
        final cleanedText = response.data['choices'][0]['message']['content'];
        if (cleanedText.isNotEmpty && cleanedText.endsWith('.')) {
          return cleanedText.substring(0, cleanedText.length - 1);
        }
        return cleanedText;
      } else {
        print('Failed to change value. Status code: ${response.statusCode}');
        return text;
      }
    } catch (e) {
      print('Error sending request: $e');
      return text;
    }
  }

  List<int> getCellListByTableMode() {
    return TableMode.readMode == tableMode ? guidanceCells : fillingCells;
  }

  List<int> getCurrentCellList(CellType cellType) {
    return cellType == CellType.fillingCell ? fillingCells : guidanceCells;
  }

  List<int> getOppositeCellList(CellType cellType) {
    return cellType == CellType.fillingCell ? guidanceCells : fillingCells;
  }

  List<dynamic> expandTable() {
    return tableMatrix.expand((row) => row).toList();
  }

  List<int> deduplicateList(List<int> list) {
    return [...list].toSet().toList();
  }

  int getCurrentCellRow() {
    return currentCell ~/ numberOfColumns;
  }

  int getCurrentCellColumn() {
    return currentCell % numberOfColumns;
  }

  bool isReadMode() {
    return tableMode == TableMode.readMode;
  }

  bool hasFillingTableEnded() {
    return fillingCells[fillingCells.length - 1] == currentCell;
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

  bool fillingCellsCheck(int nextCell) {
    return tableMode != TableMode.readMode && fillingCells.contains(nextCell);
  }

  bool guidanceCellsCheck(int nextCell) {
    return tableMode == TableMode.readMode && guidanceCells.contains(nextCell);
  }

  List<int> getRowIndices(List<dynamic> table, int columnCount, int target) {
    if (columnCount <= 0) {
      throw ArgumentError("Number of columns must be greater than zero");
    }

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

  List<List<dynamic>> getTable(List<dynamic> table) {
    List<List<dynamic>> tableRows = [];
    // Build the DataRow widgets
    for (int i = 0; i < numberOfRows; i++) {
      List<dynamic> cells = [];
      for (int j = 0; j < numberOfColumns; j++) {
        cells.add(table[i * numberOfColumns + j]);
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

  List<int> getTableColumns(List<dynamic> checkList) {
    List<List<int>> tableColumns = [];
    for (var i = 0; i < numberOfColumns; i++) {
      tableColumns.add(checkList
          .asMap()
          .entries
          .toList()
          .everyNth(numberOfColumns, i)
          .map((e) => e.key)
          .toList());
    }

    List<int> cellList = getCellListByTableMode();
    return tableColumns
        .expand((element) => element)
        .where((element) => cellList.contains(element))
        .toList();
  }

  // Voice recogniction
  void onMicTap() {
    spinnerState = true;
    notifyListeners();
    voiceService.invokeMethod("overrideWakeword", null); // Add to service
  }

  void onStopButtonTap() {
    stopButton = false;
    notifyListeners();
    voiceService.invokeMethod("stopNote", null); // Add to service
  }

  void onStopTTSTap() {
    voiceService.invokeMethod("stopTTS", null); // Add to service
    notifyListeners();
  }

  void manuallyStopIntentRecognizer() {
    spinnerState = false;
    notifyListeners();
    voiceService.invokeMethod("stopASR", null); // Add to service
  }
}
