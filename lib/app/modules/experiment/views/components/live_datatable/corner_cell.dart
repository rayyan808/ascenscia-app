import 'package:flutter/material.dart';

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
      color: Theme.of(context).colorScheme.background,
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