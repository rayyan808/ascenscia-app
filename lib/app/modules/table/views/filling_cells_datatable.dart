import 'package:ascenscia/app/modules/table/controllers/table_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FillingCellsDatatable extends StatefulWidget {
  final List<List<String>> table;
  final int columnLength;
  final TableDirection tableDirection;
  final List<int>? selected;

  const FillingCellsDatatable(
      {super.key,
      required this.table,
      required this.columnLength,
      required this.tableDirection,
      this.selected});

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
        columns: _headers.map((e) => DataColumn(label: Text(e))).toList(),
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
                        child: Text(c.value),
                        color: tableController.fillingCells.contains(index)
                            ? Colors.lightGreen
                            : Colors.transparent,
                      ),
                    ),
                    onTap: () {
                      setState(() {
                        tableController.handleTap(index, CellType.fillingCell);
                      });
                    },
                    onDoubleTap: () {},
                    onLongPress: () {
                      setState(() {
                        tableController.handleLongPress(
                            index, c.key, CellType.fillingCell,
                            expandedTable: expandTable());
                      });
                    },
                  );
                }).toList()))
            .toList());
  }

  List<String> expandTable() {
    return _table.expand((row) => row).toList();
  }

  // TODO: move this code
  List<List<String>> getTable() {
    final List<List<String>> _subtable = [];
    final List<dynamic> _rowList = [];
    for (var i = 1; i < widget.table.length; i++) {
      _rowList.add(widget.table[i]);
    }

    for (var i = 0; i < _rowList.length; i++) {
      _subtable.add(_rowList[i]);
    }
    return _subtable;
  }

  List<String> getHeaders() {
    final List<List<String>> tableRows = [];

    for (int i = 0; i < widget.columnLength; i++) {
      tableRows.add(widget.table[i]);
    }

    return tableRows.first;
  }
}

// TODO: move this code
enum TableDirection {
  leftToRight,
  rightToLeft,
  topToBottom,
  bottomToTop;
}

// TODO: move this code
extension X<T> on List<T> {
  List<T> everyNth(int n, int index) =>
      [for (var i = index; i < this.length; i += n) this[i]];
  List<T> everyNthReversed(int n, int index) =>
      [for (var i = index; i >= 0; i -= n) this[i]];
}
