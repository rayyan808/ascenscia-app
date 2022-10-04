import 'package:elementa/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

class DataTableOverlay extends StatefulWidget {
  ExperimentController experimentController = Get.find<ExperimentController>();

  @override
  State<DataTableOverlay> createState() => _DataTableOverlayState();
}

class  _DataTableOverlayState extends State<DataTableOverlay>{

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
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    height: 20,
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  DataTable(rows: [],
                    columns: [
                    ],

                  ),
                  SizedBox(
                    height: 20,
                  ),
                  SizedBox(
                    height: 20,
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
                              "Skip".toUpperCase(),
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
                            },
                            child: Text(
                              "Send & Exit".toUpperCase(),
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

