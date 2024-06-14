import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/modules/table/controllers/table_controller.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LiveDatatable extends StatefulWidget {
  final Function(int index)? onTap;

  const LiveDatatable({
    super.key,
    this.onTap,
  });

  @override
  State<LiveDatatable> createState() => _LiveDatatableState();
}

class _LiveDatatableState extends State<LiveDatatable> {
  TableController tableController = Get.find<TableController>();
  List<String> _headers = [];
  List<List<String>> _table = [];

  @override
  void initState() {
    super.initState();
    _headers = tableController.getHeaders();
    _table = tableController.table;
    tableController.currentCell = tableController.fillingCells.isNotEmpty
        ? tableController.fillingCells[0]
        : 0;

    tableController.table.asMap().entries.map((row) {
      row.value.asMap().entries.map((c) {
        // Based on i * 4 + j
        int index = row.key * row.value.length + c.key;
        tableController.controllers[index].text = c.value;
      }).toList();
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return DataTable(
        horizontalMargin: 0,
        headingRowHeight: 0,
        columnSpacing: 0,
        border: TableBorder.all(width: 1.0, color: Colors.black),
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
                          color: checkColors(null, index),
                          border: null,
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Container(
                          child: TextFormField(
                              style: TextStyle(color: Colors.black),
                              decoration: InputDecoration(
                                  border: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  errorBorder: InputBorder.none,
                                  disabledBorder: InputBorder.none,
                                  fillColor: Colors.transparent),
                              controller: tableController.controllers[index],
                              enabled:
                                  tableController.fillingCells.contains(index),
                              focusNode: tableController.focusNodes[index],
                              onChanged: (value) {
                                tableController
                                    .controllers[tableController.currentCell]
                                    .text = value;

                                    tableController.saveTable();
                              },
                              onTap: () => widget.onTap != null
                                  ? widget.onTap!(index)
                                  : null),
                        ),
                      ),
                    ),
                  );
                }).toList()))
            .toList());
  }

  Color checkColors(CellType? cellType, int index) {
    switch (cellType) {
      case CellType.fillingCell:
        return tableController.fillingCells.contains(index) == true
            ? Colors.lightGreen
            : Colors.transparent;
      case CellType.dynamicCell:
        return tableController.fillingCells.contains(index)
            ? Colors.lightGreen
            : tableController.dynamicCells.contains(index)
                ? UiConstants.primaryColorFaded
                : Colors.transparent;
      case CellType.staticCell:
        return tableController.fillingCells.contains(index)
            ? Colors.lightGreen
            : tableController.dynamicCells.contains(index)
                ? UiConstants.primaryColorFaded
                : tableController.staticCells.contains(index)
                    ? Colors.blue
                    : Colors.transparent;
      default:
        return index == tableController.currentCell
            ? Colors.green
            : tableController.fillingCells.contains(index)
                ? Colors.lightGreen
                : tableController.dynamicCells.contains(index)
                    ? UiConstants.primaryColorFaded
                    : tableController.staticCells.contains(index)
                        ? Colors.blue
                        : Colors.transparent;
    }
  }
}
