import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/modules/table/controllers/table_controller.dart';
import 'package:ascenscia/app/modules/table/views/selection_datatable.dart';
import 'package:ascenscia/app/modules/table/views/datatable_tab.dart';
import 'package:ascenscia/app/modules/table/views/live_datatable.dart';
import 'package:ascenscia/app/modules/table/views/table_settings_tab.dart';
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

TableController tableController = Get.find<TableController>();

class _TableViewState extends State<TableView> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<TableController>(builder: (tableController) {
      return SafeArea(
        top: false,
        bottom: false,
        child: Scaffold(
            appBar: MainAppBAar(
              title: Text(
                'Table Mode',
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
                    ListTile(
                      leading: Icon(Icons.skip_next),
                      iconColor: Theme.of(context).colorScheme.secondary,
                      title: Text('Next cell',
                          style: Theme.of(context)
                              .textTheme
                              .displaySmall!
                              .copyWith(
                                color: Theme.of(context).colorScheme.secondary,
                              )),
                      onTap: () {
                        setState(() {
                          tableController.nextCell();
                        });
                      },
                    ),
                    ListTile(
                      leading: Icon(Icons.skip_previous),
                      iconColor: Theme.of(context).colorScheme.secondary,
                      title: Text('previous cell',
                          style: Theme.of(context)
                              .textTheme
                              .displaySmall!
                              .copyWith(
                                color: Theme.of(context).colorScheme.secondary,
                              )),
                      onTap: () {
                        setState(() {
                          tableController.previousCell();
                        });
                      },
                    ),
                    ListTile(
                      leading: Icon(Icons.skip_next),
                      iconColor: Theme.of(context).colorScheme.secondary,
                      title: Text('next column',
                          style: Theme.of(context)
                              .textTheme
                              .displaySmall!
                              .copyWith(
                                color: Theme.of(context).colorScheme.secondary,
                              )),
                      onTap: () {
                        setState(() {
                          tableController.nextColumn();
                        });
                      },
                    ),
                    ListTile(
                      leading: Icon(Icons.skip_previous),
                      iconColor: Theme.of(context).colorScheme.secondary,
                      title: Text('previous column',
                          style: Theme.of(context)
                              .textTheme
                              .displaySmall!
                              .copyWith(
                                color: Theme.of(context).colorScheme.secondary,
                              )),
                      onTap: () {
                        setState(() {
                          tableController.previousColumn();
                        });
                      },
                    ),
                    ListTile(
                      leading: Icon(Icons.skip_next),
                      iconColor: Theme.of(context).colorScheme.secondary,
                      title: Text('next row',
                          style: Theme.of(context)
                              .textTheme
                              .displaySmall!
                              .copyWith(
                                color: Theme.of(context).colorScheme.secondary,
                              )),
                      onTap: () {
                        setState(() {
                          tableController.nextRow();
                        });
                      },
                    ),
                    ListTile(
                      leading: Icon(Icons.skip_previous),
                      iconColor: Theme.of(context).colorScheme.secondary,
                      title: Text('previous row',
                          style: Theme.of(context)
                              .textTheme
                              .displaySmall!
                              .copyWith(
                                color: Theme.of(context).colorScheme.secondary,
                              )),
                      onTap: () {
                        setState(() {
                          tableController.previousRow();
                        });
                      },
                    ),
                    Divider(),
                    ListTile(
                      leading: Icon(Icons.help),
                      iconColor: Theme.of(context).colorScheme.secondary,
                      title: Text('Help',
                          style: Theme.of(context)
                              .textTheme
                              .displaySmall!
                              .copyWith(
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
                          style: Theme.of(context)
                              .textTheme
                              .displaySmall!
                              .copyWith(
                                  color:
                                      Theme.of(context).colorScheme.secondary)),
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
            body: _getChild(tableController)),
      );
    });
  }

  _getChild(TableController tableController) {
    //@TODO: Add lottie waiting symbol
    if (tableController.selectedIndex == 0) {
      debugPrint("[TABLE VIEW] displaying Table Settings Tab");
      return TableSettingsTab();
    } else if (tableController.selectedIndex == 1) {
      debugPrint("[TABLE VIEW] displaying Table Filling Cells Tab");
      return DatatableTab(
        guidanceText: [
          "Select the cells that you would like to fill in with voice."
        ],
        instructionText: [
          "Tap on a cell to select or deselect it ",
          "Press and hold a cell to select all cells based the flow direction"
        ],
        onBack: () {
          // tableController.clearCellSelection();
          setState(() {
            tableController.navigateTabs(-1);
          });
        },
        onContinue: () => setState(() {
          tableController.navigateTabs(1);
        }),
        datatable: SelectionDatatable(
          cellType: CellType.fillingCell,
          onTap: (index) {
            setState(() {
              tableController.handleTap(index, CellType.fillingCell);
            });
          },
          onLongPress: (index, rowIndex) {
            setState(() {
              tableController.handleLongPress(
                  index, rowIndex, CellType.fillingCell);
            });
          },
        ),
      );
    } else if (tableController.selectedIndex == 2) {
      debugPrint("[TABLE VIEW] displaying Table Dynamic Cells Tab");
      return DatatableTab(
        guidanceText: [
          "Select the cells that should guide you through the table",
          "Current sentence for the first cell: ${tableController.getExampleCellValue(CellType.dynamicCell)}"
        ],
        instructionText: [
          "Tap on a cell to select or deselect it ",
          "Press and hold a cell to select all cells based the flow direction"
        ],
        onBack: () => setState(() {
          tableController.navigateTabs(-1);
        }),
        onContinue: () => setState(() {
          tableController.navigateTabs(1);
        }),
        datatable: SelectionDatatable(
          cellType: CellType.dynamicCell,
          onTap: (index) {
            setState(() {
              tableController.handleTap(index, CellType.dynamicCell);
            });
          },
          onLongPress: (index, rowIndex) {
            setState(() {
              tableController.handleLongPress(
                  index, rowIndex, CellType.dynamicCell);
            });
          },
        ),
      );
    } else if (tableController.selectedIndex == 3) {
      debugPrint("[TABLE VIEW] displaying Table Static Cells Tab");
      return DatatableTab(
        guidanceText: [
          "Select the cells that should guide you through the table",
          "Current sentence for the first cell: ${tableController.getExampleCellValue(CellType.staticCell)}"
        ],
        instructionText: [
          "Tap on a cell to select or deselect it ",
          "Press and hold a cell to select all cells based the flow direction"
        ],
        onBack: () => setState(() {
          tableController.navigateTabs(-1);
        }),
        onContinue: () => setState(() {
          tableController.navigateTabs(1);
        }),
        datatable: SelectionDatatable(
          cellType: CellType.staticCell,
          onTap: (index) {
            setState(() {
              tableController.handleTap(index, CellType.staticCell);
            });
          },
        ),
      );
    } else if (tableController.selectedIndex == 4) {
      debugPrint("[TABLE VIEW] displaying Live Table Tab");
      return DatatableTab(
          instructionText: ["Tap on a cell to select or deselect it "],
          guidanceText: ["Current cell: ${tableController.currentCellStatus()}"],
          onBack: () => tableController.navigateTabs(-1),
          onContinue: () => tableController.saveTable(),
          datatable: LiveDatatable(onTap: (int index) {
            setState(() {
              tableController.currentCell = index;
              tableController.currentCellStatus();
            });
          }));
    }
  }
}
