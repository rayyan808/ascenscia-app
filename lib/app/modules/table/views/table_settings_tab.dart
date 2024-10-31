import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';
import 'package:ascenscia/app/modules/home/views/components/settings_dropdown_tile.dart';
import 'package:ascenscia/app/modules/home/views/components/settings_group.dart';
import 'package:ascenscia/app/modules/home/views/components/settings_screen.dart';
import 'package:ascenscia/app/modules/home/views/components/settings_simple_tile.dart';
import 'package:ascenscia/app/modules/home/views/components/settings_switch_tile.dart';
import 'package:ascenscia/app/modules/table/controllers/helpers/table_settings.dart';
import 'package:ascenscia/app/modules/table/controllers/table_controller.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/widgets/confirm_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TableSettingsTab extends StatefulWidget {
  final TableController tableController;
  final HomeController homeController;

  TableSettingsTab(
      {super.key, required this.tableController, required this.homeController});

  @override
  State<StatefulWidget> createState() {
    return _SettingsTabWithState();
  }
}

class _SettingsTabWithState extends State<TableSettingsTab>
    with RestorationMixin {
  RestorableBool isAutoMode = RestorableBool(false);
  RestorableBool isOnlyNumbers = RestorableBool(false);

  @override
  String? get restorationId => 'table_view';

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    registerForRestoration(isAutoMode, 'isAutoMode');
    registerForRestoration(isOnlyNumbers, 'isOnlyNumbers');
  }

  late TableController tableController;
  late HomeController homeController;

  @override
  void initState() {
    super.initState();
    tableController = widget.tableController;
    homeController = widget.homeController;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      body: Container(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20),
        width: double.infinity,
        height: double.infinity,
        decoration:
            BoxDecoration(color: Theme.of(context).colorScheme.background),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Container(
                  child: ListView(
                    children: [
                      SizedBox(
                        height: 5,
                      ),
                      SettingsGroup(
                        title: '',
                        children: <Widget>[
                          Container(
                              padding: EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                boxShadow: [
                                  BoxShadow(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .background,
                                      blurRadius: 0.5,
                                      spreadRadius: 0.5,
                                      offset: Offset(1, 1))
                                ],
                                borderRadius: BorderRadius.circular(20),
                                color: Theme.of(context).colorScheme.surface,
                              ),
                              child: Column(
                                children: [
                                  buildSelectTableMode(),
                                  buildTableDirection(),
                                  tableController.tableMode !=
                                          TableMode.readMode
                                      ? buildAutoMode()
                                      : Container(),
                                  tableController.tableMode ==
                                          TableMode.readMode
                                      ? buildShowRow()
                                      : Container(),
                                  tableController.tableMode ==
                                          TableMode.readMode
                                      ? buildShowColumn()
                                      : Container(),
                                  // buildOnlyNumbersSettings()
                                ],
                              ))
                        ],
                      ),
                      SizedBox(height: 200),
                    ],
                  ),
                ),
              ),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                SizedBox(
                  height: 45,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.shadow,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12))),
                    onPressed: () async {
                              var result = await showDialog<bool>(
                                context: context,
                                barrierDismissible: false,
                                builder: (context) => ConfirmDialog(
                                  title: DialogTitle.areYouSure,
                                  content: DialogMessage.exitTableMode,
                                  cancelAction: DialogActions.cancel,
                                  proceedAction: DialogActions.proceed,
                                ),
                              );

                              if (result == true) {
                                Navigator.pop(context); // CLOSE THE DRAWER
                                Navigator.pop(context); // Return to experiment
                              }
                            },
                    child: Text(
                      ButtonActions.exit.toUpperCase(),
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ),
                ),
                SizedBox(
                  width: 30,
                ),
                SizedBox(
                  height: 45,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12))),
                    onPressed: () {
                      tableController.saveSettings();
                      if (TableMode.readMode == tableController.tableMode) {
                        for (var i = 0;
                            i < tableController.tableList.length;
                            i++) {
                          tableController.guidanceCells.add(i);
                        }
                        tableController.navigateTabs(2);
                      } else {
                        tableController.guidanceCells.clear();
                        tableController.navigateTabs(1);
                      }
                      tableController.saveSettings();
                    },
                    child: Text(
                      ButtonActions.cont.toUpperCase(),
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ),
                ),
              ])
            ],
          ),
        ),
      ));

  Widget buildSelectTableModeSettings() => SettingsSimpleTile(
        title: TableSettingsTitle.selectMode,
        leading: Icon(
          Icons.mode_edit,
          color: Theme.of(context).iconTheme.color,
        ),
        child: SettingsScreen(
          title: TableSettingsTitle.selectMode,
          children: <Widget>[
            buildSelectTableMode(),
          ],
        ),
      );

  Widget buildSelectTableMode() => SettingsDropDownTile<int>(
        title: TableSettingsTitle.selectMode,
        subtitle: TableSettingsSubtitle.selectMode,
        values: <int, String>{
          2: 'Check mode',
          3: 'Read mode',
          4: 'Filling in mode'
        },
        selected: tableController.getTableModeIndex(),
        onChanged: (value) {
          setState(() {
            tableController.setTableMode(value);
          });
        },
        homeController: homeController,
      );

  Widget buildTableDirectionSettings() => SettingsSimpleTile(
        title: TableSettingsTitle.direction,
        leading: Icon(
          Icons.directions,
          color: Theme.of(context).iconTheme.color,
        ),
        child: SettingsScreen(
          title: TableSettingsSubtitle.direction,
          children: <Widget>[
            buildTableDirection(),
          ],
        ),
      );

  Widget buildTableDirection() => SettingsDropDownTile<int>(
        title: TableSettingsTitle.direction,
        subtitle: TableSettingsSubtitle.direction,
        values: <int, String>{
          2: 'Top to bottom',
          3: 'Bottom to top',
          4: 'Right to left',
          5: 'Left to right',
        },
        selected: tableController.getTableDirectionIndex(),
        onChanged: (value) {
          setState(() {
            tableController.setTableDirection(value);
          });
        },
        homeController: homeController,
      );

  Widget buildShowColumn() {
    return SettingsSwitchTile(
      title: 'Use columns',
      subtitle: 'Speak out column of selected cells',
      value: tableController.getShowColumnGuidanceCells(),
      onChanged: (bool value) async {
        setState(() {
          tableController.setShowColumnGuidanceCells(value);
        });
      },
      homeController: homeController,
    );
  }

  Widget buildShowRow() {
    return SettingsSwitchTile(
      title: 'Use rows',
      subtitle: 'Speak out row of selected cells',
      value: tableController.getShowRowGuidanceCells(),
      onChanged: (bool value) async {
        setState(() {
          tableController.setShowRowGuidanceCells(value);
        });
      },
      homeController: homeController,
    );
  }

  Widget buildAutoModeSettings() => SettingsSimpleTile(
        title: TableSettingsTitle.autoMode,
        leading: Icon(
          Icons.move_down,
          color: Theme.of(context).iconTheme.color,
        ),
        child: SettingsScreen(
          title: TableSettingsTitle.autoMode,
          children: <Widget>[
            buildAutoMode(),
          ],
        ),
      );

  Widget buildAutoMode() {
    return SettingsSwitchTile(
      title: TableSettingsTitle.autoMode,
      subtitle: TableSettingsSubtitle.autoMode,
      isThreeLine: true,
      value: tableController.getAutoMode(),
      onChanged: (bool value) {
        setState(() {
          tableController.setAutoMode(value);
        });
      },
      homeController: homeController,
    );
  }

  Widget buildOnlyNumbersSettings() => SettingsSimpleTile(
        title: TableSettingsTitle.onlyNumbers,
        leading: Icon(
          Icons.numbers,
          color: Theme.of(context).iconTheme.color,
        ),
        child: SettingsScreen(
          title: TableSettingsTitle.onlyNumbers,
          children: <Widget>[
            buildOnlyNumbers(),
          ],
        ),
      );

  Widget buildOnlyNumbers() {
    return SettingsSwitchTile(
      title: TableSettingsTitle.onlyNumbers,
      subtitle: TableSettingsSubtitle.onlyNumbers,
      isThreeLine: true,
      value: tableController.isOnlyNumbers,
      onChanged: (bool value) async {
        setState(() {
          tableController.isOnlyNumbers = value;
        });
      },
      homeController: homeController,
    );
  }
}
