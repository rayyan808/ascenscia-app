import 'package:flutter/material.dart';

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
      color: Theme.of(context).colorScheme.background,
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