import 'package:ascenscia/app/data/models/experiment_collection.dart';
import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';
import 'package:ascenscia/app/modules/home/views/components/dropdown_button.dart';
import 'package:ascenscia/app/modules/home/views/components/filter_overlay_layer_three.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FilterOverlayLayerTwo extends StatefulWidget {
  final HomeController homeController;

  const FilterOverlayLayerTwo({required this.homeController});

  @override
  State<FilterOverlayLayerTwo> createState() => _FilterOverlayLayerTwoState();
}

class _FilterOverlayLayerTwoState extends State<FilterOverlayLayerTwo> {
  late HomeController homeController;
  late ExperimentCollection experimentCollection;
  List<String> projectList = [];

  @override
  void initState() {
    homeController = widget.homeController;
    experimentCollection = homeController.finalExperimentCollection;
    projectList.addAll(List.from(experimentCollection.projects.values));
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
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
                    "Filter Projects",
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(color: Colors.white, fontSize: 24),
                  ),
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
                          await homeController.setQueryParameters(
                              {'project': homeController.dropDownLayerTwo});
                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return FilterOverlayLayerThree(
                              homeController: homeController);});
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
