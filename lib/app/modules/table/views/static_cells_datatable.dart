import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/modules/table/controllers/table_controller.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

// TODO: turn these Datatables into Single Widget
class StaticCellsDatatable extends StatefulWidget {
  const StaticCellsDatatable({super.key});

  @override
  State<StaticCellsDatatable> createState() => _StaticCellsDatatableState();
}

class _StaticCellsDatatableState extends State<StaticCellsDatatable> {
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
        headingRowHeight: 20,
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
            .map(
              (row) => DataRow(
                cells: row.value.asMap().entries.map(
                  (c) {
                    // Based on i * 4 + j
                    int index = row.key * row.value.length + c.key;

                    return DataCell(
                      onTap: () {
                        setState(() => tableController.handleTap(
                            index, CellType.staticCell));
                      },
                      SizedBox.expand(
                        child: Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 20.0, vertical: 10.0),
                            color: tableController.fillingCells.contains(index)
                                ? Colors.lightGreen
                                : tableController.dynamicCells.contains(index)
                                    ? UiConstants.primaryColorFaded
                                    : tableController.staticCells
                                            .contains(index)
                                        ? Colors.blue
                                        : Colors.transparent,
                            child: Text(c.value)),
                      ),
                    );
                  },
                ).toList(),
              ),
            )
            .toList());
  }
}
