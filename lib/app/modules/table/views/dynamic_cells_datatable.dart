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
        columns: _headers
            .asMap()
            .entries
            .map((e) => DataColumn(
                    // TODO: Check if I should use InkWell or gesture detector
                    label: Container(
                  color: _selected.contains(e.key)
                      ? Colors.lightGreen
                      : Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      setState(() => handleTap(e.key));
                      print(_selected);
                      print('tap');
                    },
                    onLongPress: () {
                      setState(() {
                        handleLongPress(e.key, 0);
                      });
                      print('longPress');
                    },
                    child: Text(e.value),
                  ),
                )))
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
                        child: Text(c.value),
                      ),
                    ),
                  );
                }).toList()))
            .toList());
  }

  void handleTap(int index) {
    _selected.contains(index) ? _selected.remove(index) : _selected.add(index);
  }

  void handleLongPress(int index, int? rowIndex) {
    print(index);
    for (var i = 0; i < widget.columnLength - index; i++) {
      _selected.add(index + i);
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
