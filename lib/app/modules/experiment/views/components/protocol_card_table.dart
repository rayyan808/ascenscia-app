import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/models/table_model.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/services/platform_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';

class ProtocolCardTable extends StatefulWidget {
  final ExperimentController experimentController;
  final PlatformService platformService;
  final bool? isActive;
  final TableModel? tableModel;

  const ProtocolCardTable(
      {super.key,
      this.tableModel,
      this.isActive,
      required this.experimentController,
      required this.platformService});

  @override
  State<ProtocolCardTable> createState() => _ProtocolCardTableState();
}

class _ProtocolCardTableState extends State<ProtocolCardTable> {
  TableModel? tableModel;
  List<String> headers = [];
  List<List<String>> rows = [];
  late ExperimentController experimentController;
  late PlatformService platformService;

  @override
  void initState() {
    tableModel = widget.tableModel!;
    headers = List<String>.from(widget.tableModel!.matrix[0]);
    print("HEADERS");
    print(headers);
    rows = tableModel!.matrix
        .sublist(1)
        .map((row) => List<String>.from(row))
        .toList();
    experimentController = widget.experimentController;
    platformService = widget.platformService;

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Builder(
        builder: (context) =>
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(
                height: 10,
              ),
              SingleChildScrollView(
                  scrollDirection: Axis.horizontal, // Horizontal scrolling
                  child: GestureDetector(
                      onLongPress: () async {
                        if (widget.isActive == true) {
                          experimentController.openProtocolStepTable();
                        } else {
                          debugPrint(
                              "only open tables that are in the active protocol step");
                        }
                      },
                      child: Container(
                          constraints: BoxConstraints(maxHeight: 200),
                          child: SingleChildScrollView(
                              scrollDirection:
                                  Axis.vertical, // Vertical scrolling
                              child: DataTable(
                                border: TableBorder.all(color: Theme.of(context).colorScheme
                                                    .onBackground),
                                headingRowColor:
                                    MaterialStateProperty.resolveWith(
                                        (states) => Theme.of(context)
                                            .colorScheme
                                            .onSecondary),
                                dataRowColor: MaterialStateProperty.resolveWith(
                                    (states) => Theme.of(context)
                                        .colorScheme
                                        .onSecondary),
                                columns: headers
                                    .map((header) => DataColumn(
                                          label: Text(header),
                                        ))
                                    .toList(),
                                rows: rows
                                    .map(
                                      (row) => DataRow(
                                        color:
                                            MaterialStateProperty.resolveWith(
                                                (states) => Theme.of(context)
                                                    .colorScheme
                                                    .onSecondary),
                                        cells: row
                                            .map((cell) => DataCell(Text(
                                                  cell,
                                                  style: TextStyle(
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .onBackground),
                                                )))
                                            .toList(),
                                      ),
                                    )
                                    .toList(),
                              ))))),
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Container(
                    height: 24,
                    // padding: EdgeInsets.all(5),
                    decoration: BoxDecoration(
                        color: widget.tableModel!.serverState ==
                                TableModelServerState.sent
                            ? Colors.green
                            : widget.tableModel!.serverState ==
                                    TableModelServerState.failed
                                ? UiConstants.redAccent
                                : widget.tableModel!.serverState ==
                                        TableModelServerState.editedNotSent
                                    ? UiConstants.redAccent
                                    : widget.tableModel!.serverState ==
                                            TableModelServerState.editedSent
                                        ? Colors.green
                                        : UiConstants.informationTextColor,
                        borderRadius: BorderRadius.circular(5)),
                    child: Center(
                      widthFactor: 1.2,
                      child: Text(
                        widget.tableModel!.serverState ==
                                TableModelServerState.sent
                            ? "Table synced"
                            : widget.tableModel!.serverState ==
                                    TableModelServerState.failed
                                ? "Table syncing failed"
                                : widget.tableModel!.serverState ==
                                        TableModelServerState.editedNotSent
                                    ? "Table edited, not synced"
                                    : widget.tableModel!.serverState ==
                                            TableModelServerState.editedSent
                                        ? "Table edited, synced"
                                        : "Table in sync with ELN",
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color:
                                    Theme.of(context).colorScheme.background),
                      ),
                    )),
              ),
            ]));
  }
}
