import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/experiment/views/components/live_datatable.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DataTableOverlay extends StatefulWidget {
  final ExperimentController experimentController =
      Get.find<ExperimentController>();
  final columnLength = 4;
  final tableData = [
    "Samples",
    "PH",
    "Weight",
    "Height",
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
  final fillingInCells = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10];
  @override
  State<DataTableOverlay> createState() => _DataTableOverlayState();
}

class _DataTableOverlayState extends State<DataTableOverlay>
    with SingleTickerProviderStateMixin {
  final controllers = List.generate(20, (i) => TextEditingController());
  final focusnodes = List.generate(20, (i) => FocusNode());

  final _transformationController = new TransformationController();
  int selectedIndex = 0;

  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    selectedIndex = widget.fillingInCells[0];
    _animationController =
        AnimationController(vsync: this, duration: Duration(milliseconds: 500));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    // Step 4: Update the UI when focus changes
    setState(() {
      // You can update any state variables here based on focus changes
    });
  }

  // Example function to pan to a specific offset with animation
  void animateToOffset(Offset offset) {
    _animationController.reset();
    _transformationController.value = Matrix4.identity();
    _animationController.animateTo(
      1.0,
      curve: Curves.easeInOut,
    );
    _transformationController.value = Matrix4.identity()
      ..translate(offset.dx, offset.dy);
  }

  Widget buildDataTable() {
    List<List<String>> rows = [];

    // Calculate the number of rows based on the number of elements in tableData
    int rowCount = widget.tableData.length ~/ 4;
    // print(widget.tableData.length);

    // Build the DataRow widgets
    for (int i = 0; i < rowCount; i++) {
      List<String> cells = [];

      for (int j = 0; j < 4; j++) {
        // var key = "$i,$j";
        controllers[i * 4 + j].text = widget.tableData[i * 4 + j];
        int currentCellIndex = i * 4 + j;
        focusnodes[i * 4 + j].addListener(_onFocusChange);
        // print(currentCellIndex);
        // print(selectedIndex);
        cells.add(widget.tableData[i * 4 + j]);

        // cells.add(DataCell(
        //   SizedBox.expand(
        //     child: Container(
        //       //padding: const EdgeInsets.symmetric(horizontal: 10),
        //       color: widget.fillingInCells.contains(currentCellIndex)
        //           ? Colors.lightGreen
        //           : Colors.transparent,
        //       child: TextFormField(
        //         decoration: InputDecoration(
        //             fillColor: focusnodes[i * 4 + j].hasFocus
        //                 ? Colors.green
        //                 : Colors.transparent),
        //         controller: controllers[i * 4 + j],
        //         focusNode: focusnodes[i * 4 + j],
        //       ),
        //     ),
        //   ),
        // ));
      }
      rows.add(cells);
    }

    final _fixedColCells = [
      "Sample 1",
      "Sample 2",
      "Sample 3",
      "Sample 4",
      "Sample 5",
    ];

    final _headers = ["PH", "Weight", "Volume", "Height"];

    // Build the DataTable
    return InteractiveViewer(
        transformationController: _transformationController,
        constrained: true,
        child: LiveDataTable(
          table: rows,
          cornerCell: 'Samples',
          selectedIndex: selectedIndex,
          fillingInCells: widget.fillingInCells,
          onIndexChanged: _handleIndexChange,
          selectedIndexCallback: (value) {
            selectedIndex = value;
          },
          // selectedIndexCallback: () {
          //   print(selectedIndex);
          //   return selectedIndex;

          // },
          // headers: _headers,
          // rowHeaders: _fixedColCells,
          cellBuilder: (data) {
            return Text('$data', style: TextStyle(color: Colors.red));
          },
        )
        //   child: DataTable(
        //     horizontalMargin: 0,
        //     columnSpacing: 0,
        //      border: TableBorder.all(
        //         width: 3.0,
        //         color: Colors.black),
        //   columns: [
        //     DataColumn(label: Text('')),
        //     DataColumn(label: Text('')),
        //     DataColumn(label: Text('x')),
        //     DataColumn(label: Text('')),
        //   ],
        //   rows: rows,
        // )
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
                              //focusnodes[4].requestFocus();
                              // animateToOffset(Offset(-200, 0));
                              setState(() {
                                if (selectedIndex <
                                    widget.fillingInCells.length) {
                                  selectedIndex = selectedIndex + 1;
                                  // focusnodes[selectedIndex].requestFocus();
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
        ))));
  }
}
