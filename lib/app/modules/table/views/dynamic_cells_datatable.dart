import 'package:flutter/material.dart';

class DynamicCellsDatatable extends StatefulWidget {
  final List<List<String>> table;
  final int columnLength;
  final TableDirection tableDirection;

  const DynamicCellsDatatable(
      {super.key,
      required this.table,
      required this.columnLength,
      required this.tableDirection});

  @override
  State<DynamicCellsDatatable> createState() => _DynamicCellsDatatableState();
}

class _DynamicCellsDatatableState extends State<DynamicCellsDatatable> {
  List<String> _headers = [];
  List<List<String>> _table = [];
  List<int> _selected = [];

  @override
  void initState() {
    super.initState();
    _headers = getHeaders();
    _table = getTable();
    _selected = [];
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
                        color: _selected.contains(index)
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
                        // handleLongPress(index, c.key);
                      });
                    },
                  );
                }).toList()))
            .toList());
  }

  void handleTap(int index) {
    if (_selected.contains(index)) {
      _selected.remove(index);
    } else {
      _selected.add(index);
    }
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
