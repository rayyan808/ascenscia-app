import 'dart:math';

import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/models/protocol_model.dart';
import 'package:ascenscia/app/data/models/table_model.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/experiment/views/components/protocol_card.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/utilities/hex_color.dart';
import 'package:ascenscia/app/widgets/app_state_handler.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

class ExperimentTab extends StatefulWidget {
  final ProtocolModel protocol;
  final int selectedProtocolStep;
  final bool emptyProtocol;
  final String api;
  final LoadingState loadingstate;
  final Function() getProtocols;
  final Function() overrideWakeword;
  final String experimentName;
  ExperimentTab(
      {required this.protocol,
      required this.api,
      required this.selectedProtocolStep,
      required this.loadingstate,
      required this.getProtocols,
      required this.emptyProtocol,
      required this.overrideWakeword,
      required this.experimentName});

  @override
  State<StatefulWidget> createState() {
    return _ExperimentTabWithState();
  }
}

class _ExperimentTabWithState extends State<ExperimentTab>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;
  late Animation<double> animation;
  ExperimentController experimentController = Get.find<ExperimentController>();
  double dragposition = 0;
  int millis = 500;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
        duration: const Duration(milliseconds: 200), vsync: this);

    controller.addListener(() {
      var x = setSide();
      setState(() {
        dragposition = animation.value;
        experimentController.isMultiView = x;
      });
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final angle = dragposition / 180 * pi;
    final transform = Matrix4.identity()
      ..setEntry(3, 2, 0.001)
      ..rotateY(angle);

    return Column(children: [
      // CHECK IF EMPTY PROTOCOL
      widget.emptyProtocol
          ? Expanded(
              flex: 7,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                // mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    height: 120,
                  ),
                  Container(
                      padding: EdgeInsets.all(5),
                      child: Icon(
                        Icons.list,
                        color: Theme.of(context).indicatorColor,
                        size: 40,
                      )),
                  SizedBox(
                    height: 20,
                  ),
                  Text(
                    widget.api == "SciNote"
                        ? "This protocol step does not contain checklists."
                        : "This experiment does not contain protocol steps.",
                    style: TextStyle(color: Theme.of(context).indicatorColor),
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  Text(
                    "You can still make notes!",
                    style: TextStyle(color: Theme.of(context).indicatorColor),
                  ),
                ],
              ))
          : Expanded(
              flex: 7,
              child: GestureDetector(
                  onHorizontalDragUpdate: (details) => {
                        setState(
                          () {
                            dragposition -= details.delta.dx;
                            dragposition %= 360;
                            experimentController.isMultiView = setSide();
                          },
                        )
                      },
                  onHorizontalDragEnd: (details) {
                    double end = experimentController.isMultiView
                        ? (dragposition > 180 ? 360 : 0)
                        : 180;
                    animation = Tween<double>(
                      begin: dragposition,
                      end: end,
                    ).animate(controller);

                    controller.forward(from: 0);
                  },
                  child: Transform(
                      transform: transform,
                      alignment: Alignment.center,
                      child: experimentController.isMultiView
                          ? Column(
                              children: [
                                Expanded(
                                  child: Container(
                                    padding: EdgeInsets.all(20),
                                    child: Column(
                                      children: [
                                        experimentController.loadingState !=
                                                LoadingState.noInternet
                                            ? Container(
                                                child: Container(
                                                    width: double.infinity,
                                                    padding: EdgeInsets.all(10),
                                                    decoration: BoxDecoration(
                                                        // boxShadow: [
                                                        //   BoxShadow(
                                                        //       color: Theme.of(context).colorScheme.shadow,
                                                        //       spreadRadius: 1,
                                                        //       blurRadius: 5)
                                                        // ],
                                                        color: Theme.of(context)
                                                            .unselectedWidgetColor,
                                                        borderRadius:
                                                            BorderRadius.only(
                                                                topRight: Radius
                                                                    .circular(
                                                                        10),
                                                                topLeft: Radius
                                                                    .circular(
                                                                        10))),
                                                    child: Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Flexible(
                                                            child: Text(
                                                          '${widget.experimentName} (${widget.protocol.name})',
                                                          softWrap: true,
                                                          style: GoogleFonts
                                                              .openSans(
                                                                  color: Colors
                                                                      .white,
                                                                  fontSize: 16,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500),
                                                        )),
                                                      ],
                                                    )))
                                            : Container(),
                                        Expanded(
                                            child: AppStateHandler(
                                          state: widget.loadingstate,
                                          onRetry: widget.getProtocols,
                                          child: Container(
                                              padding: EdgeInsets.all(20),
                                              decoration: BoxDecoration(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .surface,
                                                  borderRadius:
                                                      BorderRadius.only(
                                                          bottomLeft:
                                                              Radius.circular(
                                                                  10),
                                                          bottomRight:
                                                              Radius.circular(
                                                                  10))),
                                              child: Stack(
                                                alignment: AlignmentDirectional
                                                    .bottomEnd,
                                                children: [
                                                  Icon(
                                                    Icons.swipe_left,
                                                    color: UiConstants
                                                        .primaryColor
                                                        .withOpacity(0.2),
                                                  ),
                                                  ScrollablePositionedList
                                                      .builder(
                                                          itemScrollController:
                                                              experimentController
                                                                  .itemScrollController,
                                                          itemCount: widget
                                                              .protocol
                                                              .descriptions
                                                              .length,
                                                          itemBuilder:
                                                              (context, index) {
                                                            return ProtocolCard(
                                                                isActive: index ==
                                                                    widget
                                                                        .selectedProtocolStep,
                                                                protocolStep: widget
                                                                        .protocol
                                                                        .descriptions[
                                                                    index],
                                                                index: index);
                                                          }),
                                                ],
                                              )),
                                        )),
                                      ],
                                    ),
                                  ),
                                ),
                                (!experimentController.hasTables &&
                                        !experimentController
                                            .hasCalculatedValues)
                                    ? SizedBox(
                                        height: 20,
                                      )
                                    : Container(),
                              ],
                            )
                          : Transform(
                              transform: Matrix4.identity()..rotateY(pi),
                              alignment: Alignment.center,
                              child: Column(
                                children: [
                                  Expanded(
                                    child: Container(
                                      padding: EdgeInsets.all(20),
                                      child: Column(
                                        children: [
                                          Expanded(
                                            child: AppStateHandler(
                                              state: widget.loadingstate,
                                              onRetry: widget.getProtocols,
                                              child: Container(
                                                  padding: EdgeInsets.all(20),
                                                  decoration: BoxDecoration(
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .surface,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              10)),
                                                  child: Stack(
                                                      alignment:
                                                          AlignmentDirectional
                                                              .bottomEnd,
                                                      children: [
                                                        Icon(
                                                          Icons.swipe_left,
                                                          color: UiConstants
                                                              .primaryColor
                                                              .withOpacity(0.2),
                                                        ),
                                                        widget.selectedProtocolStep >=
                                                                0
                                                            ? Center(
                                                                child: Column(
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .center,
                                                                children: [
                                                                  Text(
                                                                    '${widget.protocol.descriptions[widget.selectedProtocolStep].textContent}',
                                                                    style: Theme.of(
                                                                            context)
                                                                        .textTheme
                                                                        .displayLarge!
                                                                        .copyWith(
                                                                            fontSize:
                                                                                20),
                                                                  ),
                                                                  widget.protocol.descriptions[widget.selectedProtocolStep].tableData.numberOfColumns !=
                                                                          0
                                                                      ? table(widget
                                                                          .protocol
                                                                          .descriptions[
                                                                              widget.selectedProtocolStep]
                                                                          .tableData)
                                                                      : Container()
                                                                ],
                                                              ))
                                                            : Center(
                                                                child: Text(
                                                                  "Please start your protocol first",
                                                                  style: Theme.of(
                                                                          context)
                                                                      .textTheme
                                                                      .displayLarge!
                                                                      .copyWith(
                                                                          fontSize:
                                                                              20),
                                                                ),
                                                              )
                                                      ])),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )))),
      SizedBox(
        height: 40,
      ),
    ]);
  }

  bool setSide() {
    return dragposition <= 90 || dragposition >= 270;
  }

  Widget table(TableModel tableModel) { 
    List<String> headers = List<String>.from(tableModel.matrix[0]);
    List<List<String>> rows = tableModel.matrix
        .sublist(1)
        .map((row) => List<String>.from(row))
        .toList();
    debugPrint(rows.toString());

    return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 10,),
                  Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                              child: Container(
                                  height: 24,
                                  // padding: EdgeInsets.all(5),
                                  decoration: BoxDecoration(
                                      color: tableModel.serverState ==
                                                          TableModelServerState
                                                              .sent
                                          ? Colors.green
                                          : tableModel.serverState ==
                                                          TableModelServerState
                                                              .failed
                                              ? UiConstants.redAccent
                                              : tableModel.serverState ==
                                                          TableModelServerState
                                                              .editedNotSent
                                                  ? UiConstants.redAccent
                                                  : tableModel.serverState ==
                                                          TableModelServerState
                                                              .editedSent
                                                      ? Colors.green
                                                      : UiConstants
                                                          .informationTextColor,
                                      borderRadius: BorderRadius.circular(5)),
                                  child: Center(
                                    widthFactor: 1.2,
                                    child: Text(
                                      tableModel.serverState ==
                                                          TableModelServerState
                                                              .sent
                                          ? "Table synced"
                                          : tableModel.serverState ==
                                                          TableModelServerState
                                                              .failed
                                              ? "Table syncing failed"
                                              : tableModel.serverState ==
                                                          TableModelServerState
                                                              .editedNotSent
                                                  ? "Table edited, not synced"
                                                  : tableModel.serverState ==
                                                          TableModelServerState
                                                              .editedSent
                                                      ? "Table edited, synced"
                                                      : "Table in sync with the ELN",
                                      style: Theme.of(context).textTheme.displayLarge!.copyWith(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                                    ),
                                  )),
                            ), 
        SingleChildScrollView(
        scrollDirection: Axis.horizontal, // Horizontal scrolling
        child: GestureDetector(
          onLongPress: () async {
            await experimentController.openTable(tableModel, true);
          },
          child: Container(
            constraints: BoxConstraints(maxHeight: 200),
            child: SingleChildScrollView(
              scrollDirection: Axis.vertical, // Vertical scrolling
              child: DataTable(
                 border: TableBorder.all(color: Colors.black),
                   headingRowColor: MaterialStateProperty.all(Colors.grey[100]),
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
              ),
            ),
          ),
                ))]);
  }
}
