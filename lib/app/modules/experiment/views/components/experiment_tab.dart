import 'dart:math';

import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/models/experiment_model.dart';
import 'package:ascenscia/app/data/models/protocol_model.dart';
import 'package:ascenscia/app/data/models/table_model.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/experiment/state/experiment_state.dart';
import 'package:ascenscia/app/modules/experiment/views/components/protocol_card.dart';
import 'package:ascenscia/app/modules/experiment/views/components/protocol_card_timer.dart';
import 'package:ascenscia/app/services/platform_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/widgets/app_state_handler.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

class ExperimentTab extends StatefulWidget {
  final ProtocolModel protocol;
  final int selectedProtocolStep;
  final bool emptyProtocol;
  final String api;
  final LoadingState loadingState;
  final Function() getProtocols;
  final Function() overrideWakeword;
  final ExperimentModel experimentModel;
  final SettingsService settingsService;
  final PlatformService platformService;

  ExperimentTab({
    required this.protocol,
    required this.api,
    required this.selectedProtocolStep,
    required this.loadingState,
    required this.getProtocols,
    required this.emptyProtocol,
    required this.overrideWakeword,
    required this.experimentModel,
    required this.settingsService,
    required this.platformService,
  });

  @override
  State<StatefulWidget> createState() {
    return _ExperimentTabWithState();
  }
}

class _ExperimentTabWithState extends State<ExperimentTab>
    with SingleTickerProviderStateMixin, RestorationMixin {
  late AnimationController animationController;
  late Animation<double> animation;
  late ExperimentController experimentController;
  late RestorableExperimentState experimentState;
  RestorableDouble dragPosition = RestorableDouble(0);
  RestorableInt millis = RestorableInt(500);

  @override
  String? get restorationId => 'experiment_tab_view';

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    registerForRestoration(dragPosition, 'dragPosition');
    registerForRestoration(millis, 'millis');
  }

  @override
  void initState() {
    animationController = AnimationController(
        duration: const Duration(milliseconds: 200), vsync: this);
    animationController.addListener(() {
      var isMultiView = setSide();
      setState(() {
        dragPosition.value = animation.value;
        experimentState.value.isMultiView = isMultiView;
      });
    });

    super.initState();
  }

  @override
  void dispose() {
    animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Use Provider to obtain ExperimentController instance
    experimentController = Provider.of<ExperimentController>(context);
    experimentState = experimentController.experimentState;
    final angle = dragPosition.value / 180 * pi;
    final transform = Matrix4.identity()
      ..setEntry(3, 2, 0.001)
      ..rotateY(angle);

    return Column(
      children: [
        widget.emptyProtocol
            ? _buildEmptyProtocolView(context)
            : _buildProtocolView(context, transform),
        SizedBox(height: 40),
      ],
    );
  }

  Widget _buildEmptyProtocolView(BuildContext context) {
    return Expanded(
      flex: 7,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(height: 120),
          Container(
            padding: EdgeInsets.all(5),
            child: Icon(Icons.list,
                color: Theme.of(context).indicatorColor, size: 40),
          ),
          SizedBox(height: 20),
          Text(
            widget.api == "SciNote"
                ? "This protocol step does not contain checklists."
                : "This experiment does not contain protocol steps.",
            style: TextStyle(color: Theme.of(context).indicatorColor),
          ),
          SizedBox(height: 5),
          Text(
            "You can still make notes!",
            style: TextStyle(color: Theme.of(context).indicatorColor),
          ),
        ],
      ),
    );
  }

  Widget _buildProtocolView(BuildContext context, Matrix4 transform) {
    return Expanded(
      flex: 7,
      child: GestureDetector(
        onHorizontalDragUpdate: (details) {
          setState(() {
            dragPosition.value -= details.delta.dx;
            dragPosition.value %= 360;
            experimentState.value.isMultiView = setSide();
          });
        },
        onHorizontalDragEnd: (details) {
          double end = experimentState.value.isMultiView
              ? (dragPosition.value > 180 ? 360 : 0)
              : 180;
          animation = Tween<double>(begin: dragPosition.value, end: end)
              .animate(animationController);
          animationController.forward(from: 0);
        },
        child: Transform(
          transform: transform,
          alignment: Alignment.center,
          child: experimentState.value.isMultiView
              ? _buildMultiViewContent(context)
              : _buildSingleViewContent(context),
        ),
      ),
    );
  }

  Widget _buildMultiViewContent(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Container(
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                experimentState.value.loadingState != LoadingState.noInternet
                    ? _buildExperimentHeader(context)
                    : Container(),
                Expanded(
                  child: AppStateHandler(
                    state: widget.loadingState,
                    onRetry: widget.getProtocols,
                    child: Container(
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(10),
                          bottomRight: Radius.circular(10),
                        ),
                      ),
                      child: Stack(
                        alignment: AlignmentDirectional.bottomEnd,
                        children: [
                          Icon(Icons.swipe_left,
                              color: UiConstants.primaryColor.withOpacity(0.2)),
                          ScrollablePositionedList.builder(
                            itemScrollController:
                                experimentController.itemScrollController,
                            itemCount: widget.protocol.descriptions.length,
                            itemBuilder: (context, index) {
                              return ProtocolCard(
                                isActive: index == widget.selectedProtocolStep,
                                protocolStep:
                                    widget.protocol.descriptions[index],
                                index: index,
                                experimentController: experimentController,
                                settingsService: widget.settingsService,
                                platformService: widget.platformService,
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (!experimentState.value.hasTables &&
            !experimentState.value.hasCalculatedValues)
          SizedBox(height: 20),
      ],
    );
  }

  Widget _buildSingleViewContent(BuildContext context) {
    return Transform(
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
                      state: widget.loadingState,
                      onRetry: widget.getProtocols,
                      child: Container(
                        padding: EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Stack(
                          alignment: AlignmentDirectional.bottomEnd,
                          children: [
                            Icon(Icons.swipe_left,
                                color:
                                    UiConstants.primaryColor.withOpacity(0.2)),
                            widget.selectedProtocolStep >= 0
                                ? Center(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Container(
                                            constraints: BoxConstraints(
                                              maxHeight:
                                                  400, // Maximum height before scrolling starts
                                            ),
                                            child: SingleChildScrollView(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  '${widget.protocol.descriptions[widget.selectedProtocolStep].textContent}',
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .displayLarge!
                                                      .copyWith(fontSize: 20),
                                                ),
                                                (widget
                                                                .protocol
                                                                .descriptions[widget
                                                                    .selectedProtocolStep]
                                                                .timerData !=
                                                            null &&
                                                        widget
                                                                .protocol
                                                                .descriptions[widget
                                                                    .selectedProtocolStep]
                                                                .timerData!
                                                                .timeLeft >
                                                            0)
                                                    ? ProtocolCardTimer(
                                                        timerModel: widget
                                                            .protocol
                                                            .descriptions[widget
                                                                .selectedProtocolStep]
                                                            .timerData!)
                                                    : Container(),
                                              ],
                                            ))),
                                        widget
                                                    .protocol
                                                    .descriptions[widget
                                                        .selectedProtocolStep]
                                                    .tableData !=
                                                null
                                            ? _buildTable(widget
                                                .protocol
                                                .descriptions[
                                                    widget.selectedProtocolStep]
                                                .tableData!)
                                            : Container()
                                      ],
                                    ),
                                  )
                                : Center(
                                    child: Text(
                                      "Please start your protocol first",
                                      style: Theme.of(context)
                                          .textTheme
                                          .displayLarge!
                                          .copyWith(fontSize: 20),
                                    ),
                                  ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExperimentHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Theme.of(context).unselectedWidgetColor,
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(10),
          topLeft: Radius.circular(10),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              '${widget.experimentModel.name} (${widget.protocol.name})',
              softWrap: true,
              style: GoogleFonts.openSans(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool setSide() {
    return dragPosition.value <= 90 || dragPosition.value >= 270;
  }

  Widget _buildTable(TableModel tableModel) {
    List<String> headers = List<String>.from(tableModel.matrix[0]);
    List<List<String>> rows = tableModel.matrix
        .sublist(1)
        .map((row) => List<String>.from(row))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Container(
            height: 24,
            decoration: BoxDecoration(
              color: _getTableStatusColor(tableModel),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Center(
              widthFactor: 1.2,
              child: Text(
                _getTableStatusText(tableModel),
                style: Theme.of(context).textTheme.displayLarge!.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: GestureDetector(
            onLongPress: () async {
              experimentController.openProtocolStepTable();
            },
            child: Container(
              constraints: BoxConstraints(maxHeight: 200),
              child: SingleChildScrollView(
                scrollDirection: Axis.vertical,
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
                          cells:
                              row.map((cell) => DataCell(Text(cell))).toList(),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Utility methods to get table status color and text
  Color _getTableStatusColor(TableModel tableModel) {
    switch (tableModel.serverState) {
      case TableModelServerState.sent:
        return Colors.green;
      case TableModelServerState.failed:
      case TableModelServerState.editedNotSent:
        return UiConstants.redAccent;
      case TableModelServerState.editedSent:
        return Colors.green;
      default:
        return UiConstants.informationTextColor;
    }
  }

  String _getTableStatusText(TableModel tableModel) {
    switch (tableModel.serverState) {
      case TableModelServerState.sent:
        return "Table synced";
      case TableModelServerState.failed:
        return "Table syncing failed";
      case TableModelServerState.editedNotSent:
        return "Table edited, not synced";
      case TableModelServerState.editedSent:
        return "Table edited, synced";
      default:
        return "Table in sync with the ELN";
    }
  }
}
