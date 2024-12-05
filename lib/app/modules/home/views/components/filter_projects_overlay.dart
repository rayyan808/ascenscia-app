import 'package:ascenscia/app/data/models/experiment_collection.dart';
import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';
import 'package:ascenscia/app/modules/home/views/components/dropdown_button.dart';
import 'package:ascenscia/app/modules/home/views/components/filter_experiments_overlay_projects_studies.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:flutter/material.dart';

class FilterProjectsOverlay extends StatefulWidget {
  final HomeController homeController;
  final NotificationService notificationService;
  final SettingsService settingsService;

  const FilterProjectsOverlay(
      {required this.homeController,
      required this.notificationService,
      required this.settingsService});

  @override
  State<FilterProjectsOverlay> createState() => _FilterProjectsOverlayState();
}

class _FilterProjectsOverlayState extends State<FilterProjectsOverlay> {
  late HomeController homeController;
  late NotificationService notificationService;
  late SettingsService settingsService;
  late ExperimentCollection experimentCollection;

  @override
  void initState() {
    homeController = widget.homeController;
    notificationService = widget.notificationService;
    experimentCollection = homeController.finalExperimentCollection;
    settingsService = widget.settingsService;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    var projectList = ['Any'];
    projectList.addAll(List.from(experimentCollection.projects.values));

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
                  Text(
                    "Filters",
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(color: Colors.white, fontSize: 24),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Text(
                    "Projects",
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(color: Colors.white, fontSize: 18),
                  ),
                  DropDownButtonFilter(
                    dropDownitems: projectList,
                    identifier: "project",
                    homeController: homeController,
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
                            backgroundColor:
                                Theme.of(context).colorScheme.shadow,
                            shadowColor: Colors.transparent),
                        onPressed: () {
                          Navigator.pop(context);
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
                            backgroundColor:
                                Theme.of(context).colorScheme.primary,
                            shadowColor: Colors.transparent),
                        onPressed: () async {
                          print('showing dialog');
                          print('${projectList.length}');
                          await homeController.setQueryParameters(
                              {'projects': homeController.dropDownLayerOne});
                          homeController.resetPageData();
                          homeController.getExperiments(null);
                          Navigator.pop(context); // Close the current dialog
                          // showDialog(
                          //   context: context,
                          //   builder: (BuildContext context) {
                          //     return

                          //     FilterExperimentsOverlayProjectsStudies(
                          //       homeController: homeController,
                          //       notificationService: notificationService,
                          //       settingsService: settingsService,
                          //     );
                          //   },
                          // );
                        },
                        child: Text(
                          "Next".toUpperCase(),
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
