import 'package:elementa/app/data/models/experiment_collection.dart';
import 'package:elementa/app/modules/home/views/components/dropdown_button.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FilterExperimentsOverlay extends StatelessWidget {
  final Function(Map<dynamic, String>) setQueryParameters;
  final Function() resetPageData;
  final ExperimentCollection experimentCollection;
  const FilterExperimentsOverlay({required this.setQueryParameters, required this.resetPageData, required this.experimentCollection});

  @override
  Widget build(BuildContext context) {
    var projectList = ['Any']; projectList.addAll(List.from(experimentCollection.projects.values));
    var studyList = ['Any']; studyList.addAll(List.from(experimentCollection.studies.values));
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
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Filters",
                    style: Theme.of(context)
                        .textTheme
                        .headline1!
                        .copyWith(color: Colors.white, fontSize: 24),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Text(
                    "Group",
                    style: Theme.of(context)
                        .textTheme
                        .headline1!
                        .copyWith(color: Colors.white, fontSize: 18),
                  ),
                  DropDownButtonFilter(setQueryParameters: setQueryParameters, dropDownitems: List.from(experimentCollection.groups.values), identifier: "group",),
                  SizedBox(
                    height: 20,
                  ),
                  Text(
                    "Project",
                    style: Theme.of(context)
                        .textTheme
                        .headline1!
                        .copyWith(color: Colors.white, fontSize: 18),
                  ),
                  DropDownButtonFilter(setQueryParameters: setQueryParameters, dropDownitems: projectList, identifier: "project",),
                  SizedBox(
                    height: 20,
                  ),
                  Text(
                    "Study",
                    style: Theme.of(context)
                        .textTheme
                        .headline1!
                        .copyWith(color: Colors.white, fontSize: 18),
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  DropDownButtonFilter(setQueryParameters: setQueryParameters, dropDownitems: studyList, identifier: "study",),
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
                      SizedBox(
                        width: 5,
                      ),
                      Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              primary: UiConstants.primaryColor,
                            ),
                            onPressed: () {
                              resetPageData();
                              Get.back();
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
