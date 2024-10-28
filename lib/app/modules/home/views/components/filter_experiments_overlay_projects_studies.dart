import 'package:ascenscia/app/data/models/experiment_collection.dart';
import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';
import 'package:ascenscia/app/modules/home/views/components/dropdown_button_projects.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FilterExperimentsOverlayProjectsStudies extends StatefulWidget {
  final HomeController homeController;
  final NotificationService notificationService;
  final SettingsService settingsService;

  const FilterExperimentsOverlayProjectsStudies(
      {required this.homeController,
      required this.notificationService,
      required this.settingsService});

  @override
  State<FilterExperimentsOverlayProjectsStudies> createState() =>
      _FilterExperimentsOverlayProjectsStudiesState();
}

class _FilterExperimentsOverlayProjectsStudiesState
    extends State<FilterExperimentsOverlayProjectsStudies> {
  late HomeController homeController;
  late NotificationService notificationService;
  late SettingsService settingsService;

  @override
  void initState() {
    homeController = widget.homeController;
    notificationService = widget.notificationService;
    settingsService = widget.settingsService;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    HomeController homeController = Get.find<HomeController>();
    ExperimentCollection experimentCollection =
        homeController.finalExperimentCollection;
    var projectList = ['Any'];
    projectList.addAll(List.from(experimentCollection.projects.values));
    var studyList = ['Any'];
    studyList.addAll(List.from(experimentCollection.studies.values));
    List<String> groupList = [];
    groupList.addAll(List.from(experimentCollection.groups.values));
    if (groupList.length < 1) {
      notificationService.notifyClientError("NO GROUPS FOUND FOR USER..");
    }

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
                  color: Theme.of(context).colorScheme.tertiary),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    height: 20,
                  ),
                  Text(
                    "Project",
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(color: Colors.white, fontSize: 18),
                  ),
                  DropdownButtonFilterProjects(
                    dropDownitems: projectList,
                    dropDownItemsStudies: studyList,
                    identifier: "project",
                    homeController: homeController,
                    settingsService: settingsService,
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  SizedBox(
                    height: 30,
                  ),
                  Row(
                    children: [
                      Expanded(
                          child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          shadowColor: Colors.transparent,
                          backgroundColor: Theme.of(context).colorScheme.shadow,
                        ),
                        onPressed: () {
                          Get.back();
                        },
                        child: Text(
                          "Back".toUpperCase(),
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                      )),
                      SizedBox(
                        width: 5,
                      ),
                      Expanded(
                          child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          shadowColor: Colors.transparent,
                          backgroundColor:
                              Theme.of(context).colorScheme.primary,
                        ),
                        onPressed: () {
                          homeController.resetPageData();
                          homeController.getExperiments(null);
                          Get.back(closeOverlays: true);
                        },
                        child: Text(
                          "Apply".toUpperCase(),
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
    );
  }
}
