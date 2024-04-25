import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';
import 'package:ascenscia/app/modules/home/views/components/settings_dropdown_tile.dart';
import 'package:ascenscia/app/modules/home/views/components/settings_group.dart';
import 'package:ascenscia/app/modules/home/views/components/settings_switch_tile.dart';
import 'package:ascenscia/app/modules/table/table_controller.dart';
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
  // TableSettingsService tableSettingsService = Get.find();
  TableController controller = Get.find();
  // HomeController controller = Get.find();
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
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: UiConstants.shadowColor,
                ),
                onPressed: () {},
                child: Text(
                  "Back".toUpperCase(),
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
                onPressed: () {},
                child: Text(
                  "Next".toUpperCase(),
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
            ])
          ],
        ),
      ));

  Widget buildSelectMode() => SettingsDropDownTile<int>(
        title: 'Select mode',
        subtitle: 'Check mode, read mode, filling in mode',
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
        onChange: (value) {},
      );

  Widget buildDirection() => SettingsDropDownTile<int>(
        title: 'Direction',
        subtitle: 'Select desired direction',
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
        onChange: (value) {},
      );

  Widget buildAutoMode() {
    return SettingsSwitchTile(
      title: 'Auto mode',
      subtitle: 'Move to the next cell automatically',
      icon: Icon(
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
      title: 'Only numbers',
      subtitle: 'The cells to be filled should only contain numbers',
      icon: Icon(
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
      title: 'Auto skip',
      subtitle: 'Skip already filled in cells automatically',
      icon: Icon(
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
