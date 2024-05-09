import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';

class LiveDataTable<T> extends StatefulWidget {
  final dynamic cornerCell;
  final List<List<String>> table;
  final List<int>? fillingInCells;
  final Function(int int) selectedIndexCallback;
  final int? selectedIndex;
  final Function(int) onIndexChanged;

  final Widget Function(dynamic data) cellBuilder;
  final double fixedColWidth;
  final double cellWidth;
  final double cellHeight;
  final double cellMargin;
  final double cellSpacing;

  LiveDataTable({
    // TODO check what is required here
    this.selectedIndex,
    this.cornerCell,
    required this.table,
    required this.cellBuilder,
    this.fillingInCells,
    required this.selectedIndexCallback,
    required this.onIndexChanged,
    // this.headers,
    // this.rowHeaders,
    this.fixedColWidth = 100.0,
    this.cellHeight = 70.0,
    this.cellWidth = 140.0,
    this.cellMargin = 20.0,
    this.cellSpacing = 20.0,
  });

  @override
  State<StatefulWidget> createState() => LiveDataTableState();
}

class LiveDataTableState<T> extends State<LiveDataTable<T>> {
  final _columnController = ScrollController();
  final _rowController = ScrollController();
  final _subTableYController = ScrollController();
  final _subTableXController = ScrollController();

  var _table = [];
  List<List<String>> _subtable = [];
  List<String> _fixedRowHeaders = [];
  List<String> _fixedHeaders = [];
  // TODO: check if I used use String here
  late String _cornerCell;
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();

    _table = widget.table;
    _cornerCell = getCornerCell();

    _fixedHeaders = getFixedHeaders();
    _fixedRowHeaders = getFixedRowHeaders();
    _subtable = getSubtable();

    // TODO check if selected indexShould be required
    _selectedIndex = widget.selectedIndex ?? 0;

    _subTableXController.addListener(() {
      _rowController.jumpTo(_subTableXController.position.pixels);
    });
    _subTableYController.addListener(() {
      _columnController.jumpTo(_subTableYController.position.pixels);
    });
  }

  @override
  void didUpdateWidget(covariant LiveDataTable<T> oldWidget) {
    // TODO: implement didUpdateWidget
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      _selectedIndex = widget.selectedIndex ?? 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        Row(
          children: <Widget>[
            SingleChildScrollView(
              controller: _columnController,
              scrollDirection: Axis.vertical,
              physics: NeverScrollableScrollPhysics(),
              child: FixedRowHeaders(rowHeaders: _fixedRowHeaders),
            ),
            Flexible(
              child: SingleChildScrollView(
                controller: _subTableXController,
                scrollDirection: Axis.horizontal,
                child: SingleChildScrollView(
                  controller: _subTableYController,
                  scrollDirection: Axis.vertical,
                  child: LiveSubTable(
                      subTable: _subtable,
                      rowCells: _fixedHeaders,
                      selectedIndex: _selectedIndex,
                      selectedIndexCallback: (value) => widget.selectedIndexCallback(value),
                      fillingInCells: widget.fillingInCells ?? []),
                ),
              ),
            ),
          ],
        ),
        Row(
          children: <Widget>[
            if (_fixedHeaders.isNotEmpty && _fixedRowHeaders.isNotEmpty) ...[
              CornerCell(
                text: _cornerCell,
              ),
            ],
            Flexible(
              child: SingleChildScrollView(
                controller: _rowController,
                scrollDirection: Axis.horizontal,
                physics: NeverScrollableScrollPhysics(),
                child: FixedHeaders(rowCells: _fixedHeaders),
              ),
            ),
          ],
        ),
      ],
    );
  }

  List<String> getFixedHeaders() {
    final List<List<String>> tableRows = [];

    for (int i = 0; i < 4; i++) {
      tableRows.add(_table[i]);
    }

    for (var i = 0; i < tableRows.length; i++) {
      _fixedHeaders.add(tableRows[i].first);
    }
    _fixedHeaders.removeAt(0);
    return _fixedHeaders;
  }

  dynamic getCornerCell() {
    return _table.first.first.toString();
  }

  List<String> getFixedRowHeaders() {
    final List<String> _newRowCells = [];
    for (var row in _table) {
      _newRowCells.add(row.first);
    }
    _newRowCells.removeAt(0);

    return _newRowCells;
  }

  List<List<String>> getSubtable() {
    final List<List<String>> _subtable = [];
    final List<dynamic> _rowList = [];
    for (var i = 1; i < _table.length; i++) {
      _rowList.add(_table[i]);
    }

    for (var i = 0; i < _rowList.length; i++) {
      _rowList[i].removeAt(0);
      _subtable.add(_rowList[i]);
    }

    return _subtable;
  }
}

class FixedHeaders extends StatelessWidget {
  final double cellWidth;
  final double cellHeight;
  final double cellMargin;
  final double cellSpacing;
  final List<dynamic> rowCells;

  const FixedHeaders({
    super.key,
    this.cellHeight = 70.0,
    this.cellWidth = 140.0,
    this.cellMargin = 20.0,
    this.cellSpacing = 20.0,
    required this.rowCells,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: UiConstants.backgroundColor,
      child: DataTable(
          horizontalMargin: cellMargin,
          columnSpacing: cellSpacing,
          headingRowHeight: cellHeight,
          dataRowMaxHeight: cellHeight,
          columns: rowCells
              .map((c) =>
                  DataColumn(label: SizedBox(width: cellWidth, child: Text(c))))
              .toList(),
          rows: []),
    );
  }
}

class FixedRowHeaders extends StatelessWidget {
  final double cellWidth;
  final double cellHeight;
  final double cellMargin;
  final double cellSpacing;
  final List<dynamic> rowHeaders;

  const FixedRowHeaders({
    super.key,
    this.cellHeight = 70.0,
    this.cellWidth = 140.0,
    this.cellMargin = 20.0,
    this.cellSpacing = 20.0,
    required this.rowHeaders,
  });

  Widget build(BuildContext context) {
    return DataTable(
        horizontalMargin: cellMargin,
        columnSpacing: cellSpacing,
        headingRowHeight: cellHeight,
        dataRowMaxHeight: cellHeight,
        columns: [
          DataColumn(label: SizedBox(width: cellWidth, child: Text('')))
        ],
        rows: rowHeaders
            .map((c) => DataRow(
                cells: [DataCell(SizedBox(width: cellWidth, child: Text(c)))]))
            .toList());
  }
}

class LiveSubTable extends StatefulWidget {
  final double cellWidth;
  final double cellHeight;
  final double cellMargin;
  final double cellSpacing;
  final int? selectedIndex;
  final List<dynamic> fillingInCells;
  final List<dynamic> rowCells;
  final List<List<String>> subTable;
  final Function(int int) selectedIndexCallback;

  const LiveSubTable(
      {super.key,
      this.cellHeight = 70.0,
      this.cellWidth = 140.0,
      this.cellMargin = 20.0,
      this.cellSpacing = 20.0,
      this.selectedIndex,
      required this.selectedIndexCallback,
      required this.fillingInCells,
      required this.rowCells,
      required this.subTable});

  @override
  State<LiveSubTable> createState() => _LiveSubTableState();
}

class _LiveSubTableState extends State<LiveSubTable> {
  late List<TextEditingController> _controllers;
  late List<FocusNode> _focusnodes;
  
  @override
  void initState() {
    super.initState();
      _controllers = List.generate(
        widget.subTable.length * widget.subTable.first.length,
        (i) => TextEditingController());
     _focusnodes = List.generate(
        widget.subTable.length * widget.subTable.first.length,
        (i) => FocusNode());

  }

  @override
  void didUpdateWidget(covariant LiveSubTable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      _focusnodes[widget.selectedIndex!].requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
   
    return DataTable(
        horizontalMargin: widget.cellMargin,
        columnSpacing: widget.cellSpacing,
        headingRowHeight: widget.cellHeight,
        dataRowMaxHeight: widget.cellHeight,
        columns: widget.rowCells.map((c) {
          return DataColumn(
              label: SizedBox(width: widget.cellWidth, child: Text('')));
        }).toList(),
        rows: widget.subTable.asMap().entries.map((row) {
          return DataRow(
              cells: row.value.asMap().entries.map((c) {
            // Based on i * 4 + j
            int index = row.key * row.value.length + c.key;
            int _selectedIndex = 0;
            String value = c.value;

            _controllers[index].text = c.value;

            return DataCell(
              SizedBox.expand(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  color: widget.fillingInCells.contains(index)
                      ? Colors.lightGreen
                      : Colors.transparent,
                  child: TextFormField(
                    decoration: InputDecoration(
                        fillColor: _focusnodes[widget.selectedIndex ?? index].hasFocus
                            ? Colors.blue
                            : Colors.transparent),
                    controller: _controllers[index],
                    focusNode: _focusnodes[index],
                    onTap: () {

                      _focusnodes[widget.selectedIndex ?? index].requestFocus();
                      widget.selectedIndexCallback(index); 
                    },
                  ),
                ),
              ),
            );
          }).toList());
        }).toList());
  }
}

class CornerCell extends StatelessWidget {
  final String? text;
  final double cellWidth;
  final double cellHeight;
  final double cellMargin;
  final double cellSpacing;

  const CornerCell({
    super.key,
    this.text,
    this.cellHeight = 70.0,
    this.cellWidth = 140.0,
    this.cellMargin = 20.0,
    this.cellSpacing = 20.0,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: UiConstants.backgroundColor,
      child: DataTable(
          horizontalMargin: cellMargin,
          columnSpacing: cellSpacing,
          headingRowHeight: cellHeight,
          dataRowMaxHeight: cellHeight,
          rows: [],
          columns: [
            DataColumn(
                label: SizedBox(width: cellWidth, child: Text(text ?? ''))),
          ]),
    );
  }
}