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
                        handleTap(index);
                      });
                    },
                    onDoubleTap: () {},
                    onLongPress: () {
                      setState(() {
                        handleLongPress(index, c.key);
                      });
                    },
                  );
                }).toList()))
            .toList());
  }

  void handleTap(int index) {
    tableController.fillingCells.contains(index)
        ? tableController.fillingCells.remove(index)
        : tableController.fillingCells.add(index);
  }

  void handleLongPress(int index, int rowIndex) {
    switch (widget.tableDirection) {
      case TableDirection.leftToRight:
        handleLeftToRight(index, rowIndex);
        break;
      case TableDirection.rightToLeft:
        handleRightToLeft(index, rowIndex);
        break;
      case TableDirection.bottomToTop:
        handleBottomToTop(index);
      case TableDirection.topToBottom:
        handleTopToBottom(index);
    }
  }

  void handleLeftToRight(int index, int rowIndex) {
    for (var i = 0; i < widget.columnLength - rowIndex; i++) {
      tableController.fillingCells.add(index + i);
    }
  }

  void handleRightToLeft(int index, int rowKey) {
    for (var i = index; i > index - rowKey - 1; i--) {
      tableController.fillingCells.add(i);
    }
  }

  void handleTopToBottom(int index) {
    List<String> _iterableTable = expandTable();

    tableController.fillingCells.addAll(_iterableTable
        .asMap()
        .entries
        .toList()
        .everyNth(widget.columnLength, index)
        .map((e) => e.key)
        .toList());
  }

  void handleBottomToTop(int index) {
    List<String> _iterableTable = expandTable();

    tableController.fillingCells.addAll(_iterableTable
        .asMap()
        .entries
        .toList()
        .everyNthReversed(widget.columnLength, index)
        .map((e) => e.key)
        .toList());
  }

  List<String> expandTable() {
    return _table.expand((row) => row).toList();
  }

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

enum TableDirection {
  leftToRight,
  rightToLeft,
  topToBottom,
  bottomToTop;
}

extension X<T> on List<T> {
  List<T> everyNth(int n, int index) =>
      [for (var i = index; i < this.length; i += n) this[i]];
  List<T> everyNthReversed(int n, int index) =>
      [for (var i = index; i >= 0; i -= n) this[i]];
}
