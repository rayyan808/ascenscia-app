import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TutorialProtocolCard extends StatelessWidget {
  final int index;
  final String protocolStep;
  final bool isActive;
  TutorialProtocolCard(
      {required this.index, required this.protocolStep, required this.isActive});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: () => {
        //controller.onLongPressProtocolStep(index),
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
              color:
              isActive ? Theme.of(context).disabledColor : Colors.transparent,
              borderRadius: BorderRadius.circular(10)),
          child: Row(
            children: [
              Container(
                height: 26,
                width: 26,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(13),
                    color: isActive? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.secondary),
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
                  protocolStep,
                  style: Theme.of(context)
                      .textTheme
                      .displayLarge!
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
