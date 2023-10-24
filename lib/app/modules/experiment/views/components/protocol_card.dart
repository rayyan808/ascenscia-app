import 'package:ascenscia/app/data/models/protocol_model.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProtocolCard extends StatelessWidget {
  final int index;
  final String protocolStep;
  final bool isActive;
  ProtocolCard(
      {required this.index, required this.protocolStep, required this.isActive});
  @override
  Widget build(BuildContext context) {
    ExperimentController controller = Get.find<ExperimentController>();
    SettingsService settingsService = Get.find<SettingsService>();
    return GestureDetector(
      onLongPress: () => {
        controller.onLongPressProtocolStep(index),
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
              color:
              isActive ? UiConstants.primaryColorFaded : Colors.transparent,
              borderRadius: BorderRadius.circular(10)),
          child: Row(
            children: [
              Container(
                height: 28,
                width: 28,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(13),
                    color: isActive? UiConstants.primaryColor : UiConstants.secondaryColor),
                child: Center(
                    child: Text(
                      settingsService.getAPI() == "LabOperator" ? protocolStep.split(":")[1] : "${index + 1}",
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12),
                    )),
              ),
              SizedBox(
                width: 10,
              ),
              Expanded(
                child: Text(
                  settingsService.getAPI() == "LabOperator" ? protocolStep.split(":")[0] : protocolStep,
                  style: Theme.of(context)
                      .textTheme
                      .headline1!
                      .copyWith(fontSize: 14),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
