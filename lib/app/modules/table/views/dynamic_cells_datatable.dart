import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/modules/table/views/table_view.dart';
import 'package:flutter/material.dart';

// TODO: turn these Datatables into Single Widget
class DynamicCellsDatatable extends StatefulWidget {
  const DynamicCellsDatatable({super.key});

  @override
  State<DynamicCellsDatatable> createState() => _DynamicCellsDatatableState();
}

class _DynamicCellsDatatableState extends State<DynamicCellsDatatable> {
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
        columns: _headers.map((e) => DataColumn(label: Container())).toList(),
        rows: _table
            .asMap()
            .entries
            .map(
              (row) => DataRow(
                cells: row.value.asMap().entries.map((c) {
                  // Based on i * 4 + j
                  int index = row.key * row.value.length + c.key;

                  return DataCell(
                    onTap: () {
                      setState(() => tableController.handleTap(
                          index, CellType.dynamicCell));
                    },
                    onLongPress: () {
                      setState(() {
                        tableController.handleLongPress(
                            index, c.key, CellType.dynamicCell);
                      });
                    },
                    SizedBox.expand(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 20.0, vertical: 10.0),
                        color: tableController.fillingCells.contains(index)
                            ? Colors.lightGreen
                            : tableController.dynamicCells.contains(index)
                                ? Colors.yellow
                                : Colors.transparent,
                        child: Text(c.value),
                      ),
                    ),
                  );
                }).toList(),
              ),
            )
            .toList());
  }
}
