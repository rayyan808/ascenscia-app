import 'package:ascenscia/app/modules/table/controllers/table_controller.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:slide_to_act/slide_to_act.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

class LockedScreenOverlayTable extends StatefulWidget {
  final TableController tableController;

  const LockedScreenOverlayTable({required this.tableController});

  @override
  State<StatefulWidget> createState() {
    return _LockedScreenOverlayTableWithState();
  }
}

class _LockedScreenOverlayTableWithState
    extends State<LockedScreenOverlayTable> {
  late TableController tableController;

  @override
  void initState() {
   tableController = widget.tableController;
    super.initState();
  }
  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                                children: [],
                              ),
                              SizedBox(
                                height: 20,
                              ),
                              Text(
                                'Table mode',
                                style: Theme.of(context)
                                    .textTheme
                                    .displayLarge!
                                    .copyWith(color: Colors.grey, fontSize: 22),
                              ),
                              SizedBox(
                                height: 20,
                              ),
                              SlideAction(
                                onSubmit: () async {
                                  tableController.screenLocked = false;
                                  WakelockPlus.disable();
                                  Navigator.pop(context);;
                                },
                                elevation: 0,
                                textStyle: Theme.of(context)
                                    .textTheme
                                    .headlineMedium!
                                    .copyWith(color: Colors.grey, fontSize: 16),
                                text: "slide to unlock",
                                innerColor:
                                    Theme.of(context).colorScheme.primary,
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
            );
  }
}
