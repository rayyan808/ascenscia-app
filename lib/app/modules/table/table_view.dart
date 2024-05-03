import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/modules/table/table_settings_tab.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/widgets/main_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TableView extends StatefulWidget {
  const TableView({super.key});

  @override
  State<TableView> createState() => _TableViewState();
}

class _TableViewState extends State<TableView> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: false,
      child: Scaffold(
        appBar: MainAppBAar(
          title: Text(
            'Tables',
            style: Theme.of(context).textTheme.displayLarge,
          ),
          leading: Builder(
              builder: (context) => Center(
                  child: IconButton(
                      icon: new Icon(Icons.menu),
                      color: Theme.of(context).colorScheme.secondary,
                      onPressed: () => Scaffold.of(context).openDrawer()))),
          actions: [],
        ),
        drawer: Drawer(
          backgroundColor: Theme.of(context).colorScheme.surface,
          width: 230,
          child: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  child: DrawerHeader(
                    child: Column(
                      children: [],
                    ),
                  ),
                ),
                Divider(),
                ListTile(
                  leading: Icon(Icons.help),
                  iconColor: Theme.of(context).colorScheme.secondary,
                  title: Text('Help',
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                            color: Theme.of(context).colorScheme.secondary,
                          )),
                  onTap: () {
                    Get.toNamed(Routes.HELP, arguments: HelpType.table);
                  },
                ),
                ListTile(
                  leading: Icon(Icons.exit_to_app),
                  iconColor: Theme.of(context).colorScheme.secondary,
                  title: Text(ButtonActions.exit,
                      style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          color: Theme.of(context).colorScheme.secondary)),
                  onTap: () {
                    Get.back(); // Close the drawer
                    Navigator.of(context).pop();
                  },
                ),
                Divider(),
              ],
            ),
          ),
        ),
        body: TableSettingsTab(),
      ),
    );
  }
}
