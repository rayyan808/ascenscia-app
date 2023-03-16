import 'package:elementa/app/app_api_url.dart';
import 'package:elementa/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:sprintf/sprintf.dart';

class ExcelPreviewOverlay extends StatefulWidget {
  ExperimentController experimentController = Get.find<ExperimentController>();
  SettingsService settingsService = Get.find<SettingsService>();

  @override
  State<ExcelPreviewOverlay> createState() => _ExcelPreviewOverlayState();
}

class _ExcelPreviewOverlayState extends State<ExcelPreviewOverlay> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.black.withOpacity(0.7),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: Colors.white),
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
                      SingleChildScrollView(
                        scrollDirection: Axis.vertical,
                        child: Container(
                            child: Image(
                                image: NetworkImage(
                          "https://sandbox.elabjournal.com/api/v1/experiments/sections/${widget.experimentController.excelExpJournalID[0]}/excel/preview",
                          scale: 1,
                          headers: {
                            "Authorization":
                                "Bearer ${widget.settingsService.currentSettings.accessToken}",
                          },
                        ))),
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
                              "Back".toUpperCase(),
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
        ));
  }
}
