

import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/modules/table/controllers/table_controller.dart';

extension TableSettings on TableController {

  // TODO: make ticket, discuss with Lirry & Rayyan if this should be generic or table specific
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
}