import 'package:flutter/material.dart';


class LiveDataTable<T> extends StatefulWidget {
  final dynamic fixedCornerCell;
  final List<List<DataCell>> subTable;
  final List<dynamic>? fillingInCells;
  final List<dynamic>? fixedRowCells;
  final List<dynamic>? fixedColCells;


  final Widget Function(dynamic data) cellBuilder;
  final double fixedColWidth;
  final double cellWidth;
  final double cellHeight;
  final double cellMargin;
  final double cellSpacing;

  LiveDataTable({
    this.fixedCornerCell,
    required this.subTable,
    required this.cellBuilder,
    this.fillingInCells,
    this.fixedRowCells,
    this.fixedColCells,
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
  var _rowsCells = [];
  var _fixedColCells = [];
  var _fixedRowCells = [];

  @override
  void initState() {
    super.initState();

    _rowsCells = widget.subTable;
    _fixedRowCells = widget.fixedRowCells ?? [];
    _fixedColCells = widget.fixedColCells ?? [];

    _subTableXController.addListener(() {
      _rowController.jumpTo(_subTableXController.position.pixels);
    });
    _subTableYController.addListener(() {
      _columnController.jumpTo(_subTableYController.position.pixels);
    });
  }

  Widget _buildChild(double width, dynamic data) => SizedBox(
      width: width, child: widget.cellBuilder.call(data));

  Widget _buildFixedCol() => _fixedColCells.isEmpty
      ? SizedBox.shrink()
      : Material(
          color: Colors.lightBlueAccent,
          child: DataTable(
              horizontalMargin: widget.cellMargin,
              columnSpacing: widget.cellSpacing,
              headingRowHeight: widget.cellHeight,
              dataRowHeight: widget.cellHeight,
              columns: [
                DataColumn(
                    label:
                        _buildChild(widget.fixedColWidth, _fixedColCells.first))
              ],
              rows: _fixedColCells
                  .sublist(_fixedRowCells.isEmpty ? 1 : 0)
                  .map((c) => DataRow(
                      cells: [DataCell(_buildChild(widget.fixedColWidth, c))]))
                  .toList()),
        );

  Widget _buildFixedRow() => _fixedRowCells.isEmpty
      ? SizedBox.shrink()
      : Material(
          color: Colors.greenAccent,
          child: DataTable(
              horizontalMargin: widget.cellMargin,
              columnSpacing: widget.cellSpacing,
              headingRowHeight: widget.cellHeight,
              dataRowHeight: widget.cellHeight,
              columns: _fixedRowCells
                  .map((c) =>
                      DataColumn(label: _buildChild(widget.cellWidth, c)))
                  .toList(),
              rows: []),
        );

  Widget _buildSubTable() => Material(
      color: Colors.lightGreenAccent,
      child: DataTable(
          horizontalMargin: widget.cellMargin,
          columnSpacing: widget.cellSpacing,
          headingRowHeight: widget.cellHeight,
          dataRowHeight: widget.cellHeight,
          columns: widget.subTable.first
              .map((c) => DataColumn(
                      label: SizedBox(
                    width: widget.cellWidth,
                    child: c.child,
                  )))
              .toList(),
          rows: widget.subTable
              .sublist(_fixedRowCells.isEmpty ? 1 : 0)
              .map((row) =>
                  DataRow(cells: row.map((c) => c).toList()))
              .toList()));

  Widget _buildCornerCell() => _fixedColCells.isEmpty || _fixedRowCells.isEmpty
      ? SizedBox.shrink()
      : Material(
          color: Colors.amberAccent,
          child: DataTable(
              horizontalMargin: widget.cellMargin,
              columnSpacing: widget.cellSpacing,
              headingRowHeight: widget.cellHeight,
              dataRowHeight: widget.cellHeight,
              columns: [
                DataColumn(
                    label: _buildChild(
                        widget.fixedColWidth, widget.fixedCornerCell))
              ],
              rows: []),
        );

  // @override
  // void initState() {
  //   super.initState();
  //   _subTableXController.addListener(() {
  //     _rowController.jumpTo(_subTableXController.position.pixels);
  //   });
  //   _subTableYController.addListener(() {
  //     _columnController.jumpTo(_subTableYController.position.pixels);
  //   });
  // }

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
              child: _buildFixedCol(),
            ),
            Flexible(
              child: SingleChildScrollView(
                controller: _subTableXController,
                scrollDirection: Axis.horizontal,
                child: SingleChildScrollView(
                  controller: _subTableYController,
                  
                  scrollDirection: Axis.vertical,
                  child: _buildSubTable(),
                ),
              ),
            ),
          ],
        ),
        Row(
          children: <Widget>[
            _buildCornerCell(),
            Flexible(
              child: SingleChildScrollView(
                controller: _rowController,
                scrollDirection: Axis.horizontal,
                physics: NeverScrollableScrollPhysics(),
                child: _buildFixedRow(),
              ),
            ),
          ],
        ),
      ],
    );
  }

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
}
