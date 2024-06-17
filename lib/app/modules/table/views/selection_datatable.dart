import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/modules/table/controllers/table_controller.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SelectionDatatable extends StatefulWidget {
  final CellType? cellType;
  final Function(int index)? onTap;
  final Function(int index, int rowIndex)? onLongPress;

  const SelectionDatatable({
    super.key,
    this.cellType,
    this.onTap,
    this.onLongPress,
  });

  @override
  State<SelectionDatatable> createState() => _SelectionDatatableState();
}

class _SelectionDatatableState extends State<SelectionDatatable> {
  TableController tableController = Get.find<TableController>();
  List<String> _headers = [];
  List<List<String>> _table = [];

  @override
  void initState() {
    super.initState();
    _headers = tableController.getHeaders();
    _table = tableController.getTable();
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
                    onTap: () {
                      if (!tableController.fillingCells.contains(index) ||
                          tableController.selectedIndex == 1) {
                        widget.onTap != null ? widget.onTap!(index) : null;
                      }
                    },
                    onLongPress: () {
                      if (!tableController.fillingCells.contains(index) ||
                          tableController.selectedIndex == 1) {
                        widget.onLongPress != null
                            ? widget.onLongPress!(index, c.key)
                            : null;
                      }
                    },
                    SizedBox.expand(
                      child: Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 10, horizontal: 20),
                          child: Text(c.value,
                              style: TextStyle(color: Colors.black)),
                          color: checkColors(widget.cellType, index)),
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
            : tableController.guidanceCells.contains(index)
                ? UiConstants.primaryColorFaded
                : Colors.transparent;
      case CellType.staticCell:
        return tableController.fillingCells.contains(index)
            ? Colors.lightGreen
            : tableController.guidanceCells.contains(index)
                ? UiConstants.primaryColorFaded
                : Colors.transparent;
      default:
        return tableController.fillingCells.contains(index)
            ? Colors.lightGreen
            : tableController.guidanceCells.contains(index)
                ? UiConstants.primaryColorFaded
                : Colors.transparent;
    }
  }
}
