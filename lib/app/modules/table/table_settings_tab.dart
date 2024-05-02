import 'package:ascenscia/app/modules/experiment/views/components/datatable_overlay.dart';
import 'package:ascenscia/app/modules/home/views/components/settings_dropdown_tile.dart';
import 'package:ascenscia/app/modules/home/views/components/settings_group.dart';
import 'package:ascenscia/app/modules/home/views/components/settings_switch_tile.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TableSettingsTab extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _SettingsTabWithState();
  }
}

class _SettingsTabWithState extends State<TableSettingsTab> {
  var isAutoMode = false;
  var isOnlyNumbers = false;
  var isAutoSkip = false;

  @override
  Widget build(BuildContext context) => Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 0),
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
                            color: Theme.of(context).colorScheme.background,
                            blurRadius: 0.5,
                            spreadRadius: 0.5,
                            offset: Offset(1, 1))
                      ],
                      borderRadius: BorderRadius.circular(20),
                      color: Theme.of(context).colorScheme.surface,
                    ),
                    child: Column(
                      children: [
                        buildSelectMode(),
                        buildDirection(),
                        buildAutoMode(),
                        buildOnlyNumbers()
                      ],
                    ))
              ],
            ),
            SizedBox(height: 30),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: UiConstants.shadowColor,
                ),
                onPressed: () {},
                child: Text(
                  ButtonActions.back.toUpperCase(),
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
              SizedBox(
                width: 30,
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: UiConstants.redAccent,
                ),
                onPressed: () {
                  Get.dialog(DataTableOverlay());
                },
                child: Text(
                  ButtonActions.next.toUpperCase(),
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
            ])
          ],
        ),
      ));

  Widget buildSelectMode() => SettingsDropDownTile<int>(
        title: TableSettingsTitle.selectMode,
        subtitle: TableSettingsSubtitle.selectMode,
        leading: Icon(
          Icons.mode_edit,
          color: Theme.of(context).iconTheme.color,
        ),
        values: <int, String>{
          2: 'Check mode',
          3: 'Read mode',
          4: 'Filling in mode'
        },
        selected: 2,
        onChanged: (value) {},
      );

  Widget buildDirection() => SettingsDropDownTile<int>(
        title: TableSettingsTitle.direction,
        subtitle: TableSettingsSubtitle.direction,
        leading: Icon(
          Icons.directions,
          color: Theme.of(context).iconTheme.color,
        ),
        values: <int, String>{
          2: 'Top to bottom',
          3: 'Bottom to top',
          4: 'Right to left',
          5: 'Left to right',
        },
        selected: 2,
        onChanged: (value) {},
      );

  Widget buildAutoMode() {
    return SettingsSwitchTile(
      title: TableSettingsTitle.autoMode,
      subtitle: TableSettingsSubtitle.autoMode,
      leading: Icon(
        Icons.move_down,
        color: Theme.of(context).iconTheme.color,
      ),
      value: isAutoMode,
      onChanged: (bool value) {
        setState(() {
          isAutoMode = value;
        });
      },
    );
  }

  Widget buildOnlyNumbers() {
    return SettingsSwitchTile(
      title: TableSettingsTitle.onlyNumbers,
      subtitle: TableSettingsSubtitle.onlyNumbers,
      leading: Icon(
        Icons.numbers,
        color: Theme.of(context).iconTheme.color,
      ),
      value: isOnlyNumbers,
      onChanged: (bool value) async {
        setState(() {
          isOnlyNumbers = value;
        });
      },
    );
  }

  Widget buildAutoSkip() {
    return SettingsSwitchTile(
      title: TableSettingsTitle.autoSkip,
      subtitle: TableSettingsSubtitle.autoSkip,
      leading: Icon(
        Icons.skip_next,
        color: Theme.of(context).iconTheme.color,
      ),
      value: isAutoSkip,
      onChanged: (bool value) async {
        setState(() {
          isAutoSkip = value;
        });
      },
    );
  }
}
