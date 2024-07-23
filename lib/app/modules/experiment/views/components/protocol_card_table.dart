import 'package:ascenscia/app/data/models/table_model.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProtocolCardTable extends StatefulWidget {
  const ProtocolCardTable({super.key, this.tableModel});

  final TableModel? tableModel;

  @override
  State<ProtocolCardTable> createState() => _ProtocolCardTableState();
}

class _ProtocolCardTableState extends State<ProtocolCardTable> {
  TableModel? tableModel;
  List<String> headers = [];
  List<List<String>> rows = [];

  @override
  void initState() {
    super.initState();
    tableModel = widget.tableModel!;
    headers = tableModel?.matrix.first;
    rows = tableModel?.matrix
            .sublist(1)
            .map((row) => List<String>.from(row))
            .toList() ??
        [];
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
        scrollDirection: Axis.horizontal, // Horizontal scrolling
        child: GestureDetector(
          onLongPress: () {
            Get.toNamed(Routes.TABLE,
                arguments: [widget.tableModel, false, true]);
          },
          child: Container(
            constraints: BoxConstraints(maxHeight: 200),
            child: SingleChildScrollView(
              scrollDirection: Axis.vertical, // Vertical scrolling
              child: DataTable(
                columns: headers
                    .map((header) => DataColumn(label: Text(header)))
                    .toList(),
                rows: rows
                    .map(
                      (row) => DataRow(
                        cells: row.map((cell) => DataCell(Text(cell))).toList(),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
        ));
  }
}
