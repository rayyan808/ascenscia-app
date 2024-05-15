import 'package:ascenscia/app/modules/table/controllers/table_controller.dart';
import 'package:ascenscia/app/modules/table/views/filling_cells_datatable.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TableFillingCellsTab extends StatefulWidget {
  // COPY of Datatable_Oververlay
  final List<String>? tableData;
  final int? columnLength;

  const TableFillingCellsTab({super.key, this.tableData, this.columnLength});

  @override
  State<StatefulWidget> createState() {
    return _TableFillingCellsTabWithState();
  }

   static _TableFillingCellsTabWithState? of(BuildContext context) =>
      context.findAncestorStateOfType<_TableFillingCellsTabWithState>();
}

class _TableFillingCellsTabWithState extends State<TableFillingCellsTab> {
  TableController tableController = Get.find<TableController>();

  // List<int> fillingCells = [];
  // set setFillingCells(List<int> value) => setState(() => fillingCells = value);

  List<String> tableData = [];
  int columnLength = 0;
  late TableDirection tableDirection;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    tableData = widget.tableData ??
        [
          "Filling in",
          "PH",
          "Height",
          "Weight",
          "Sample 1",
          "4",
          "8",
          "2",
          "Sample 2",
          "3",
          "8",
          "5",
          "Sample 3",
          "3",
          "8",
          "5",
          "Sample 4",
          "3",
          "8",
          "5",
        ];
    columnLength = widget.columnLength ?? 4;
    tableDirection = TableDirection.topToBottom;
  }

  @override
  Widget build(BuildContext context) {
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
                        "Select the cells that you would like to fill in with voice.",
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
                            child: FillingCellsDatatable(
                                table: tableRows,
                                columnLength: columnLength,
                                selected: [],
                                // Mocking tableData
                                tableDirection: tableDirection),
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
                                  tableController.clearAllLists();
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
