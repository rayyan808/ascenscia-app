import 'package:elementa/app/data/models/experiment_model.dart';
import 'package:elementa/app/data/models/settings_model.dart';
import 'package:elementa/app/modules/home/controllers/home_controller.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:elementa/app/utilities/hex_color.dart';
import 'package:elementa/app/widgets/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ExperimentCard extends StatelessWidget {
  final SettingsService settingsService = Get.find<SettingsService>();
  final ExperimentModel experiment;
  final Function(ExperimentModel) onTap;
  final HomeController controller = Get.find<HomeController>();
  ExperimentCard({required this.experiment, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        onTap.call(experiment);
      },
      child: Container(
        padding: EdgeInsets.only(bottom: 20),
        child: Stack(
          children: [
            Container(
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(20, 20, 20, 20),
                decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                          color: HexColor("#EFEFEf"),
                          blurRadius: 0.5,
                          spreadRadius: 0.5,
                          offset: Offset(1, 1))
                    ],
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20)
                    ),
                child:
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(width: 200,
                                child: Text(
                                  "${experiment.name}",
                                  style: Theme.of(context)
                                      .textTheme
                                      .headline1!
                                      .copyWith(fontSize: 16),
                                ),
                              ),
                              SizedBox(height: 10),
                              Text(
                                "Project: ${experiment.projectID}",
                                style: TextStyle(
                                    color: UiConstants.informationTextColor,
                                    fontSize: 14),
                              ),
                              SizedBox(height: 5),
                              experiment.studyID is String 
                                  ? Text(
                                      "Study: ${experiment.studyID.toString().substring(0, 15)}",
                                      style: TextStyle(
                                          color: UiConstants.informationTextColor,
                                          fontSize: 14),
                                    )
                                  : Text(
                                      "Study: ${experiment.studyID}",
                                      style: TextStyle(
                                          color: UiConstants.informationTextColor,
                                          fontSize: 14),
                                    ),
                          ]
                          ),
                            Image.asset(
                              "assets/images/elementa-icon.png",
                              fit: BoxFit.contain,
                              height: 60,
                              width: 60,
                            ),
                  ],
                ),
          ),
        ),
      ]
    ),
    )
    );
  }
}
