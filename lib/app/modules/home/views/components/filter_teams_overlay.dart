import 'package:ascenscia/app/data/models/experiment_collection.dart';
import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';
import 'package:ascenscia/app/modules/home/views/components/dropdown_button.dart';
import 'package:ascenscia/app/modules/home/views/components/filter_overlay_layer_two.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FilterTeamsOverlay extends StatefulWidget {
  final HomeController homeController;

  const FilterTeamsOverlay({
    required this.homeController,
  });

  @override
  State<FilterTeamsOverlay> createState() => _FilterTeamsOverlayState();
}

class _FilterTeamsOverlayState extends State<FilterTeamsOverlay> {
  late HomeController homeController;
  late ExperimentCollection experimentCollection;

  @override
  void initState() {
    homeController = widget.homeController;
    experimentCollection = homeController.finalExperimentCollection;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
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
                  Text(
                    "Filter Teams",
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(color: Colors.white, fontSize: 24),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Text(
                    "Team",
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(color: Colors.white, fontSize: 18),
                  ),
                  DropDownButtonFilter(
                    dropDownitems: teamList,
                    identifier: "team",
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
                            backgroundColor:
                                Theme.of(context).colorScheme.primary,
                            shadowColor: Colors.transparent),
                        onPressed: () async {
                          print(homeController.dropDownLayerOne);
                          await homeController.setQueryParameters(
                              {'team': homeController.dropDownLayerOne});
                         showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return FilterOverlayLayerTwo(
                            homeController: homeController,
                          );});},
                          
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
