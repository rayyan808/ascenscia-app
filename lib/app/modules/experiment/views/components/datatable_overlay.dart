import 'package:ascenscia/app/data/models/table_model.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DataTableOverlay extends StatefulWidget {
  final TableModel tableModel;

  DataTableOverlay({required this.tableModel}); // Constructor to accept matrix

  @override
  State<DataTableOverlay> createState() => _DataTableOverlayState();
}

class _DataTableOverlayState extends State<DataTableOverlay> {
  final ExperimentController experimentController =
      Get.find<ExperimentController>();

  Widget createTable() {
    TableModel tableModel = widget.tableModel;
    List<dynamic> matrix = tableModel.matrix;
    print(matrix);
    List<TableRow> rows =
        tableModel.getRows().map((r) => createRow(r)).toList();
    return Container(child: Table(border: TableBorder.all(), children: rows));
  }

  TableRow createRow(List<dynamic> row) {
    List<Padding> cells = [];
    row.forEach((cell) {
      cells.add(Padding(
          padding: const EdgeInsets.all(5),
          child: Center(child: Text(cell.toString()))));
    });
    return TableRow(children: cells);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.black.withOpacity(0.7),
        body: Container(
            child: Center(
                child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: Theme.of(context).colorScheme.surface),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        height: 20,
                      ),
                      SizedBox(
                        height: 20,
                      ),
                      SingleChildScrollView(
                          scrollDirection: Axis.vertical,
                          child: Container(
                            child: createTable(),
                          )),
                      SizedBox(
                        height: 20,
                      ),
                      Row(
                        children: [
                          Expanded(
                              child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              shadowColor: Colors.transparent,
                              backgroundColor:
                                  Theme.of(context).colorScheme.shadow,
                            ),
                            onPressed: () {
                              Get.back();
                            },
                            child: Text(
                              "Back".toUpperCase(),
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                          )),
                        ],
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
        ))));
  }
}
