import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/modules/table/controllers/table_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LiveDatatable extends StatefulWidget {
  final int selectedIndex;
  final Function(int index)? onTap;

  const LiveDatatable({
    super.key,
    this.selectedIndex = 0,
    this.onTap,
  });

  @override
  State<LiveDatatable> createState() => _LiveDatatableState();
}

class _LiveDatatableState extends State<LiveDatatable> {
  TableController tableController = Get.find<TableController>();
  List<String> _headers = [];
  List<List<String>> _table = [];
  int _currentCell = 0;
  late List<TextEditingController> _controllers;
  late List<FocusNode> _focusnodes;

  @override
  void initState() {
    super.initState();
    _headers = tableController.getHeaders();
    _table = tableController.table;
    _currentCell = tableController.fillingCells.isNotEmpty
        ? tableController.fillingCells[0]
        : 0;

    // Generate focusnodes & controllers
    _focusnodes =
        List.generate(_table.length * _table.first.length, (i) => FocusNode());
    _controllers = List.generate(
        _table.length * _table.first.length, (i) => TextEditingController());

    tableController.table.asMap().entries.map((row) {
      row.value.asMap().entries.map((c) {
        // Based on i * 4 + j
        int index = row.key * row.value.length + c.key;
        _controllers[index].text = c.value;
      }).toList();
    }).toList();
  }

  @override
  void didUpdateWidget(covariant LiveDatatable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      _currentCell = widget.selectedIndex;
      _focusnodes[_currentCell].requestFocus();
    }
  }

  @override
  void dispose() {
    super.dispose();
    _controllers.forEach((element) => element.dispose());
    _focusnodes.forEach((element) => element.dispose());
  }

  @override
  Widget build(BuildContext context) {
    return DataTable(
        horizontalMargin: 0,
        headingRowHeight: 0,
        columnSpacing: 0,
        border: TableBorder.all(width: 1.0, color: Colors.black),
        columns: _headers
            .asMap()
            .entries
            .map((e) => DataColumn(label: Container()))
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
                        decoration: BoxDecoration(
                          color: checkColors(null, index),
                          border: null,
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Container(
                          child: TextFormField(
                              style: TextStyle(color: Colors.black),
                              decoration: InputDecoration(
                                  border: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  errorBorder: InputBorder.none,
                                  disabledBorder: InputBorder.none,
                                  fillColor: Colors.transparent),
                              controller: _controllers[index],
                              enabled:
                                  tableController.fillingCells.contains(index),
                              focusNode: _focusnodes[index],
                              onChanged: (value) {
                                _controllers[_currentCell].text = value;
                              },
                              onTap: () => widget.onTap != null
                                  ? widget.onTap!(index)
                                  : null
                              // () {
                              //   setState(
                              //     () {
                              //       _currentCell = index;
                              //       tableController.currentCell = index;
                              //       tableController.getCoordinates();
                              //       _focusnodes[index].requestFocus();
                              //     },
                              //   );
                              // },
                              ),
                        ),
                      ),
                    ),
                  );
                }).toList()))
            .toList());
  }

  Color checkColors(CellType? cellType, int index) {
    switch (cellType) {
      case CellType.fillingCell:
        return tableController.fillingCells.contains(index) == true
            ? Colors.lightGreen
            : Colors.transparent;
      case CellType.dynamicCell:
        return tableController.fillingCells.contains(index)
            ? Colors.lightGreen
            : tableController.dynamicCells.contains(index)
                ? Colors.yellow
                : Colors.transparent;
      case CellType.staticCell:
        return tableController.fillingCells.contains(index)
            ? Colors.lightGreen
            : tableController.dynamicCells.contains(index)
                ? Colors.yellow
                : tableController.staticCells.contains(index)
                    ? Colors.blue
                    : Colors.transparent;
      default:
        return _focusnodes[index].hasFocus
            ? Colors.green
            : tableController.fillingCells.contains(index)
                ? Colors.lightGreen
                : tableController.dynamicCells.contains(index)
                    ? Colors.yellow
                    : tableController.staticCells.contains(index)
                        ? Colors.blue
                        : Colors.transparent;
    }
  }
}
