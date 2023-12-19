import 'dart:math';

import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/models/protocol_model.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/experiment/views/components/choose_protocol_overlay.dart';
import 'package:ascenscia/app/modules/experiment/views/components/excel_preview_overlay.dart';
import 'package:ascenscia/app/modules/experiment/views/components/mic_button.dart';
import 'package:ascenscia/app/modules/experiment/views/components/protocol_card.dart';
import 'package:ascenscia/app/modules/experiment/views/components/protocol_webview.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/utilities/hex_color.dart';
import 'package:ascenscia/app/widgets/advanced_transition.dart';
import 'package:ascenscia/app/widgets/app_state_handler.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import 'datatable_overlay.dart';

class ExperimentTab extends StatefulWidget {
  final ProtocolModel protocol;
  final int selectedProtocolStep;
  final bool emptyProtocol;
  final LoadingState loadingstate;
  final Function() getProtocols;
  final Function() overrideWakeword;
  final String experimentName;
  ExperimentTab(
      {required this.protocol,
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
                    "This experiment doesnt contain protocol steps",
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
                                        Container(
                                            child: Container(
                                                width: double.infinity,
                                                padding: EdgeInsets.all(10),
                                                decoration: BoxDecoration(
                                                    boxShadow: [
                                                      BoxShadow(
                                                          color: Theme.of(context).colorScheme.shadow,
                                                          spreadRadius: 1,
                                                          blurRadius: 5)
                                                    ],
                                                    color: UiConstants
                                                        .secondaryColor,
                                                    borderRadius:
                                                        BorderRadius.only(
                                                            topRight: Radius
                                                                .circular(10),
                                                            topLeft:
                                                                Radius.circular(
                                                                    10))),
                                                child: Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  children: [
                                                    Flexible(
                                                      child:
                                                    Text(
                                                  '${widget.experimentName} (${widget.protocol.name})',
                                                  softWrap: true,
                                                  style: GoogleFonts.karla(
                                                      color: Colors.white,
                                                      fontSize: 15,
                                                      fontWeight:
                                                          FontWeight.w600),
                                                )), 
                                                experimentController.protocolNamesList.length > 1 ? IconButton(icon: Icon(Icons.swap_horiz, color: Colors.white),
                                                padding: EdgeInsets.zero,
                                                constraints: BoxConstraints(),
                                  
                                                onPressed: ()=> Get.dialog(ChooseProtocolOverlay())) : Container()

                                                  ],
                                                ))),
                                        Expanded(
                                            child: AppStateHandler(
                                          state: widget.loadingstate,
                                          onRetry: widget.getProtocols,
                                          child: Container(
                                              padding: EdgeInsets.all(20),
                                              decoration: BoxDecoration(
                                                  boxShadow: [
                                                    BoxShadow(
                                                        color: Theme.of(context).colorScheme.shadow,
                                                        spreadRadius: 1,
                                                        blurRadius: 5)
                                                  ],
                                                  color: Theme.of(context).colorScheme.surface,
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
                                                    color: Colors.grey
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
                                                      boxShadow: [
                                                        BoxShadow(
                                                            color: Theme.of(context).colorScheme.shadow
                                                                .withOpacity(
                                                                    0.6),
                                                            spreadRadius: 1,
                                                            blurRadius: 5)
                                                      ],
                                                      color: Theme.of(context).colorScheme.surface,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              10)),
                                                  child:
                                                      widget.selectedProtocolStep >=
                                                              0
                                                          ? Center(
                                                              child: Text(
                                                              '${widget.protocol.descriptions[widget.selectedProtocolStep]}',
                                                              style: Theme.of(
                                                                      context)
                                                                  .textTheme
                                                                  .displayLarge!
                                                                  .copyWith(
                                                                      fontSize:
                                                                          20),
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
                                                            )),
                                            ),
                                          ),
                                          !experimentController.hasTables &&
                                                  !experimentController
                                                      .hasCalculatedValues
                                              ? SizedBox(
                                                  height: 20,
                                                )
                                              : Container(),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )))),
      Row(
        children: [
          experimentController.hasTables
              ? Expanded(
                  flex: 1,
                  child: Container(
                    alignment: Alignment.centerLeft,
                    padding: EdgeInsets.fromLTRB(20, 0, 20, 40),
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        elevation: 5,
                        primary: Colors.white,
                        //side: BorderSide(width: 2.0, color: Theme.of(context).colorScheme.secondary,)
                      ),
                      onPressed: () => Get.dialog(DataTableOverlay()),
                      icon: Icon(
                        Icons.table_view_outlined,
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                      label: Text(
                        'Tables',
                        style: TextStyle(color: Theme.of(context).colorScheme.secondary),
                      ),
                    ),
                  ))
              : Container(),
          experimentController.hasCalculatedValues
              ? Expanded(
                  flex: 1,
                  child: Container(
                    alignment: Alignment.centerLeft,
                    padding: EdgeInsets.fromLTRB(20, 0, 20, 40),
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        elevation: 5,
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        //side: BorderSide(width: 2.0, color: Theme.of(context).colorScheme.secondary,)
                      ),
                      onPressed: () => Get.dialog(WebViewer()),
                      icon: Icon(
                        Icons.inventory_sharp,
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                      label: Text(
                        'Original protocol',
                        style: TextStyle(color: Theme.of(context).colorScheme.secondary),
                      ),
                    ),
                  ))
              : Container(),
          experimentController.hasCustomSections
              ? Expanded(
                  flex: 1,
                  child: Container(
                    alignment: Alignment.centerLeft,
                    padding: EdgeInsets.fromLTRB(20, 0, 20, 40),
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        elevation: 5,
                        primary: Colors.white,
                        //side: BorderSide(width: 2.0, color: Theme.of(context).colorScheme.secondary,)
                      ),
                      onPressed: () => Get.dialog(ExcelPreviewOverlay()),
                      icon: Icon(
                        Icons.calculate,
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                      label: Text(
                        'Custom',
                        style: TextStyle(color: Theme.of(context).colorScheme.secondary),
                      ),
                    ),
                  ))
              : Container(),
        ],
      ),
    ]);
  }

  bool setSide() {
    return dragposition <= 90 || dragposition >= 270;
  }
}
