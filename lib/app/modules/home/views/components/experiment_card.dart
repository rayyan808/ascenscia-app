import 'package:ascenscia/app/data/models/experiment_model.dart';
import 'package:ascenscia/app/data/models/settings_model.dart';
import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/utilities/hex_color.dart';
import 'package:ascenscia/app/widgets/cached_network_image.dart';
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
        padding: EdgeInsets.only(bottom: 20, left: 5, right: 5),
        child: Stack(
          children: [
            Container(
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(20, 20, 20, 20),
                decoration: BoxDecoration(
                    // boxShadow: [
                    //   BoxShadow(
                    //       color: Theme.of(context).colorScheme.shadow,
                    //       blurRadius: 0.5,
                    //       spreadRadius: 0.5,
                    //       offset: Offset(1, 1))
                    // ],
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(20)
                    ),
                child:
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(width: 240,
                                child: Text(
                                  "${experiment.name}",
                                  maxLines: 3,
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayLarge!
                                      .copyWith(fontSize: 16),
                                ),
                              ),
                              SizedBox(height: 10),
                              settingsService.currentSettings.currentAPI == "ElabJournal" ? SizedBox(
                                  width: 200,
                                  child: RichText(
                                    maxLines: 2,
                                    text: TextSpan(
                                        children: [
                                          WidgetSpan(
                                              child: Icon(Icons.group, size: 20,color: Theme.of(context).colorScheme.secondary,)
                                          ),
                                          TextSpan(
                                            text: "  ${experiment.groupName}",
                                            style: TextStyle(
                                                color: Theme.of(context).indicatorColor,
                                                fontSize: 14),
                                          )
                                        ]
                                    ),
                                  )) : Container(),
                              SizedBox(height: 5,),
                              SizedBox(width: 200,
                              child: RichText(
                                maxLines: 2,
                                text: TextSpan(
                                    children: [
                                      WidgetSpan(
                                          child: Icon(Icons.folder, size: 20, color: Theme.of(context).colorScheme.secondary,)
                                      ),
                                      TextSpan(
                                        text: "  ${experiment.projectID}",
                                        style: TextStyle(
                                            color: Theme.of(context).indicatorColor,
                                            fontSize: 14),
                                      )
                                    ]
                                ),
                              )),
                              SizedBox(height: 5),
                              SizedBox(
                                width: 200,
                                child: RichText(
                                  maxLines: 2,
                                  text: TextSpan(
                                      children: [
                                        WidgetSpan(
                                            child: Icon(Icons.menu_book, size: 20, color: Theme.of(context).colorScheme.secondary,)
                                        ),
                                        TextSpan(
                                          text: "  ${experiment.studyID}",
                                          style: TextStyle(
                                              color: Theme.of(context).indicatorColor,
                                              fontSize: 14),
                                        )
                                      ]
                                  ),
                                )),
                          ]
                          ),
                            // Image.asset(
                            //   "assets/images/elementa-icon.png",
                            //   fit: BoxFit.contain,
                            //   height: 40,
                            //   width: 40,
                            // ),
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
