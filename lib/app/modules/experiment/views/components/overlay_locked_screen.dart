import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:slide_to_act/slide_to_act.dart';

class LockedScreenOverlay extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: Colors.black),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Locked screen mode",
                    style: Theme.of(context)
                        .textTheme
                        .headline1!
                        .copyWith(color: Colors.grey, fontSize: 24),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                      SlideAction(
                        onSubmit: () => {
                          Get.back()
                        },
                        elevation: 1,
                        textStyle: Theme.of(context)
                            .textTheme
                            .headline2!
                            .copyWith(color: Colors.grey, fontSize: 16),
                        text: "slide to unlock",
                        innerColor: UiConstants.primaryColor,
                        outerColor: UiConstants.primaryColorFaded,
                        sliderButtonIconSize: 10,
                        sliderRotate: false,
                        height: 50,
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
