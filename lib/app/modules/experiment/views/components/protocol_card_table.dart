import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/models/table_model.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/services/platform_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/utilities/hex_color.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProtocolCardTable extends StatefulWidget {
  const ProtocolCardTable({super.key, this.tableModel, this.isActive});
  final bool? isActive;
  final TableModel? tableModel;

  @override
  State<ProtocolCardTable> createState() => _ProtocolCardTableState();
}

class _ProtocolCardTableState extends State<ProtocolCardTable> {
  ExperimentController experimentController = Get.find<ExperimentController>();
  PlatformService platformService = Get.find<PlatformService>();
  TableModel? tableModel;
  List<String> headers = [];
  List<List<String>> rows = [];

  @override
  void initState() {
    super.initState();
    tableModel = widget.tableModel!;
    headers = List<String>.from(widget.tableModel!.matrix[0]);
    rows = tableModel!.matrix
        .sublist(1)
        .map((row) => List<String>.from(row))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ExperimentController>(
          builder: (controller) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 10,), SingleChildScrollView(
        scrollDirection: Axis.horizontal, // Horizontal scrolling
        child: GestureDetector(
          onLongPress: () async {
            if(widget.isActive == true){
              await controller.openTable(widget.tableModel!, true, false);
              await platformService.stopProtocolMode();
            } else{
              debugPrint("only open tables that are in the active protocol step");
            }
          },
          child: Container(
            constraints: BoxConstraints(maxHeight: 200),
            child: SingleChildScrollView(
              scrollDirection: Axis.vertical, // Vertical scrolling
              child: 
                  DataTable(
                   border: TableBorder.all(color: Colors.black),
                   headingRowColor: MaterialStateProperty.all(HexColor("#f7f7f7")),
                   dataRowColor: MaterialStateProperty.all(Colors.white),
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
                  ))))),
                  Padding(
                            padding: const EdgeInsets.only(top: 10),
                              child: Container(
                                  height: 24,
                                  // padding: EdgeInsets.all(5),
                                  decoration: BoxDecoration(
                                      color: widget.tableModel!.serverState ==
                                                          TableModelServerState
                                                              .sent
                                          ? Colors.green
                                          : widget.tableModel!.serverState ==
                                                          TableModelServerState
                                                              .failed
                                              ? UiConstants.redAccent
                                              : widget.tableModel!.serverState ==
                                                          TableModelServerState
                                                              .editedNotSent
                                                  ? UiConstants.redAccent
                                                  : widget.tableModel!.serverState ==
                                                          TableModelServerState
                                                              .editedSent
                                                      ? Colors.green
                                                      : UiConstants
                                                          .informationTextColor,
                                      borderRadius: BorderRadius.circular(5)),
                                  child: Center(
                                    widthFactor: 1.2,
                                    child: Text(
                                      widget.tableModel!.serverState ==
                                                          TableModelServerState
                                                              .sent
                                          ? "Table synced"
                                          : widget.tableModel!.serverState ==
                                                          TableModelServerState
                                                              .failed
                                              ? "Table syncing failed"
                                              : widget.tableModel!.serverState ==
                                                          TableModelServerState
                                                              .editedNotSent
                                                  ? "Table edited, not synced"
                                                  : widget.tableModel!.serverState ==
                                                          TableModelServerState
                                                              .editedSent
                                                      ? "Table edited, synced"
                                                      : "Table in sync with ELN",
                                      style: Theme.of(context).textTheme.displayLarge!.copyWith(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                                    ),
                                  )),
                            ),
            ])
              );
  }
}
