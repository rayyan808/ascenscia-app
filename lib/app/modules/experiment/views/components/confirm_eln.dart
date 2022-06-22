import 'package:elementa/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

class ConfirmEln extends StatelessWidget {
  ExperimentController experimentController = Get.find<ExperimentController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.7),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: UiConstants.modalBackground),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Nice!",
                    style: Theme.of(context)
                        .textTheme
                        .headline1!
                        .copyWith(color: Colors.white, fontSize: 24),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Text(
                    "I hope you had a productive session! Your progress is saved and can be continued when you had some well deserved rest.",
                    style: TextStyle(color: Colors.white),
                  ),
                  SizedBox(
                    height: 30,
                  ),
                  Row(
                    children: [
                      Expanded(
                          child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          primary: UiConstants.secondaryColor,
                        ),
                        onPressed: () {
                          Get.back();
                        },
                        child: Text(
                          "Continue".toUpperCase(),
                          style: Theme.of(context).textTheme.button,
                        ),
                      )),
                      SizedBox(
                        width: 5,
                      ),
                      Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              primary: UiConstants.primaryColor,
                            ),
                            onPressed: () {
                              Get.back();
                              experimentController.willExitExperiment();
                            },
                            child: Text(
                              "Exit".toUpperCase(),
                              style: Theme.of(context).textTheme.button,
                            ),
                          )),
                    ],
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
