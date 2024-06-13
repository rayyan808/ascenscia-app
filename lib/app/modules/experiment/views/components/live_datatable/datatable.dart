// import 'package:ascenscia/app/modules/experiment/views/components/live_datatable/corner_cell.dart';
// import 'package:ascenscia/app/modules/experiment/views/components/live_datatable/fixed_row_headers.dart';
// import 'package:ascenscia/app/modules/experiment/views/components/live_datatable/sub_datatable.dart';
// import 'package:ascenscia/app/modules/table/views/table_view.dart';
// import 'package:ascenscia/app/ui_constants.dart';
// import 'package:flutter/material.dart';

// class LiveDataTable<T> extends StatefulWidget {
//   final List<List<String>> table;
//   final List<int> fillingInCells;
//   final int columnLength;
//   final Function(int int) selectedIndexCallback;
//   final int selectedIndex;
//   final Function(int) onIndexChanged;

//   final double fixedColWidth;
//   final double cellWidth;
//   final double cellHeight;
//   final double cellMargin;
//   final double cellSpacing;

//   LiveDataTable({
//     required this.table,
//     required this.selectedIndexCallback,
//     required this.onIndexChanged,
//     required this.selectedIndex,
//     required this.fillingInCells,
//     required this.columnLength,
//     this.fixedColWidth = 100.0,
//     this.cellHeight = 70.0,
//     this.cellWidth = 140.0,
//     this.cellMargin = 20.0,
//     this.cellSpacing = 20.0,
//   });

//   @override
//   State<StatefulWidget> createState() => LiveDataTableState();
// }

// class LiveDataTableState<T> extends State<LiveDataTable<T>> {
// TableController tableController = Get.find<TableController>();

//   final _columnController = ScrollController();
//   final _rowController = ScrollController();
//   final _subTableYController = ScrollController();
//   final _subTableXController = ScrollController();

//   var _table = [];
//   List<List<String>> _subtable = [];
//   List<String> _fixedRowHeaders = [];
//   List<String> _fixedHeaders = [];
//   late String _cornerCell;
//   late int _selectedIndex;

//   @override
//   void initState() {
//     super.initState();
//     _table = widget.table;
//     _selectedIndex = widget.selectedIndex;

//     _cornerCell = getCornerCell();
//     // TODO: check if there are headers, else headers should be set to = []
//     _fixedHeaders = getFixedHeaders();
//     // TODO: check if there are row headers, else row headers should be set to = []
//     _fixedRowHeaders = getFixedRowHeaders();
//     _subtable = getSubtable();

//     _subTableXController.addListener(() {
//       _rowController.jumpTo(_subTableXController.position.pixels);
//     });
//     _subTableYController.addListener(() {
//       _columnController.jumpTo(_subTableYController.position.pixels);
//     });
//   }

//   @override
//   void didUpdateWidget(covariant LiveDataTable<T> oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     if (oldWidget.selectedIndex != widget.selectedIndex) {
//       _selectedIndex = widget.selectedIndex;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Stack(
//       children: <Widget>[
//         Row(
//           children: <Widget>[
//             SingleChildScrollView(
//               controller: _columnController,
//               scrollDirection: Axis.vertical,
//               physics: NeverScrollableScrollPhysics(),
//               child: FixedRowHeaders(rowHeaders: _fixedRowHeaders),
//             ),
//             Flexible(
//               child: SingleChildScrollView(
//                 controller: _subTableXController,
//                 scrollDirection: Axis.horizontal,
//                 child: SingleChildScrollView(
//                   controller: _subTableYController,
//                   scrollDirection: Axis.vertical,
//                   child: SubDataTable(
//                       subTable: _subtable,
//                       rowCells: _fixedHeaders,
//                       selectedIndex: _selectedIndex,
//                       selectedIndexCallback: (value) {
//                         widget.selectedIndexCallback(value);
//                       },
//                       fillingInCells: widget.fillingInCells),
//                 ),
//               ),
//             ),
//           ],
//         ),
//         Row(
//           children: <Widget>[
//             if (_fixedHeaders.isNotEmpty && _fixedRowHeaders.isNotEmpty) ...[
//               CornerCell(
//                 text: _cornerCell,
//               ),
//             ],
//             Flexible(
//               child: SingleChildScrollView(
//                 controller: _rowController,
//                 scrollDirection: Axis.horizontal,
//                 physics: NeverScrollableScrollPhysics(),
//                 child: FixedHeaders(rowCells: _fixedHeaders),
//               ),
//             ),
//           ],
//         ),
//       ],
//     );
//   }

//   List<String> getFixedHeaders() {
//     final List<List<String>> tableRows = [];
//     for (int i = 0; i < widget.columnLength; i++) {
//       tableRows.add(_table[i]);
//     }

//     return tableRows.first.sublist(1);
//   }

//   dynamic getCornerCell() {
//     return _table.first.first.toString();
//   }

//   List<String> getFixedRowHeaders() {
//     final List<String> _newRowCells = [];
//     for (var row in _table) {
//       _newRowCells.add(row.first);
//     }

//     return _newRowCells.sublist(1);
//   }

//   List<List<String>> getSubtable() {
//     final List<List<String>> _subtable = [];
//     final List<dynamic> _rowList = [];
//     for (var i = 1; i < tableController.table.length; i++) {
//       _rowList.add(_table[i]);
//     }

//     for (var i = 0; i < _rowList.length; i++) {
//       _subtable.add(_rowList[i]);
//     }

//     return _subtable.map((e) => e.sublist(1)).toList();
//   }
// }

// class FixedHeaders extends StatelessWidget {
//   final double cellWidth;
//   final double cellHeight;
//   final double cellMargin;
//   final double cellSpacing;
//   final List<dynamic> rowCells;

//   const FixedHeaders({
//     super.key,
//     this.cellHeight = 70.0,
//     this.cellWidth = 140.0,
//     this.cellMargin = 20.0,
//     this.cellSpacing = 20.0,
//     required this.rowCells,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Material(
//       color: UiConstants.backgroundColor,
//       child: DataTable(
//           horizontalMargin: cellMargin,
//           columnSpacing: cellSpacing,
//           headingRowHeight: cellHeight,
//           dataRowMaxHeight: cellHeight,
//           columns: rowCells
//               .map((c) =>
//                   DataColumn(label: SizedBox(width: cellWidth, child: Text(c))))
//               .toList(),
//           rows: []),
//     );
//   }
// }
