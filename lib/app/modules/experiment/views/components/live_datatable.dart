import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';

class LiveDataTable<T> extends StatefulWidget {
  final dynamic cornerCell;
  final List<List<DataCell>> subTable;
  final List<dynamic>? fillingInCells;
  final List<dynamic>? headers;
  final List<dynamic>? rowHeaders;

  final Widget Function(dynamic data) cellBuilder;
  final double fixedColWidth;
  final double cellWidth;
  final double cellHeight;
  final double cellMargin;
  final double cellSpacing;

  LiveDataTable({
    this.cornerCell,
    required this.subTable,
    required this.cellBuilder,
    this.fillingInCells,
    this.headers,
    this.rowHeaders,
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

  var _fixedRowHeaders = [];
  var _fixedHeaders = [];

  @override
  void initState() {
    super.initState();

    _fixedHeaders = widget.headers ?? [];
    _fixedRowHeaders = widget.rowHeaders ?? [];

    _subTableXController.addListener(() {
      _rowController.jumpTo(_subTableXController.position.pixels);
    });
    _subTableYController.addListener(() {
      _columnController.jumpTo(_subTableYController.position.pixels);
    });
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
                      subTable: widget.subTable, rowCells: _fixedHeaders),
                ),
              ),
            ),
          ],
        ),
        Row(
          children: <Widget>[
            if (_fixedHeaders.isNotEmpty && _fixedRowHeaders.isNotEmpty) ...[
              CornerCell(
                text: widget.cornerCell,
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

class LiveSubTable extends StatelessWidget {
  final double cellWidth;
  final double cellHeight;
  final double cellMargin;
  final double cellSpacing;
  final List<dynamic> rowCells;
  final List<List<DataCell>> subTable;

  const LiveSubTable(
      {super.key,
      this.cellHeight = 70.0,
      this.cellWidth = 140.0,
      this.cellMargin = 20.0,
      this.cellSpacing = 20.0,
      required this.rowCells,
      required this.subTable});

  @override
  Widget build(BuildContext context) {
    return DataTable(
        horizontalMargin: cellMargin,
        columnSpacing: cellSpacing,
        headingRowHeight: cellHeight,
        dataRowMaxHeight: cellHeight,
        columns: rowCells
            .map((c) =>
                DataColumn(label: SizedBox(width: cellWidth, child: Text(''))))
            .toList(),
        rows: subTable
            .map((row) => DataRow(cells: row.map((c) => c).toList()))
            .toList());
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

  // Widget _buildChild(double width, dynamic data) =>
  //     SizedBox(width: width, child: widget.cellBuilder.call(data));


  // Widget _buildFixedColumnWidget() => _fixedColCells.isEmpty
  //     ? SizedBox.shrink()
  //     : DataTable(
  //         horizontalMargin: widget.cellMargin,
  //         columnSpacing: widget.cellSpacing,
  //         headingRowHeight: widget.cellHeight,
  //         dataRowMaxHeight: widget.cellHeight,
  //         columns: [DataColumn(label: _buildChild(widget.fixedColWidth, ''))],
  //         rows: _fixedColCells
  //             .map((c) => DataRow(
  //                 cells: [DataCell(_buildChild(widget.fixedColWidth, c))]))
  //             .toList());


  // Widget _buildFixedRow() => _fixedRowCells.isEmpty
  //     ? SizedBox.shrink()
  //     : DataTable(
  //         horizontalMargin: widget.cellMargin,
  //         columnSpacing: widget.cellSpacing,
  //         headingRowHeight: widget.cellHeight,
  //         dataRowMaxHeight: widget.cellHeight,
  //         columns: _fixedRowCells
  //             .map((c) => DataColumn(label: _buildChild(widget.cellWidth, c)))
  //             .toList(),
  //         rows: []);



  // List<dynamic> getFixedRowCells() {
  //   final _newRowCells = [];
  //   for (int i = 0; i < 4; i++) {
  //     // var key = "$i";
  //     _newRowCells.add(_rowsCells[i]);
  //   }
  //   return _newRowCells.first;
  // }

  // List<dynamic> getFixedColCells() {
  //   final _newColCells = [];
  //   for (var element in _rowsCells) {
  //     _newColCells.add(element);
  //   }
  //   return _newColCells.first;
  // }

  // // TODO: get the current row cells
  // List<dynamic> getRowCells() {
  //   final _newRowCells = [];
  //   for (var i = 0; i < _rowsCells.length; i++) {
  //     if (i >= 4) {
  //       _newRowCells.add(i);
  //     }
  //   }

  //   return _newRowCells.removeAt(0);
  // }

    // Widget _buildSubTable() => DataTable(
  //     horizontalMargin: widget.cellMargin,
  //     columnSpacing: widget.cellSpacing,
  //     headingRowHeight: widget.cellHeight,
  //     dataRowMaxHeight: widget.cellHeight,
  //     columns: _fixedRowCells
  //         .map((e) => DataColumn(
  //             label: Container(width: widget.cellWidth, child: Text(''))))
  //         .toList(),
  //     rows: widget.subTable
  //         .map((row) => DataRow(cells: row.map((c) => c).toList()))
  //         .toList());

  // Widget _buildCornerCell() => _fixedColCells.isEmpty || _fixedRowCells.isEmpty
  //     ? SizedBox.shrink()
  //     : DataTable(
  //         horizontalMargin: widget.cellMargin,
  //         columnSpacing: widget.cellSpacing,
  //         headingRowHeight: widget.cellHeight,
  //         dataRowMaxHeight: widget.cellHeight,
  //         columns: [
  //             DataColumn(
  //                 label:
  //                     _buildChild(widget.fixedColWidth, widget.fixedCornerCell))
  //           ],
  //         rows: []);