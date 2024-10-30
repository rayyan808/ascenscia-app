import 'package:ascenscia/app/data/models/experiment_collection.dart';
import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';
import 'package:ascenscia/app/modules/home/views/components/dropdown_button_projects.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/main.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FilterExperimentsOverlayProjectsExperiments extends StatefulWidget {
  // TODO: Remove widget as it is unused ???
  const FilterExperimentsOverlayProjectsExperiments();

  @override
  State<FilterExperimentsOverlayProjectsExperiments> createState() =>
      _FilterExperimentsOverlayProjectsExperimentsState();
}

class _FilterExperimentsOverlayProjectsExperimentsState
    extends State<FilterExperimentsOverlayProjectsExperiments> {
  @override
  Widget build(BuildContext context) {
    HomeController homeController = Get.find<HomeController>();
    SettingsService settingsService = getIt<SettingsService>();
    ExperimentCollection experimentCollection =
        homeController.finalExperimentCollection;
    var projectList = ['Any'];
    projectList.addAll(List.from(experimentCollection.projects.values));
    var sciNoteExperimentList = ['Any'];
    sciNoteExperimentList
        .addAll(List.from(experimentCollection.sciNoteExperiments.values));
    List<String> teamList = [];
    teamList.addAll(List.from(experimentCollection.teams.values));
    if (teamList.length < 1) {
      throw ("NO GROUPS FOUND FOR USER..");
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
                    dropDownItemsStudies: sciNoteExperimentList,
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
                          Navigator.pop(context);;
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
