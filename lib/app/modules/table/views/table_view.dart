import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/modules/table/controllers/table_controller.dart';
import 'package:ascenscia/app/modules/table/views/datatable_tab.dart';
import 'package:ascenscia/app/modules/table/views/live_datatable.dart';
import 'package:ascenscia/app/modules/table/views/selection_datatable.dart';
import 'package:ascenscia/app/modules/table/views/table_settings_tab.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/widgets/confirm_dialog.dart';
import 'package:ascenscia/app/widgets/main_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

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
                tableController.title,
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
                    if (tableController.selectedIndex == 3) ...[
                      ListTile(
                        leading: Icon(Icons.chevron_left),
                        iconColor: Theme.of(context).colorScheme.secondary,
                        title: Text(ButtonActions.back.toUpperCase(),
                            style: Theme.of(context)
                                .textTheme
                                .displaySmall!
                                .copyWith(
                                  color:
                                      Theme.of(context).colorScheme.secondary,
                                )),
                        onTap: () {
                          setState(() {
                            tableController.navigateTabs(-1);
                          });
                        },
                      ),
                      ListTile(
                        leading: Icon(Icons.save),
                        iconColor: Theme.of(context).colorScheme.secondary,
                        title: Text('Save / Sync',
                            style: Theme.of(context)
                                .textTheme
                                .displaySmall!
                                .copyWith(
                                  color:
                                      Theme.of(context).colorScheme.secondary,
                                )),
                        onTap: () {
                          tableController.saveTable();
                        },
                      ),
                    ],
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
                      onTap: () async {
                        Navigator.pop(context); // CLOSE THE DRAWER
                        var result = await Get.dialog(ConfirmDialog(
                            title: DialogTitle.areYouSure,
                            content: DialogMessage.exitTableMode,
                            cancelAction: DialogActions.cancel,
                            proceedAction: DialogActions.proceed));

                        if (result) {
                          Get.back(); // Close the drawer
                          //Navigator.of(context).pop();
                        }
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
          Text("Select the cells that you would like to fill in with voice.")
        ],
        instructionText: [
          "Tap on a cell to select or deselect it ",
          "Press and hold a cell to select all cells based the flow direction"
        ],
        onBack: () => setState(() {
          tableController.clearCellSelection();
          tableController.navigateTabs(-1);
        }),
        onProceed: () => setState(() {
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
          Text(
              "Select the cells that guide you. When you reach a filling cell (green), the corresponding guidance cell (purple) will be spoken out to assist you."),
          Text(
              "Current sentence for the first cell: ${tableController.currentCellStatus(true)}")
        ],
        instructionText: [
          "Tap on a cell to select or deselect it ",
          "Press and hold a cell to select all cells based the flow direction"
        ],
        onBack: () => setState(() {
          tableController.navigateTabs(-1);
        }),
        onProceed: () => setState(() {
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
      debugPrint("[TABLE VIEW] displaying Live Table Tab");
      return DatatableTab(
          instructionText: [
            //"Tap on a cell to select or deselect it "
          ],
          guidanceText: [
            Text("Current cell: ${tableController.currentCellStatus()}",)
          ],
          wave: _micButton(context),
          datatable: LiveDatatable(onTap: (int index) {
            setState(() {
              tableController.currentCell = index;
              tableController.currentCellStatus();
            });
          }));
    }
  }
}



_micButton(BuildContext context) {
    return GetBuilder<TableController>(
        builder: (controller) =>
          controller.spinnerState
                            ? Column(children: [
                                Center(
                                    child: Text(
                                        controller.speechActive
                                            ? "Speaking.."
                                            : controller.stopButton
                                                ? "Recording your note.."
                                                : "Listening for commands..",
                                        style: Theme.of(context)
                                            .textTheme
                                            .displaySmall!
                                            .copyWith(fontSize: 12))),
                                Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      GestureDetector(
                                          onLongPress: () => {
                                                // LOGIC FOR CANCELING HERE
                                                if (controller
                                                    .stopButton)
                                                  {
                                                   controller
                                                        .onStopButtonTap()
                                                  }
                                                else if (controller
                                                    .speechActive)
                                                  {
                                                    controller
                                                        .onStopTTSTap()
                                                  }
                                                else
                                                  {
                                                    controller
                                                        .manuallyStopIntentRecognizer(),
                                                  }
                                              },
                                          child: SizedBox(
                                              height: 100,
                                              child: Lottie.asset(
                                                  'assets/lottie/sound_wave_2.json',
                                                  fit: BoxFit.fitWidth,
                                                  frameRate: FrameRate.max)))
                                    ]),
                                Center(
                                    child: Text(
                                        "Tap and hold the wave to cancel",
                                        style: Theme.of(context)
                                            .textTheme
                                            .displaySmall!
                                            .copyWith(fontSize: 10))),
                              ])
                            : FloatingActionButton(
                              backgroundColor:
                                  Theme.of(context).colorScheme.surface,
                              elevation: 5,
                              child: Icon(
                                Icons.mic,
                                color: Theme.of(context).colorScheme.secondary,
                                size: 30,
                              ),
                              onPressed: () {
                                controller.onMicTap();
                              },
                              //params
                            ),
    );
  }
