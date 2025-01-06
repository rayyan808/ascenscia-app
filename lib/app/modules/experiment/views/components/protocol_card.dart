import 'package:ascenscia/app/data/models/protocol_step_model.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/modules/experiment/views/components/protocol_card_table.dart';
import 'package:ascenscia/app/modules/experiment/views/components/protocol_card_timer.dart';
import 'package:ascenscia/app/services/platform_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ProtocolCard extends StatelessWidget {
  final int index;
  final ProtocolStepModel protocolStep;
  final bool isActive;
  final ExperimentController experimentController;
  final SettingsService settingsService;
  final PlatformService platformService;

  ProtocolCard(
      {required this.index,
      required this.protocolStep,
      required this.isActive,
      required this.experimentController,
      required this.settingsService,
      required this.platformService});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: () => {
        experimentController.onLongPressProtocolStep(index),
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
              color: isActive
                  ? Theme.of(context).disabledColor
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(10)),
          child: Column(
            crossAxisAlignment:
                MediaQuery.of(context).orientation == Orientation.portrait
                    ? CrossAxisAlignment.center
                    : CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    height: 28,
                    width: 28,
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(13),
                        color: isActive
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.secondary),
                    child: Center(
                        child: Text(
                            settingsService.getAPI() == "LabOperator"
                                ? protocolStep.textContent.split(":")[1]
                                : "${index + 1}",
                            style: GoogleFonts.openSans(
                                color: isActive
                                    ? Colors.white
                                    : Theme.of(context).colorScheme.background,
                                fontWeight: FontWeight.w400,
                                fontSize: 16))),
                  ),
                  SizedBox(
                    width: 10,
                  ),
                  Expanded(
                    child: Text(
                        settingsService.getAPI() == "LabOperator"
                            ? protocolStep.textContent.split(":")[0]
                            : protocolStep.textContent,
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(fontSize: 16)),
                  )
                ],
              ),
              (protocolStep.timerData != null &&
                      protocolStep.timerData!.timeLeft > 0)
                  ? Container(
                      margin: EdgeInsets.all(16.0),
                      child: ProtocolCardTimer(
                          timerModel: protocolStep.timerData!))
                  : Container(),
              protocolStep.tableData != null
                  ? ProtocolCardTable(
                      tableModel: protocolStep.tableData,
                      isActive: isActive,
                      experimentController: experimentController,
                      platformService: platformService)
                  : Container()
            ],
          ),
        ),
      ),
    );
  }
}
