import 'package:ascenscia/app/modules/table/controllers/table_controller.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:slide_to_act/slide_to_act.dart';
import 'package:wakelock/wakelock.dart';

class LockedScreenOverlayTable extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _LockedScreenOverlayTableWithState();
  }
}

class _LockedScreenOverlayTableWithState extends State<LockedScreenOverlayTable> {
  TableController controller = Get.find<TableController>();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TableController>(
        builder: (controller) => Scaffold(
              backgroundColor: Colors.black,
              body: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: EdgeInsets.all(20),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: Colors.black),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                height: 20,
                              ),
                              Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                  
                      ],),
                                    SizedBox(
                                      height: 20,
                                    ),
                                      Text(
                                            'Table mode',
                                            style: Theme.of(context)
                                                .textTheme
                                                .displayLarge!
                                                .copyWith(
                                                    color: Colors.grey, fontSize: 22),
                                          ),
                              SizedBox(
                                height: 20,
                              ),
                              SlideAction(
                                onSubmit: () async {
                                  controller.screenLocked = false;
                                  Wakelock.disable();
                                  Get.back();},
                                elevation: 0,
                                textStyle: Theme.of(context)
                                    .textTheme
                                    .headline2!
                                    .copyWith(color: Colors.grey, fontSize: 16),
                                text: "slide to unlock",
                                innerColor: Theme.of(context).colorScheme.primary,
                                outerColor: UiConstants.surfaceDarkColor,
                                sliderButtonIconSize: 10,
                                sliderRotate: false,
                                height: 50,
                              ),
                              SizedBox(
                                height: 20,
                              ),
                              Text(
                                "Tip: lower your screen brightness to save more battery",
                                style: Theme.of(context)
                                    .textTheme
                                    .displayLarge!
                                    .copyWith(
                                        color: Colors.grey,
                                        fontSize: 12,
                                        fontStyle: FontStyle.italic),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ));
  }
}
