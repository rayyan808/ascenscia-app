import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';

class DataTableOverlay extends StatefulWidget {
  final ExperimentController experimentController = Get.find<ExperimentController>();
  final columnLength = 4;
  final tableData = ["Test head1", "Test head2", "Test head 3", "Test head 4", "1", "1", "1", "1", "1", "1", "1", "1", "1", "1", "1", "1"];

  @override
  State<DataTableOverlay> createState() => _DataTableOverlayState();
}

class  _DataTableOverlayState extends State<DataTableOverlay>{

  final controllers = List.generate(16, (i) => TextEditingController());
  final focusnodes = List.generate(16, (i) => FocusNode());
  int selectedIndex = 0;


  Widget buildDataTable() {
    List<DataRow> rows = [];

    // Calculate the number of rows based on the number of elements in tableData
    int rowCount = widget.tableData.length ~/ 4;
    print(widget.tableData.length);

    

    // Build the DataRow widgets
    for (int i = 0; i < rowCount; i++) {
      List<DataCell> cells = [];
      for (int j = 0; j < 4; j++) {
        var key = "$i,$j";
        controllers[i * 4 + j].text =  widget.tableData[i * 4 + j];
        cells.add(DataCell(
            TextFormField(
              controller: controllers[i * 4 + j],
              focusNode: focusnodes[i * 4 + j],
              ),            
         ));
      }
      rows.add(DataRow(cells: cells));
    }

    // Build the DataTable
    return InteractiveViewer(
      constrained: false,
      child: DataTable(
      columns: [
        DataColumn(label: Text('')),
        DataColumn(label: Text('')),
        DataColumn(label: Text('')),
        DataColumn(label: Text('')),
      ],
      rows: rows,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.7),
      body: Container(child: Center(child:  SingleChildScrollView( child: Padding(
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
                      height: 300,
                      child:
                         buildDataTable(),
                    )
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Row(
                    children: [
                      Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                               shadowColor: Colors.transparent,
                              backgroundColor: Theme.of(context).colorScheme.shadow,
                            ),
                            onPressed: () {
                              Get.back();
                            },
                            child: Text(
                              "Back".toUpperCase(),
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                          )),
                          SizedBox(width: 5,),
                           Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                               shadowColor: Colors.transparent,
                              backgroundColor: Theme.of(context).colorScheme.shadow,
                            ),
                            onPressed: () {
                              //focusnodes[4].requestFocus();
                              selectedIndex = selectedIndex + 1;
                              controllers[selectedIndex].text = "blah";
                            },
                            child: Text(
                              "Test".toUpperCase(),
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
      ),)
    )));
  }
}

