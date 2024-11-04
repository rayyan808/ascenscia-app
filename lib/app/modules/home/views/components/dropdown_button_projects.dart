import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';

class DropdownButtonFilterProjects extends StatefulWidget {
  final HomeController homeController;
  final SettingsService settingsService;

  final List<String> dropDownitems;
  final List<String> dropDownItemsStudies;
  final String identifier;

  DropdownButtonFilterProjects({
    Key? key,
    required this.homeController,
    required this.settingsService,
    required this.dropDownitems,
    required this.dropDownItemsStudies,
    required this.identifier,
  }) : super(key: key);

  @override
  State<DropdownButtonFilterProjects> createState() =>
      _DropdownButtonFilterProjectsState();
}

class _DropdownButtonFilterProjectsState
    extends State<DropdownButtonFilterProjects> with RestorationMixin {
  RestorableString dropdownValue = RestorableString("");
  RestorableString dropdownValueStudies = RestorableString("");
  RestorableBool showStudy = RestorableBool(false);
  LoadingState studiesLoadingState = LoadingState.empty;
  late HomeController homeController;
  late SettingsService settingsService;

  @override
  String? get restorationId => 'dropdown_button_projects';

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    registerForRestoration(dropdownValue, 'dropdownValue');
    registerForRestoration(dropdownValueStudies, 'dropdownValueStudies');
    registerForRestoration(showStudy, 'showStudy');
  }

  @override
  void initState() {
    dropdownValue = RestorableString(widget.dropDownitems[0]);
    dropdownValueStudies = RestorableString(widget.dropDownItemsStudies[0]);
    studiesLoadingState = LoadingState.empty;
    homeController = widget.homeController;
    settingsService = widget.settingsService;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(
        height: 5,
      ),
      Container(
          padding: EdgeInsets.all(2),
          child: DropdownSearch<String>(
            popupProps: PopupProps.dialog(
              searchFieldProps: TextFieldProps(
                  autofocus: false,
                  decoration: InputDecoration(
                    icon: Icon(
                      Icons.search,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    hintText: 'Search',
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(5.0)),
                        borderSide: BorderSide(
                            color: Theme.of(context).colorScheme.primary)),
                  )),
              showSearchBox: true,
            ),
            items: widget.dropDownitems,
            selectedItem: dropdownValue.value,
            dropdownDecoratorProps: DropDownDecoratorProps(),
            onChanged: (String? newValue) async {
              studiesLoadingState = LoadingState.waiting;
              if (newValue != null) {
                homeController
                    .setQueryParameters({widget.identifier: newValue});
                dropdownValue.value = newValue;
                var newDrops = [''];
                debugPrint("CALL FROM DROPDOWN BUTTON");
                newDrops.addAll(homeController
                    .finalExperimentCollection.studies.values
                    .toList());
                if (newDrops.length > 0) {
                  Future.delayed(
                      Duration.zero,
                      () => setState(() {
                            widget.dropDownItemsStudies.addAll(newDrops);
                          })).then((value) => print(
                      "Injecting studies \n ${widget.dropDownItemsStudies}"));
                  setState(() {
                    dropdownValueStudies.value = widget.dropDownItemsStudies[0];
                    studiesLoadingState = LoadingState.done;
                  });
                } else {
                  Future.delayed(
                      Duration.zero,
                      () => setState(() {
                            studiesLoadingState = LoadingState.done;
                          })).then((value) =>
                      debugPrint("NO STUDIES FOUND ASSINGING TO NULL"));
                }
              } else {
                throw ("NULL DROP DOWN VALUE.");
              }
            },
          )),
      SizedBox(
        height: 5,
      ),
      SizedBox(
        height: 20,
      ),
      Text(
        "${settingsService.getAPI() == "SciNote" ? "Experiment" : "Study"}",
        style: Theme.of(context)
            .textTheme
            .displayLarge!
            .copyWith(color: Colors.white, fontSize: 18),
      ),
      SizedBox(
        height: 5,
      ),
      widget.dropDownItemsStudies.isEmpty
          ? Container()
          : Container(
              padding: EdgeInsets.all(2),
              child: studiesLoadingState == LoadingState.waiting
                  ? CircularProgressIndicator(
                      color: Colors.white,
                    )
                  : DropdownSearch<String>(
                      popupProps: PopupProps.dialog(
                        searchFieldProps: TextFieldProps(
                            autofocus: false,
                            decoration: InputDecoration(
                              icon: Icon(
                                Icons.search,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              hintText: 'Search',
                              focusedBorder: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(5.0)),
                                  borderSide: BorderSide(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary)),
                            )),
                        showSearchBox: true,
                      ),
                      items: widget.dropDownItemsStudies,
                      selectedItem: dropdownValueStudies.value,
                      dropdownDecoratorProps: DropDownDecoratorProps(

                          // dropdownSearchDecoration: InputDecoration(
                          //   labelText: "Study",
                          //   hintText: "country in menu mode",
                          // ),
                          ),
                      onChanged: (String? newValue) {
                        setState(() {
                          if (newValue != null) {
                            setState(() {
                              //dropdownValue = widget.dropDownitems[0];
                            });
                            dropdownValueStudies.value = newValue;
                            homeController
                                .setQueryParameters({'study': newValue});
                          } else {
                            debugPrint("NULL DROP DOWN VALUE.");
                          }
                        });
                      },
                    ))
    ]);
  }
}
