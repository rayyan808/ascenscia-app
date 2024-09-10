import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ExcelPreviewOverlay extends StatefulWidget {
  late final ExperimentController experimentController;
  final SettingsService settingsService = Get.find<SettingsService>();
  ExcelPreviewOverlay(ExperimentController controller) {
    this.experimentController = controller;
  }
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
                      color: Theme.of(context).colorScheme.surface),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        height: 20,
                      ),
                      SingleChildScrollView(
                        scrollDirection: Axis.vertical,
                        child: Container(
                            child: Image(
                                image: NetworkImage(
                          "https://sandbox.elabjournal.com/api/v1/experiments/sections/${widget.experimentController.state.excelExpJournalID[0]}/excel/preview",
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
                              backgroundColor:
                                  Theme.of(context).colorScheme.shadow,
                            ),
                            onPressed: () {
                              Get.back();
                            },
                            child: Text(
                              "Back".toUpperCase(),
                              style: Theme.of(context).textTheme.labelLarge,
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
