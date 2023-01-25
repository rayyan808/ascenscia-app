import 'package:elementa/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:elementa/app/modules/note/controllers/note_controller.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

class MetaOverlay extends StatefulWidget {
  NoteController noteController = Get.find<NoteController>();

  @override
  State<MetaOverlay> createState() => _MetaOverlayState();
}

class _MetaOverlayState extends State<MetaOverlay> {
  Widget createTable() {
    List<List> tableData = widget.noteController.wordTimeStampData;
    List<TableRow> rows = [];
    rows.add(createHeader(['Word', 'Starting time (ms)', 'Ending time (ms)']));
    tableData.forEach((row) {
      print(row);
      rows.add(createRow(row));
    });
    return Container(child: Table(border: TableBorder.all(), children: rows));
  }

  TableRow createHeader(List<dynamic> row) {
    List<Padding> cells = [];
    row.forEach((cell) {
      cells.add(Padding(
          padding: const EdgeInsets.all(5),
          child: Center(
              child: Text(
            cell.toString(),
            style: TextStyle(fontWeight: FontWeight.bold),
          ))));
    });
    return TableRow(children: cells);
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
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: Colors.white),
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
                              primary: UiConstants.secondaryColor,
                            ),
                            onPressed: () {
                              Get.back();
                            },
                            child: Text(
                              "Back".toUpperCase(),
                              style: Theme.of(context).textTheme.button,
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
        ));
  }
}
