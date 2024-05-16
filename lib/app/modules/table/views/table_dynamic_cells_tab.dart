import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/modules/table/controllers/table_controller.dart';
import 'package:ascenscia/app/modules/table/views/dynamic_cells_datatable.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TableDynamicCellsTab extends StatefulWidget {
  final List<String>? tableData;
  final int? columnLength;

  const TableDynamicCellsTab({super.key, this.columnLength, this.tableData});

  @override
  State<StatefulWidget> createState() {
    return _TableDynamicCellsTabWithState();
  }
}

class _TableDynamicCellsTabWithState extends State<TableDynamicCellsTab> {
  TableController tableController = Get.find<TableController>();

  List<String> tableData = [];
  int columnLength = 0;
  late TableDirection tableDirection;

  @override
  void initState() {
    super.initState();

    // TODO: Move this code
    tableData = tableController.tableData;
    columnLength = tableController.columnCount;
  }

  @override
  Widget build(BuildContext context) {
    // TODO: write function and move this code
    int rowCount = tableData.length ~/ columnLength;

    List<List<String>> tableRows = [];
    // Build the DataRow widgets
    for (int i = 0; i < rowCount; i++) {
      List<String> cells = [];
      for (int j = 0; j < columnLength; j++) {
        cells.add(tableData[i * columnLength + j]);
      }
      tableRows.add(cells);
    }

    return Scaffold(
        body: Container(
            padding: EdgeInsets.all(20),
            width: double.infinity,
            height: double.infinity,
            decoration:
                BoxDecoration(color: Theme.of(context).colorScheme.background),
            child: SafeArea(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        "Select the cells that should guide you through the table",
                        style: Theme.of(context)
                            .textTheme
                            .displaySmall!
                            .copyWith(
                                color:
                                    Theme.of(context).colorScheme.secondary)),
                    SizedBox(
                      height: 10,
                    ),
                    Text("Current sentence for the first cell: [Selected]",
                        style: Theme.of(context)
                            .textTheme
                            .displaySmall!
                            .copyWith(
                                color:
                                    Theme.of(context).colorScheme.secondary)),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(0, 10, 0, 10),
                        child: InteractiveViewer(
                          constrained: true,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: SingleChildScrollView(
                              scrollDirection: Axis.vertical,
                              child: DynamicCellsDatatable(
                                table: tableRows,
                                columnLength: columnLength,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Text(
                      "Tap on a cell to select or deselect it ",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          color: Theme.of(context).colorScheme.secondary,
                          fontSize: 12,
                          fontStyle: FontStyle.italic),
                    ),
                    SizedBox(height: 10),
                    Text(
                      "Press and hold a cell to select all cells based the flow direction",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          color: Theme.of(context).colorScheme.secondary,
                          fontSize: 12,
                          fontStyle: FontStyle.italic),
                    ),
                    SizedBox(height: 20),
                    Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              height: 45,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        Theme.of(context).colorScheme.shadow,
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(12))),
                                onPressed: () {
                                  tableController.navigate(-1);
                                },
                                child: Text(
                                  "Back".toUpperCase(),
                                  style: Theme.of(context).textTheme.labelLarge,
                                ),
                              ),
                            ),
                            SizedBox(
                              height: 45,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: UiConstants.primaryColor,
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(12))),
                                onPressed: () {
                                  tableController.navigate(1);
                                },
                                child: Text(
                                  "Continue".toUpperCase(),
                                  style: Theme.of(context).textTheme.labelLarge,
                                ),
                              ),
                            ),
                          ],
                        )
                      ],
                    ),
                  ]),
            )));
  }
}
