import 'package:flutter/material.dart';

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
