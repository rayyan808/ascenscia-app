import 'package:ascenscia/app/data/models/experiment_collection.dart';
import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';
import 'package:ascenscia/app/modules/home/views/components/dropdown_button_projects.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:flutter/material.dart';

class FilterExperimentsOverlayProjectsStudies extends StatefulWidget {
  final HomeController homeController;
  final NotificationService notificationService;
  final SettingsService settingsService;

  const FilterExperimentsOverlayProjectsStudies({
    required this.homeController,
    required this.notificationService,
    required this.settingsService,
  });

  @override
  State<FilterExperimentsOverlayProjectsStudies> createState() =>
      _FilterExperimentsOverlayProjectsStudiesState();
}

class _FilterExperimentsOverlayProjectsStudiesState
    extends State<FilterExperimentsOverlayProjectsStudies> {
  late final HomeController homeController = widget.homeController;
  late final NotificationService notificationService = widget.notificationService;
  late final SettingsService settingsService = widget.settingsService;

  @override
  Widget build(BuildContext context) {
    ExperimentCollection experimentCollection = homeController.finalExperimentCollection;

    var projectList = ['Any', ...experimentCollection.projects.values];
    var studyList = ['Any', ...experimentCollection.studies.values];
    var groupList = experimentCollection.groups.values.toList();

    if (groupList.isEmpty) {
      notificationService.notifyClientError(context, "NO GROUPS FOUND FOR USER..");
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: Theme.of(context).colorScheme.tertiary,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 20),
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
                  SizedBox(height: 30),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(context).colorScheme.shadow,
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: Text(
                            "Back".toUpperCase(),
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                        ),
                      ),
                      SizedBox(width: 5),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(context).colorScheme.primary,
                          ),
                          onPressed: () {
                            homeController.resetPageData();
                            homeController.getExperiments(null);
                            Navigator.pop(context); // Close the current dialog
                            Navigator.pop(context); // Close the previous dialog
                          },
                          child: Text(
                            "Apply".toUpperCase(),
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
