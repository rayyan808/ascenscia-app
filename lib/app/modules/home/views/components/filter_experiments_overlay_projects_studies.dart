import 'package:ascenscia/app/data/api/notebook_api.dart';
import 'package:ascenscia/app/data/models/experiment_collection.dart';
import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';
import 'package:ascenscia/app/modules/home/views/components/dropdown_button.dart';
import 'package:ascenscia/app/modules/home/views/components/dropdown_button_projects.dart';
import 'package:ascenscia/app/modules/home/views/components/dropdown_button_studies.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FilterExperimentsOverlayProjectsStudies extends StatefulWidget {
  final NotebookAPI notebookAPI;
  const FilterExperimentsOverlayProjectsStudies({required this.notebookAPI});

  @override
  State<FilterExperimentsOverlayProjectsStudies> createState() =>
      _FilterExperimentsOverlayProjectsStudiesState();
}

class _FilterExperimentsOverlayProjectsStudiesState
    extends State<FilterExperimentsOverlayProjectsStudies> {
  HomeController controller = Get.find<HomeController>();

  @override
  Widget build(BuildContext context) {
    ExperimentCollection experimentCollection =
        widget.notebookAPI.getCollection();
    HomeController homeController = Get.find<HomeController>();
    var projectList = ['Any'];
    projectList.addAll(List.from(experimentCollection.projects.values));
    var studyList = ['Any'];
    studyList.addAll(List.from(experimentCollection.studies.values));
    List<String> groupList = [];
    groupList.addAll(List.from(experimentCollection.groups.values));
    if (groupList.length < 1) {
      throw ("NO GROUPS FOUND FOR USER..");
    }
    print(groupList);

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
                  color: Theme.of(context!).colorScheme.tertiary),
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
                          primary: Theme.of(context).colorScheme.shadow,
                        ),
                        onPressed: () {
                          Get.back();
                        },
                        child: Text(
                          "Back".toUpperCase(),
                          style: Theme.of(context).textTheme.button,
                        ),
                      )),
                      SizedBox(
                        width: 5,
                      ),
                      Expanded(
                          child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                           shadowColor: Colors.transparent,
                          primary: Theme.of(context).colorScheme.primary,
                        ),
                        onPressed: () {
                          homeController.resetPageData();
                          Get.back(closeOverlays: true);
                        },
                        child: Text(
                          "Apply".toUpperCase(),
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
