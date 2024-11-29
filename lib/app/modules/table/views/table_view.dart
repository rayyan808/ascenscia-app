import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/experiment/state/experiment_state.dart';
import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';
import 'package:ascenscia/app/modules/table/controllers/table_controller.dart';
import 'package:ascenscia/app/modules/table/views/datatable_tab.dart';
import 'package:ascenscia/app/modules/table/views/live_datatable.dart';
import 'package:ascenscia/app/modules/table/views/read_datatable.dart';
import 'package:ascenscia/app/modules/table/views/selection_datatable.dart';
import 'package:ascenscia/app/modules/table/views/table_settings_tab.dart';
import 'package:ascenscia/app/routes/app_routes.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/widgets/confirm_dialog.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';

class TableView extends StatefulWidget {
  final RestorableExperimentState experimentState;
  final ExperimentController experimentController;

  TableView({required this.experimentState, required this.experimentController});

  @override
  State<TableView> createState() => _TableViewState();
}

class _TableViewState extends State<TableView> {
  late TableController tableController;
  late HomeController homeController;

  @override
  void initState() {
    super.initState();
    homeController = HomeController(context);
  }

  @override
  void didChangeDependencies() {
    tableController = TableController(context, widget.experimentState, widget.experimentController);
    super.didChangeDependencies();
  }

  @override
  void dispose() {
    tableController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
        value: tableController,
        child:
            Consumer<TableController>(builder: (context, tableController, _) {
          if (tableController.sendToElnState == LoadingState.waiting) {
            return Center(
              child: CircularProgressIndicator(
                color: Theme.of(context).colorScheme.primary,
              ),
            );
          }
          // return SafeArea(
          //   child: Scaffold(
          //     resizeToAvoidBottomInset: false,
          //     appBar: MainAppBAar(
          //       title: Text(
          //         tableController.title,
          //         style: Theme.of(context).textTheme.displayLarge,
          //       ),
          //       leading: Builder(builder: (context) {
          //         return IconButton(
          //           icon: Icon(Icons.menu,
          //               color: Theme.of(context).colorScheme.secondary),
          //           onPressed: () => Scaffold.of(context).openDrawer(),
          //         );
          //       }),
          //       actions: [
          //         IconButton(
          //           onPressed: () {
          //             tableController.screenLocked = true;
          //             Wakelock.enable();
          //             showDialog(
          //               context: context,
          //               builder: (_) => LockedScreenOverlayTable(
          //                   tableController: tableController),
          //             );
          //           },
          //           icon: Icon(Icons.lock,
          //               color: Theme.of(context).colorScheme.primary),
          //         ),
          //       ],
          //     ),
          //     //drawer: _buildDrawer(),
          //     body:
          return _getChild(tableController);
        }));
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: Theme.of(context).colorScheme.surface,
      width: 230,
      child: SafeArea(
        child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (tableController.selectedIndex == 3) ...[
                ListTile(
                  leading: Icon(Icons.chevron_left),
                  iconColor: Theme.of(context).colorScheme.secondary,
                  title: Text(
                    ButtonActions.back.toUpperCase(),
                    style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                  ),
                  onTap: () {
                    setState(() {
                      tableController.navigateTabs(-1);
                    });
                  },
                ),
                Column(
                  children: [
                    if (!tableController.isReadMode())
                      ListTile(
                        leading: Icon(Icons.save),
                        iconColor: Theme.of(context).colorScheme.secondary,
                        title: Text(
                          'Save / Sync',
                          style: Theme.of(context)
                              .textTheme
                              .displaySmall!
                              .copyWith(
                                color: Theme.of(context).colorScheme.secondary,
                              ),
                        ),
                        onTap: () => tableController.syncTableWithELN(),
                      ),
                    Divider(),
                    ListTile(
                      leading: Icon(Icons.help),
                      iconColor: Theme.of(context).colorScheme.secondary,
                      title: Text(
                        'Help - Voice commands',
                        style: Theme.of(context)
                            .textTheme
                            .displaySmall!
                            .copyWith(
                              color: Theme.of(context).colorScheme.secondary,
                            ),
                      ),
                      onTap: () => Navigator.restorablePushNamed(
                          context, Routes.HELP,
                          arguments: HelpType.table),
                    ),
                    ListTile(
                      leading: Icon(Icons.exit_to_app),
                      iconColor: Theme.of(context).colorScheme.secondary,
                      title: Text(
                        ButtonActions.exit,
                        style: Theme.of(context)
                            .textTheme
                            .displaySmall!
                            .copyWith(
                              color: Theme.of(context).colorScheme.secondary,
                            ),
                      ),
                      onTap: () async {
                        bool? result = await showDialog(
                          context: context,
                          builder: (context) => ConfirmDialog(
                            title: DialogTitle.areYouSure,
                            content: DialogMessage.exitTableMode,
                            cancelAction: DialogActions.cancel,
                            proceedAction: DialogActions.proceed,
                          ),
                        );
                        if (result == true) {
                          Navigator.of(context).pop();
                          tableController.exitTableMode();
                        }
                      },
                    ),
                    Divider(),
                  ],
                )
              ],
            ]),
      ),
    );
  }

  Widget _getChild(TableController tableController) {
    switch (tableController.selectedIndex) {
      case 0:
        return TableSettingsTab(
          tableController: tableController,
          homeController: homeController,
        );
      case 1:
        return _buildDatatableTab(CellType.fillingCell, CellType.fillingCell);
      case 2:
        return _buildDatatableTab(
            CellType.guidanceCells, CellType.guidanceCells);
      case 3:
        return _buildLiveDatatable();
      default:
        return Container();
    }
  }

  Widget _buildDatatableTab(CellType cellType, CellType longPressCellType) {
    return DatatableTab(
      guidanceText: [
        Text("Select the cells that you would like to fill in with voice.")
      ],
      instructionText: [
        "Tap on a cell to select or deselect it",
        "Press and hold a cell to select all cells based the flow direction",
      ],
      onBack: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.shadow,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: () => setState(() {
          tableController.clearCellSelection();
          tableController.navigateTabs(-1);
        }),
        child: Text(
          ButtonActions.back.toUpperCase(),
          style: Theme.of(context).textTheme.labelLarge,
        ),
      ),
      onProceed: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.primary,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: (tableController.fillingCells.isNotEmpty ||
                tableController.tableMode == TableMode.readMode)
            ? () => setState(() {
                  tableController.navigateTabs(1);
                })
            : null,
        child: Text(
          ButtonActions.cont.toUpperCase(),
          style: Theme.of(context).textTheme.labelLarge,
        ),
      ),
      datatable: SelectionDatatable(
        cellType: cellType,
        onTap: (index) => setState(() {
          tableController.handleTap(index, cellType);
        }),
        onLongPress: (index, rowIndex) => setState(() {
          tableController.handleLongPress(index, rowIndex, longPressCellType);
        }),
        tableController: tableController,
      ),
      tableController: tableController,
    );
  }

  Widget _buildLiveDatatable() {
    return DatatableTab(
      instructionText: ["Tap on a cell to select or deselect it"],
      guidanceText: [
        Text("Current position:",
            style: Theme.of(context).textTheme.bodyMedium),
        tableController.currentCellStatus().isNotEmpty
            ? Wrap(
                spacing: 2,
                runSpacing: 4,
                children: tableController
                    .currentCellStatus()
                    .map((item) => exampleCell(context, item))
                    .toList(),
              )
            : Container(
                padding: EdgeInsets.all(8.0),
                decoration: BoxDecoration(
                  color: UiConstants.primaryColor,
                  border: Border.all(color: Colors.black, width: 1.0),
                  borderRadius: BorderRadius.circular(2.0),
                ),
                child: Text(
                  "Select a cell",
                  style: Theme.of(context)
                      .textTheme
                      .displaySmall!
                      .copyWith(fontSize: 12, color: Colors.white),
                ),
              ),
      ],
      wave: _micButton(context, tableController),
      datatable: tableController.tableMode == TableMode.readMode
          ? ReadDatatable(
              onTap: (index) => setState(() {
                tableController.currentCell = index;
                tableController.currentCellStatus();
              }),
              tableController: tableController,
            )
          : LiveDatatable(
              onTap: (index) => setState(() {
                tableController.currentCell = index;
                tableController.currentCellStatus();
              }),
              tableController: tableController,
            ),
      tableController: tableController,
    );
  }

  Widget _micButton(BuildContext context, TableController tableController) {
    return Builder(
      builder: (controller) => tableController.spinnerState
          ? Column(children: [
              Center(
                  child: Text(
                      tableController.speechActive
                          ? "Speaking.."
                          : tableController.stopButton
                              ? "Recording your note.."
                              : "Listening for commands..",
                      style: Theme.of(context)
                          .textTheme
                          .displaySmall!
                          .copyWith(fontSize: 12))),
              GestureDetector(
                  onLongPress: () => {
                        // LOGIC FOR CANCELING HERE
                        if (tableController.stopButton)
                          {tableController.onStopButtonTap()}
                        else if (tableController.speechActive)
                          {tableController.onStopTTSTap()}
                        else
                          {
                            tableController.manuallyStopIntentRecognizer(),
                          }
                      },
                  child: SizedBox(
                      height: 90,
                      child: Lottie.asset('assets/lottie/sound_wave_2.json',
                          fit: BoxFit.fitWidth, frameRate: FrameRate.max))),
              Center(
                  child: Text("Tap and hold the wave to cancel",
                      style: Theme.of(context)
                          .textTheme
                          .displaySmall!
                          .copyWith(fontSize: 10))),
            ])
          : FloatingActionButton(
              backgroundColor: Theme.of(context).colorScheme.surface,
              child: Icon(Icons.mic,
                  color: Theme.of(context).colorScheme.secondary, size: 30),
              onPressed: tableController.onMicTap,
            ),
    );
  }
}

Widget exampleCell(BuildContext context, String text) {
  return Container(
    padding: EdgeInsets.all(8.0),
    decoration: BoxDecoration(
      color: UiConstants.primaryColor,
      border: Border.all(color: Colors.black, width: 1.0),
      borderRadius: BorderRadius.circular(2.0),
    ),
    child: Text(text,
        style: Theme.of(context)
            .textTheme
            .displaySmall!
            .copyWith(fontSize: 16, color: Colors.white)),
  );
}
