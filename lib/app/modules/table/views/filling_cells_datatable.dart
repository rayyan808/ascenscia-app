import 'package:flutter/material.dart';

class FillingCellsDatatable extends StatefulWidget {
  final List<List<String>> table;
  final int columnLength;
  final TableDirection tableDirection;

  const FillingCellsDatatable(
      {super.key,
      required this.table,
      required this.columnLength,
      required this.tableDirection});

  @override
  State<FillingCellsDatatable> createState() => _FillingCellsDatatableState();
}

class _FillingCellsDatatableState extends State<FillingCellsDatatable> {
  List<String> _headers = [];
  List<List<String>> _table = [];
  List<int> _selected = [];

  @override
  void initState() {
    super.initState();
    _headers = getHeaders();
    _table = getSubtable();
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
                        _selected = handleTap(index);
                      });
                    },
                    onDoubleTap: () {},
                    onLongPress: () {
                      setState(() {
                        _selected = handleLongPress(index);
                      });
                    },
                  );
                }).toList()))
            .toList());
  }

  List<int> handleTap(int index) {
    if (_selected.contains(index)) {
      _selected.remove(index);
    } else {
      _selected.add(index);
    }
    return _selected;
  }

  List<int> handleLongPress(int index) {
    if (TableDirection.leftToRight == widget.tableDirection) {
      for (var i = 0; i < widget.columnLength - 1; i++) {
        _selected.add(index + i);
      }
    } else if (TableDirection.topToBottom == widget.tableDirection) {
      List<String> _iterableTable =
          _table.expand((element) => element).toList();

      _selected.addAll(_iterableTable
          .asMap()
          .entries
          .toList()
          .everyNth(4, index)
          .map((e) => e.key)
          .toList());
    }

    return _selected;
  }

  List<List<String>> getSubtable() {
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
  topToBottom;
}

extension X<T> on List<T> {
  List<T> everyNth(int n, int index) =>
      [for (var i = index; i < this.length; i += n) this[i]];
}
