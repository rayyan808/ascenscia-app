import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/modules/table/controllers/table_controller.dart';
import 'package:ascenscia/app/services/table_service.dart';

extension TableSettings on TableController {
  void setTableMode(int tableModeIndex) {
    box.write('tableModeIndex', tableModeIndex);
    switch (tableModeIndex) {
      case 2:
        this.tableModeIndex = 2;
        this.tableMode = TableMode.fillingMode;
        break;
      case 3:
        this.tableModeIndex = 3;
        this.tableMode = TableMode.readMode;
        setAutoMode(false);
        setShowRowGuidanceCells(true);
        setShowColumnGuidanceCells(false);
        break;
      default:
        this.tableModeIndex = 2;
        this.tableMode = TableMode.fillingMode;
    }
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

  int getSilenceCycles(){
    return this.autoModeSilenceCyclesIndex;
  }

  void setSilenceCycles(int index){

    box.write('autoModeSilenceCyclesIndex', index);
    switch (index) {
      case 2:
       this.autoModeSilenceCyclesIndex = 2;
       this.autoModeSilenceCycles = 3; // 1 minute
      case 3:
      this.autoModeSilenceCyclesIndex = 3;
       this.autoModeSilenceCycles = 5; // 1 minute 30 seconds
      case 4:
      this.autoModeSilenceCyclesIndex = 4;
       this.autoModeSilenceCycles = 7; // 2 minutes
      case 5:
      this.autoModeSilenceCyclesIndex = 5;
      this.autoModeSilenceCycles = 12; // 3 minutes
    }
     TableService.activityChannel.invokeMethod("setEmptyVoiceInputCounter", this.autoModeSilenceCycles);
  }

  void setAutoMode(bool autoMode) {
    this.isAutoMode = autoMode;
    box.write('autoMode', autoMode);
  }

  bool getAutoMode() {
    return this.isAutoMode;
  }

  bool getMutedTable(){
    return this.isMutedTable;
  }

  void setOnlyNumbers(bool onlyNumbers) {
    this.isOnlyNumbers = onlyNumbers;
  }

  bool getOnlyNumbers() {
    return this.isOnlyNumbers;
  }

  void setShowRowGuidanceCells(bool showRow) {
    this.showRowGuidanceCells = showRow;
    box.write('showRow', showRow);
  }

  bool getShowRowGuidanceCells() {
    return this.showRowGuidanceCells;
  }

  void setShowColumnGuidanceCells(bool showColumn) {
    this.showColumnGuidanceCells = showColumn;
    box.write('showColumn', showColumn);
  }

  void setMutedTable(bool mutedTable) {
    this.isMutedTable = mutedTable;
    box.write('mutedTable', mutedTable);
  }

  bool getShowColumnGuidanceCells() {
    return this.showColumnGuidanceCells;
  }

  void loadSettings() {
    tableModeIndex = box.read('tableModeIndex') ?? 2;
    setTableMode(tableModeIndex);
    tableDirectionIndex = box.read('tableDirectionIndex') ?? 2;
    setTableDirection(tableDirectionIndex);
    isAutoMode = box.read('autoMode') ?? false;
    setAutoMode(isAutoMode);
    showColumnGuidanceCells = box.read('showColumn') ?? false;
    setShowColumnGuidanceCells(showColumnGuidanceCells);
    showRowGuidanceCells = box.read('showRow') ?? false;
    setShowColumnGuidanceCells(showRowGuidanceCells);
    isMutedTable = box.read('mutedTable') ?? false;
    setMutedTable(isMutedTable);
    autoModeSilenceCyclesIndex = box.read('autoModeSilenceCyclesIndex') ?? 2;
    setSilenceCycles(autoModeSilenceCyclesIndex);
  }

  Future<void> saveSettings() async {
    box.write('tableModeIndex', this.tableModeIndex);
    box.write('tableDirectionIndex', this.tableDirectionIndex);
    box.write('autoMode', this.isAutoMode);
  }
}
