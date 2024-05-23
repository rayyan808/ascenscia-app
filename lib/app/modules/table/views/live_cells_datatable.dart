import 'package:ascenscia/app/modules/table/controllers/table_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

// TODO: turn these Datatables into Single Widget
class LiveCellsDatatable extends StatefulWidget {
  final int selectedIndex;
  final Function(int int) selectedIndexCallback;
  const LiveCellsDatatable({
    super.key,
    this.selectedIndex = 0,
    required this.selectedIndexCallback,
  });

  @override
  State<LiveCellsDatatable> createState() => _LiveCellsDatatableState();
}

class _LiveCellsDatatableState extends State<LiveCellsDatatable> {
  TableController tableController = Get.find<TableController>();
  List<String> _headers = [];
  List<List<String>> _table = [];
  int _selectedIndex = 0;
  late List<TextEditingController> _controllers;
  late List<FocusNode> _focusnodes;

  @override
  void initState() {
    super.initState();
    _headers = tableController.getHeaders();
    _table = tableController.table;
    _selectedIndex = tableController.fillingCells[0];

    // Generate focusnodes & controllers
    _focusnodes =
        List.generate(_table.length * _table.first.length, (i) => FocusNode());
    _controllers = List.generate(
        _table.length * _table.first.length, (i) => TextEditingController());

    // TODO: move to tableController
    tableController.table.asMap().entries.map((row) {
      row.value.asMap().entries.map((c) {
        // Based on i * 4 + j
        int index = row.key * row.value.length + c.key;
        _controllers[index].text = c.value;
      }).toList();
    }).toList();

    for (var i = 0; i < _focusnodes.length; i++) {
      _focusnodes[i].addListener(_requestFocus);
    }
  }

  @override
  void didUpdateWidget(covariant LiveCellsDatatable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      _selectedIndex = widget.selectedIndex;
      _focusnodes[_selectedIndex].requestFocus();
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
        headingRowHeight: 20,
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
                        color: tableController.fillingCells.contains(index)
                            ? Colors.lightGreen
                            : tableController.dynamicCells.contains(index)
                                ? Colors.yellow
                                : tableController.staticCells.contains(index)
                                    ? Colors.blue
                                    : Colors.transparent,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: TextFormField(
                          style: TextStyle(color: Colors.black),
                          decoration: InputDecoration(
                              fillColor: _focusnodes[index].hasFocus
                                  ? Colors.green
                                  : Colors.transparent),
                          controller: _controllers[index],
                          enabled: tableController.fillingCells.contains(index),
                          focusNode: _focusnodes[index],
                          onChanged: (value) {
                            _controllers[_selectedIndex].text = value;
                          },
                          onTap: () {
                            setState(
                              () {
                                _selectedIndex = index;
                                widget.selectedIndexCallback(index);
                              },
                            );
                          },
                        ),
                      ),
                    ),
                  );
                }).toList()))
            .toList());
  }

  void _requestFocus() {
    setState(() {
      _focusnodes[_selectedIndex].requestFocus();
    });
  }
}
