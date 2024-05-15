import 'package:ascenscia/app/modules/table/views/table_view.dart';
import 'package:flutter/material.dart';

class StaticCellsDatatable extends StatefulWidget {
  final List<List<String>> table;
  final int columnLength;
  final TableDirection tableDirection;

  const StaticCellsDatatable(
      {super.key,
      required this.table,
      required this.columnLength,
      required this.tableDirection});

  @override
  State<StaticCellsDatatable> createState() => _StaticCellsDatatableState();
}

class _StaticCellsDatatableState extends State<StaticCellsDatatable> {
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
        columns: _headers
            .asMap()
            .entries
            .map((e) => DataColumn(
                label: Container(
                    color: tableController.dynamicCells.contains(e.key)
                        ? Colors.blue
                        : Colors.transparent,
                    child: Text(e.value))))
            .toList(),
        rows: _table
            .asMap()
            .entries
            .map((row) => DataRow(
                    cells: row.value.asMap().entries.map((c) {
                  // Based on i * 4 + j
                  int index = row.key * row.value.length + c.key;

                  // TODO mock this fillingCellsDepth
                  final int fillingCellsDepth = 4;

                  if (row.key < fillingCellsDepth) {
                    return DataCell(
                      SizedBox.expand(
                        child: Container(
                          color: tableController.fillingCells.contains(index)
                              ? Colors.lightGreen
                              : tableController.staticCells.contains(index)
                                  ? Colors.yellow
                                  : Colors.transparent,
                          child: InkWell(
                              onTap: () {
                                setState(() => handleTap(index));
                              },
                              onLongPress: () {
                                setState(() {
                                  handleTopToBottom(index);
                                });
                              },
                              child: Text(c.value)),
                        ),
                      ),
                    );
                  } else {
                    return DataCell(
                      SizedBox.expand(
                        child: Container(
                          color: tableController.fillingCells.contains(index)
                              ? Colors.blue
                              : Colors.transparent,
                          child: Text(c.value),
                        ),
                      ),
                    );
                  }
                }).toList()))
            .toList());
  }

  void handleTap(int index) {
    if (tableController.staticCells.contains(index)) {
      tableController.staticCells.remove(index);
    } else {
      tableController.staticCells.add(index);
    }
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
      tableController.staticCells.add(index + i);
    }
  }

  void handleRightToLeft(int index, int rowKey) {
    for (var i = index; i > index - rowKey - 1; i--) {
      tableController.staticCells.add(i);
    }
  }

  void handleTopToBottom(int index) {
    List<String> _iterableTable = expandTable();

    tableController.staticCells.addAll(_iterableTable
        .asMap()
        .entries
        .toList()
        .everyNth(widget.columnLength, index)
        .map((e) => e.key)
        .toList());
  }

  void handleBottomToTop(int index) {
    List<String> _iterableTable = expandTable();

    tableController.staticCells.addAll(_iterableTable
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
