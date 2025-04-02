import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/modules/table/controllers/table_controller.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';

class LiveDatatable extends StatefulWidget {
  final TableController tableController;
  final Function(int index)? onTap;

  const LiveDatatable({super.key, this.onTap, required this.tableController});

  @override
  State<LiveDatatable> createState() => _LiveDatatableState();
}

class _LiveDatatableState extends State<LiveDatatable> {
  late TableController tableController;
  List<String> _headers = [];
  List<List<dynamic>> _table = [];

  @override
  void initState() {
    tableController = widget.tableController;
    _headers = tableController.getHeaders();
    _table = tableController.tableMatrix;

    tableController.tableMatrix.asMap().entries.map((row) {
      row.value.asMap().entries.map((c) {
        // Based on i * 4 + j
        int index = row.key * row.value.length + c.key;
        tableController.controllers[index].text = c.value;
      }).toList();
    }).toList();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (tableController.tableMode != TableMode.readMode)
        Row(
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                  height: 24,
                  // padding: EdgeInsets.all(5),
                  decoration: BoxDecoration(
                      color: tableController.tableServerState ==
                              TableModelServerState.sent
                          ? Colors.green
                          : tableController.tableServerState ==
                                  TableModelServerState.failed
                              ? UiConstants.redAccent
                              : tableController.tableServerState ==
                                      TableModelServerState.editedNotSent
                                  ? UiConstants.redAccent
                                  : tableController.tableServerState ==
                                          TableModelServerState.editedSent
                                      ? Colors.green
                                      : UiConstants.informationTextColor,
                      borderRadius: BorderRadius.circular(5)),
                  child: Center(
                    widthFactor: 1.2,
                    child: Text(
                      tableController.tableServerState == TableModelServerState.sent
                          ? "Table synced"
                          : tableController.tableServerState ==
                                  TableModelServerState.failed
                              ? "Table syncing failed"
                              : tableController.tableServerState ==
                                      TableModelServerState.editedNotSent
                                  ? "Table edited, not synced"
                                  : tableController.tableServerState ==
                                          TableModelServerState.editedSent
                                      ? "Table edited, synced"
                                      : "Table in sync with ELN",
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                  )),
            ),
          if(tableController.tableServerState == TableModelServerState.editedNotSent || tableController.tableServerState == TableModelServerState.failed)
          syncButton(),
          ],
        ),
      DataTable(
          horizontalMargin: 0,
          headingRowHeight: 0,
          columnSpacing: 0,
          border: TableBorder.all(width: 1.0, color: Theme.of(context).colorScheme.onBackground),
          columns: _headers
              .asMap()
              .entries
              .map((e) => DataColumn(label: Container()))
              .toList(),
          rows: _table
              .asMap()
              .entries
              .map((row) => DataRow(
                      cells: row.value.asMap().entries.map((c) {
                    // Based on i * 4 + j
                    int index = row.key * row.value.length + c.key;

                    return DataCell(
                      SizedBox.expand(
                        child: Container(
                          decoration: BoxDecoration(
                              color: checkColors(index), border: null),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Container(
                            child: TextFormField(
                                style: TextStyle(
                                    color: tableController.currentGuidanceCells
                                            .contains(index)
                                        ? Colors.white
                                        : Theme.of(context).colorScheme.onBackground),
                                keyboardType: tableController.isAutoMode
                                    ? TextInputType.none
                                    : TextInputType.text,
                                decoration: InputDecoration(
                                    border: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    errorBorder: InputBorder.none,
                                    disabledBorder: InputBorder.none,
                                    fillColor: Colors.transparent),
                                controller: tableController.controllers[index],
                                enabled: tableController.fillingCells
                                    .contains(index),
                                focusNode: tableController.focusNodes[index],
                                onChanged: (value) {
                                  tableController
                                      .controllers[tableController.currentCell]
                                      .text = value;
                                  tableController.changeCellValue(value);
                                  tableController.setTableHasBeenChanged();
                                },
                                onTap: () => widget.onTap != null
                                    ? widget.onTap!(index)
                                    : null),
                          ),
                        ),
                      ),
                    );
                  }).toList()))
              .toList()),
    ]);
  }

  Widget syncButton(){
    return Row(
                mainAxisSize: MainAxisSize.min, // Ensures minimal space
                children: [
                 
                  GestureDetector(
                    onTap: () {
                      // Call your sync function
                      tableController.syncTableWithELN();
                    },
                    child: Container(
                      margin: EdgeInsets.only(left: 4, bottom: 8),
                      padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4), // Minimized padding
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withOpacity(0.2), // Light red background
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Text(
                        "SYNC NOW",
                        style: TextStyle(fontSize: 10, color: Colors.redAccent, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
            );
  }

  Color checkColors(int index) {
    return index == tableController.currentCell
        ? Color.fromARGB(255, 97, 212, 178)
        : tableController.fillingCells.contains(index)
            ? Color.fromARGB(100, 97, 212, 178)
            : tableController.currentGuidanceCells.contains(index)
                ? UiConstants.primaryColor
                : tableController.guidanceCells.contains(index)
                    ? UiConstants.primaryColor.withOpacity(0.4)
                    : Theme.of(context).colorScheme.onSecondary;
  }
}
