import 'package:ascenscia/app/modules/table/table_controller.dart';
import 'package:ascenscia/app/modules/table/table_settings_tab.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/widgets/main_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TableView extends StatefulWidget {
  const TableView({super.key});

  @override
  State<TableView> createState() => _TableViewState();
}

class _TableViewState extends State<TableView> {
   final TableController controller =
      Get.find<TableController>();

      
  @override
  Widget build(BuildContext context) {
    return GetBuilder<TableController>(
      builder: (controller) => SafeArea(
          top: false,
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
                  children: [
                    Container(
                      height: 120,
                      child: DrawerHeader(
                        child: Column(
                          children: [
                            Spacer(),
                            ListTile(
                              leading: Icon(Icons.exit_to_app),
                              iconColor:
                                  Theme.of(context).colorScheme.secondary,
                              title: Text('Exit',
                                  style: Theme.of(context)
                                      .textTheme
                                      .displaySmall!
                                      .copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .secondary)),
                              onTap: () {
                                Get.back(); // Close the drawer
                                Get.offAndToNamed(Routes.HOME);
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            body: TableSettingsTab(),
          )),
    );
  }
}
