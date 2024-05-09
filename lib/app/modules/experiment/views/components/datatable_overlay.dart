import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/experiment/views/components/live_datatable/datatable.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DataTableOverlay extends StatefulWidget {
  final ExperimentController experimentController =
      Get.find<ExperimentController>();

  // Mock data - expected to be received from the backend / previous steps in the process
  final columnLength = 4;
  final tableData = [
    "Samples",
    "PH",
    "Height",
    "Weight",
    "Sample 1",
    "4",
    "8",
    "2",
    "Sample 2",
    "3",
    "8",
    "5",
    "Sample 3",
    "3",
    "8",
    "5",
    "Sample 4",
    "3",
    "8",
    "5",
  ];
  final fillingInCells = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11];

  @override
  State<DataTableOverlay> createState() => _DataTableOverlayState();
}

class _DataTableOverlayState extends State<DataTableOverlay>
    with SingleTickerProviderStateMixin {
  final controllers = List.generate(20, (i) => TextEditingController());
  final focusnodes = List.generate(20, (i) => FocusNode());
  final _transformationController = new TransformationController();
  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    selectedIndex = widget.fillingInCells[0];
  }

  Widget buildDataTable() {
    List<List<String>> rows = [];
    // Calculate the number of rows based on the number of elements in tableData
    int rowCount = widget.tableData.length ~/ 4;
    // Build the DataRow widgets
    for (int i = 0; i < rowCount; i++) {
      List<String> cells = [];
      for (int j = 0; j < widget.columnLength; j++) {
        cells.add(widget.tableData[i * widget.columnLength + j]);
      }
      rows.add(cells);
    }

    return InteractiveViewer(
      transformationController: _transformationController,
      constrained: true,
      child: LiveDataTable(
        table: rows,
        selectedIndex: selectedIndex,
        fillingInCells: widget.fillingInCells,
        onIndexChanged: _handleIndexChange,
        columnLength: widget.columnLength,
        selectedIndexCallback: (value) {
          print(value);
          selectedIndex = value;
        },
      ),
    );
  }

  void _handleIndexChange(int newValue) {
    selectedIndex = newValue;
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
                            height: 300,
                            child: buildDataTable(),
                          ),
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
                            SizedBox(
                              width: 5,
                            ),
                            Expanded(
                                child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                shadowColor: Colors.transparent,
                                backgroundColor:
                                    Theme.of(context).colorScheme.shadow,
                              ),
                              onPressed: () {
                                setState(() {
                                  if (selectedIndex <
                                      widget.fillingInCells.length - 1) {
                                    selectedIndex = selectedIndex + 1;
                                  }
                                });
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
            ),
          ),
        ),
      ),
    );
  }
}
