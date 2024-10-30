import 'package:ascenscia/app/data/models/experiment_collection.dart';
import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';
import 'package:ascenscia/app/modules/home/views/components/dropdown_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FilterOverlayLayerThree extends StatefulWidget {
  final HomeController homeController;

  const FilterOverlayLayerThree({required this.homeController});

  @override
  State<FilterOverlayLayerThree> createState() =>
      _FilterOverlayLayerThreeState();
}

class _FilterOverlayLayerThreeState extends State<FilterOverlayLayerThree> {
  late HomeController homeController;
  late ExperimentCollection experimentCollection;
  List<String> sciNoteExperimentList = [];

  @override
  void initState() {
    homeController = widget.homeController;
    experimentCollection = homeController.finalExperimentCollection;
    sciNoteExperimentList
        .addAll(List.from(experimentCollection.sciNoteExperiments.values));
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
                    "Filters Experiments",
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(color: Colors.white, fontSize: 24),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Text(
                    "Experiment",
                    style: Theme.of(context)
                        .textTheme
                        .displayLarge!
                        .copyWith(color: Colors.white, fontSize: 18),
                  ),
                  DropDownButtonFilter(
                    dropDownitems: sciNoteExperimentList,
                    identifier: "experiment",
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
                          homeController.resetPageData();
                          await homeController.setQueryParameters({
                            'experiment': homeController.dropDownLayerThree
                          });
                          homeController.getExperiments(null);
                          Get.back(closeOverlays: true);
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
