import 'package:elementa/app/data/models/protocol_model.dart';
import 'package:elementa/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProtocolCard extends StatelessWidget {
  final int index;
  final ProtocolModel protocol;
  final bool isActive;
  ProtocolCard(
      {required this.index, required this.protocol, required this.isActive});
  @override
  Widget build(BuildContext context) {
    ExperimentController controller = Get.find<ExperimentController>();
    return GestureDetector(
      onLongPress: () => {
        controller.onLongPressProtocolStep(index),
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
              color:
              isActive ? UiConstants.primaryColorFaded : Colors.transparent,
              borderRadius: BorderRadius.circular(10)),
          child: Row(
            children: [
              Container(
                height: 26,
                width: 26,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(13),
                    color: isActive? UiConstants.primaryColor : UiConstants.secondaryColor),
                child: Center(
                    child: Text(
                      "${index + 1}",
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13),
                    )),
              ),
              SizedBox(
                width: 10,
              ),
              Expanded(
                child: Text(
                  protocol.description,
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
