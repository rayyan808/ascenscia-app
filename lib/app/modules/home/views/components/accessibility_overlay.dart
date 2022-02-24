import 'package:elementa/app/modules/home/controllers/home_controller.dart';
import 'package:elementa/app/services/platform_service.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

class AccesibilityOverlay extends StatelessWidget {
  PlatformService platformService = Get.find();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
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
                    "Before you start",
                    style: Theme.of(context)
                        .textTheme
                        .headline1!
                        .copyWith(color: Colors.white, fontSize: 24),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Text(
                    "For Elementa to work properly you need to give it accessibility rights. We ask this so you can even turn off your screen while "
                        "working! This way you save valuable battery life ;) \n Make sure you turn on accessibility for 'elementavoiceservice'",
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
                              primary: UiConstants.primaryColor,
                            ),
                            onPressed: () async {
                              // CODE TO GO TO SETTINGS HERE
                              bool safeContinue = await platformService.checkAccessibilityPermission();
                              Get.back(result: safeContinue);
                            },
                            child: Text(
                              "Go to settings".toUpperCase(),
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
