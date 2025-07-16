import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/modules/table/controllers/table_controller.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SelectionDatatable extends StatefulWidget {
  final TableController tableController;

  final CellType? cellType;
  final Function(int index)? onTap;
  final Function(int index, int rowIndex)? onLongPress;

  const SelectionDatatable(
      {super.key,
      this.cellType,
      this.onTap,
      this.onLongPress,
      required this.tableController});

  @override
  State<SelectionDatatable> createState() => _SelectionDatatableState();
}

class _SelectionDatatableState extends State<SelectionDatatable> {
  late TableController tableController;
  List<String> _headers = [];
  List<List<dynamic>> _table = [];

  @override
  void initState() {
    tableController = widget.tableController;
    _headers = tableController.getHeaders();  
    _table = tableController.tableMatrix;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
        value: tableController,
        child:
            Consumer<TableController>(builder: (context, tableController, _) {
          return DataTable(
              horizontalMargin: 0,
              headingRowHeight: 0,
              columnSpacing: 0,
              border: TableBorder.all(
                  width: 1.0,
                  color: Theme.of(context).colorScheme.onBackground),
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
                          onTap: () {
                            widget.onTap != null ? widget.onTap!(index) : null;
                          },
                          onLongPress: () {
                            widget.onLongPress != null
                                ? widget.onLongPress!(index, c.key)
                                : null;
                          },
                          SizedBox.expand(
                            child: Container(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 10, horizontal: 20),
                                child: Text(
                                  c.value,
                                  style: TextStyle(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onBackground),
                                ),
                                color: checkColors(widget.cellType, index)),
                          ),
                        );
                      }).toList()))
                  .toList());
        }));
  }

  Color checkColors(CellType? cellType, int index) {
    return tableController.fillingCells.contains(index)
        ? Color.fromARGB(100, 97, 212, 178)
        : tableController.guidanceCells.contains(index)
            ? UiConstants.primaryColor.withOpacity(0.4)
            : Theme.of(context).colorScheme.onSecondary;
  }
}
