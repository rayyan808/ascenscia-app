import 'package:ascenscia/app/data/models/protocol_step_model.dart';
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
  final ProtocolStepModel protocolStep;
  final bool isActive;
  final ExperimentController experimentController;
  final SettingsService settingsService;
  final PlatformService platformService;
  final TimerController timerController;

  ProtocolCard({
    required this.activeIndex,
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
              Container(
                width: 5,
                color: widget.isActive
                    ? Theme.of(context).primaryColor
                    : isBefore
                        // : isBeforeCheck(widget.index, widget.activeIndex)
                        ? UiConstants.successColor
                        : Theme.of(context).colorScheme.secondary,
              ),
              const SizedBox(width: 10), // Space between line and content
              // Step Content
              Expanded(
                child: _isExpanded || widget.isActive
                    ? _buildExpandedContent(context, isBefore)
                    : _buildCollapsedContent(context, isBefore),
              ),
              // Dropdown Icon Button
              if (!widget.isActive)
                isBefore
                    // isBeforeCheck(widget.index, widget.activeIndex)
                    ? IconButton(
                        icon: Icon(
                          _isExpanded ? Icons.expand_less : Icons.expand_more,
                          color: Theme.of(context).iconTheme.color,
                        ),
                        onPressed: () {
                          setState(() {
                            _isExpanded = !_isExpanded;
                          });
                        },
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
        child: _buildTag(context, "Step ${widget.index + 1}", isBefore));
  }

  Widget _buildTag(BuildContext context, String text, bool isBefore,
      [bool? showDropdown]) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(3),
            color: widget.isActive
                ? Theme.of(context).colorScheme.primary
                : isBefore
                    // : isBeforeCheck(widget.index, widget.activeIndex)
                    ? UiConstants.successColor
                    : Theme.of(context).colorScheme.secondary,
          ),
          child: Row(
            children: [
              Text(
                text,
                style: GoogleFonts.openSans(
                  color: widget.isActive || isBefore
                      // isBeforeCheck(widget.index, widget.activeIndex)
                      ? Colors.white
                      : Theme.of(context).colorScheme.background,
                  fontWeight: FontWeight.w400,
                  fontSize: 16,
                ),
              ),
              // if (isBeforeCheck(widget.index, widget.activeIndex)) ...[
              if (isBefore) ...[
                const SizedBox(width: 2),
                const Icon(Icons.check, color: Colors.white, size: 16),
              ],
              if (showDropdown == true)
                GestureDetector(
                  child: Icon(
                    _expandTable ? Icons.expand_less : Icons.expand_more,
                    color: Colors.white,
                    size: 16,
                  ),
                  onTap: () {
                    setState(() {
                      _expandTable = !_expandTable;
                    });
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildExpandedContent(BuildContext context, bool isBefore) {
    return Container(
      padding: const EdgeInsets.all(10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTag(context, "Step ${widget.index + 1}", isBefore),
          const SizedBox(height: 5),
          // Step Description
          EnrichedText(
            timerController: widget.timerController,
            text: widget.protocolStep.textContent,
            protocolStepIndex: int.tryParse('${widget.index + 1}') ?? 0,
          ),
          // Optional Table
          if (widget.protocolStep.tableData != null)
            Column(
              children: [
                _buildTag(context, "Table", true),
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
