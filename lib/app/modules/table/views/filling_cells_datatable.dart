import 'package:ascenscia/app/modules/table/controllers/table_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FillingCellsDatatable extends StatefulWidget {
  final List<List<String>> table;
  final int columnLength;

  const FillingCellsDatatable({
    super.key,
    required this.table,
    required this.columnLength,
  });

  @override
  State<FillingCellsDatatable> createState() => _FillingCellsDatatableState();
}

class _FillingCellsDatatableState extends State<FillingCellsDatatable> {
  TableController tableController = Get.find<TableController>();
  List<String> _headers = [];
  List<List<String>> _table = [];

  @override
  void initState() {
    super.initState();
    _headers = getHeaders();
    _table = getTable();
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
            .map((row) => DataRow(
                    cells: row.value.asMap().entries.map((c) {
                  // Based on i * 4 + j
                  int index = row.key * row.value.length + c.key;
                  return DataCell(
                    onTap: () {
                      setState(() {
                        tableController.handleTap(index, CellType.fillingCell);
                      });
                    },
                    onLongPress: () {
                      setState(() {
                        tableController.handleLongPress(
                            index, c.key, CellType.fillingCell,
                            expandedTable: expandTable());
                      });
                    },
                    SizedBox.expand(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 20.0, vertical: 10.0),
                        child: Text(c.value),
                        color: tableController.fillingCells.contains(index)
                            ? Colors.lightGreen
                            : Colors.transparent,
                      ),
                    ),
                  );
                }).toList()))
            .toList());
  }

  List<String> expandTable() {
    return _table.expand((row) => row).toList();
  }

  // TODO: refactor this code
  List<List<String>> getTable() {
    final List<List<String>> _subtable = [];
    final List<dynamic> _rowList = [];
    for (var i = 0; i < widget.table.length; i++) {
      _rowList.add(widget.table[i]);
    }

    for (var i = 0; i < _rowList.length; i++) {
      _subtable.add(_rowList[i]);
    }
    return _subtable;
  }

  // TODO: refactor this code
  List<String> getHeaders() {
    final List<List<String>> tableRows = [];
    for (int i = 0; i < tableController.rowCount; i++) {
      tableRows.add(widget.table[i]);
    }
    return tableRows.first;
  }
}

// TODO: move this extension
extension X<T> on List<T> {
  List<T> everyNth(int n, int index) =>
      [for (var i = index; i < this.length; i += n) this[i]];
  List<T> everyNthReversed(int n, int index) =>
      [for (var i = index; i >= 0; i -= n) this[i]];
}
