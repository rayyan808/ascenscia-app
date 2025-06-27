import 'package:ascenscia/app/data/models/protocol_step_model.dart';
import 'package:ascenscia/app/data/models/protocol_sub_step_model.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/experiment/controllers/timer_controller.dart';
import 'package:ascenscia/app/modules/experiment/views/components/enriched_text.dart';
import 'package:ascenscia/app/modules/experiment/views/components/protocol_card_table.dart';
import 'package:ascenscia/app/services/platform_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ProtocolCard extends StatefulWidget {
  final int index;
  final int activeIndex;
  final int activeSubIndex;
  final ProtocolStepModel protocolStep;
  final bool isActive;
  final ExperimentController experimentController;
  final SettingsService settingsService;
  final PlatformService platformService;
  final TimerController timerController;

  ProtocolCard({
    required this.activeIndex,
    required this.activeSubIndex,
    required this.index,
    required this.protocolStep,
    required this.isActive,
    required this.experimentController,
    required this.settingsService,
    required this.platformService,
    required this.timerController,
  });

  @override
  _ProtocolCardState createState() => _ProtocolCardState();
}

class _ProtocolCardState extends State<ProtocolCard> {
  late bool _isExpanded; // Dynamically initialized in initState
  bool _expandTable = false;

  @override
  void initState() {
    super.initState();
    // Steps after the active step are expanded by default
    _isExpanded = !isBeforeCheck(widget.index, widget.activeIndex);
  }

  @override
  void didUpdateWidget(covariant ProtocolCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Check if the activeIndex has changed
    if (oldWidget.activeIndex != widget.activeIndex) {
      setState(() {
        // Collapse this step if it's no longer the active one
        if (widget.index < widget.activeIndex) {
          _isExpanded = false;
        }
        // Expand this step if it becomes the active one
        if (widget.index > widget.activeIndex) {
          _isExpanded = true;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isBefore = isBeforeCheck(widget.index, widget.activeIndex);

    return GestureDetector(
      onLongPress: () => {
        widget.experimentController.onLongPressProtocolStep(widget.index),
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 5),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Vertical Line
              // Container(
              //   width: 5,
              //   color: widget.isActive
              //       ? Theme.of(context).primaryColor
              //       : isBefore
              //           ? UiConstants.successColor
              //           : Theme.of(context).colorScheme.secondary,
              // ),
              // const SizedBox(width: 10), // Space between line and content
              // Step Content
              Expanded(
                child: _isExpanded || widget.isActive
                    ? _buildExpandedContent(context, isBefore)
                    : _buildCollapsedContent(context, isBefore),
              ),
              // Dropdown Icon Button
              if (!widget.isActive)
                isBefore
                    ? Container(
                      color: widget.isActive
                  ? Theme.of(context).colorScheme.primary
                  : isBefore
                      ? UiConstants.successColor
                      : Theme.of(context).colorScheme.secondary,
                      child: IconButton(
                          icon: Icon(
                            _isExpanded ? Icons.expand_less : Icons.expand_more,
                            color: Theme.of(context).iconTheme.color,
                          ),
                          onPressed: () {
                            setState(() {
                              _isExpanded = !_isExpanded;
                            });
                          },
                        ),
                    )
                    : Container(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCollapsedContent(BuildContext context, bool isBefore) {
  
    return Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
                     color: widget.isActive
                  ? Theme.of(context).colorScheme.primary
                  : isBefore
                      ? UiConstants.successColor
                      : Theme.of(context).colorScheme.secondary,
        child: _buildTag(context, "${widget.protocolStep.textContent}", isBefore));
  }

  Widget _buildTag(BuildContext context, String text, bool isBefore,
      [bool? showDropdown]) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: () =>{
            if(showDropdown == true){
              setState(() {
                        _expandTable = !_expandTable;
                })
            } 
          },
          child: Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              color: widget.isActive
                  ? Theme.of(context).colorScheme.primary
                  : isBefore
                      ? UiConstants.successColor
                      : Theme.of(context).colorScheme.secondary,
            ),
            child: Row(
              children: [
                Text(
                  text,
                  style: GoogleFonts.openSans(
                    color: widget.isActive || isBefore
                        ? Colors.white
                        : Theme.of(context).colorScheme.background,
                    fontWeight: FontWeight.w400,
                    fontSize: 16,
                  ),
                ),
                if (isBefore && text != "Table") ...[
                  const SizedBox(width: 2),
                  const Icon(Icons.check, color: Colors.white, size: 16),
                ],
                showDropdown == true? 
                    Icon(
                      _expandTable ? Icons.expand_less : Icons.expand_more,
                      color: Colors.white,
                      size: 16,
                    ) : Container(),
              ],
            ),
          ),
        ),
      ],
    );
  }

 Widget _buildExpandedContent(BuildContext context, bool isBefore) {
    return Container(
      //padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1) The step “tag” (header with background color + step number)
          Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
                     color: widget.isActive
                  ? Theme.of(context).colorScheme.primary
                  : isBefore
                      ? UiConstants.successColor
                      : Theme.of(context).colorScheme.secondary,
        child: _buildTag(context, "${widget.protocolStep.textContent}", isBefore)),
          const SizedBox(height: 5),

          // 2) The step’s main description (possibly containing timer tags, rich text, etc.)
          // EnrichedText(
          //   timerController: widget.timerController,
          //   text: widget.protocolStep.textContent,
          //   protocolStepIndex: widget.index + 1,
          // ),

          if (widget.protocolStep.substeps != null &&
              widget.protocolStep.substeps!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(left: 4.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: widget.protocolStep.substeps!
                    .asMap()
                    .entries
                    .map((entry) {
                  final int subIndex = entry.key; // 0-based
                  final ProtocolSubStepModel sub = entry.value;

                  // Determine the same “isBefore” logic you used for the parent step:
                  final bool isBefore =
                      widget.index < widget.activeIndex; // same as in the main build
                  

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical:10.0),
                    child: Column(
                      children: [
                        
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // 1) Vertical line (5px wide), same color logic as the step indicator
                              Container(
                                width: 5,
                                color: widget.isActive
                                    ? Theme.of(context).primaryColor
                                    : isBefore
                                        ? UiConstants.successColor
                                        : Theme.of(context).colorScheme.secondary,
                              ),
                          
                              // 2) A small gap between the line and the text
                              const SizedBox(width: 8),
                          
                              // 3) The substep text itself
                              Expanded(
                                child: Column(
                                  children: [
                                    _buildTag(context, "Step ${subIndex + 1}", isBefore),
                                    SizedBox(height: 5,),
                                    EnrichedText(
                                      timerController: widget.timerController,
                                      text: sub.textContent,
                                      // For “protocolStepIndex” you can choose any scheme that keeps IDs unique:
                                      protocolStepIndex:
                                          int.tryParse("${widget.index + 1}${subIndex + 1}") ??
                                              0,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
          // Optional Table
          if (widget.protocolStep.tableData != null)
            Column(
              children: [
                _buildTag(context, "Table", false, true),
                const SizedBox(height: 5),
                _expandTable
                    ? ProtocolCardTable(
                        tableModel: widget.protocolStep.tableData,
                        isActive: widget.isActive,
                        experimentController: widget.experimentController,
                        platformService: widget.platformService,
                      )
                    : Container(),
              ],
            ),
        ],
      ),
    );
  }

  bool isBeforeCheck(int index, int activeIndex) {
    return index < activeIndex;
  }
}
