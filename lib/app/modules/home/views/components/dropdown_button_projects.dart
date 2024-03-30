import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/api/notebook_api.dart';
import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DropdownButtonFilterProjects extends StatefulWidget {
  final HomeController homeController = Get.find();
  final List<String> dropDownitems;
  final List<String> dropDownItemsStudies;
  final String identifier;
  DropdownButtonFilterProjects(
      {Key? key,
      required this.dropDownitems,
      required this.dropDownItemsStudies,
      required this.identifier})
      : super(key: key);

  @override
  State<DropdownButtonFilterProjects> createState() =>
      _DropdownButtonFilterProjectsState();
}

class _DropdownButtonFilterProjectsState
    extends State<DropdownButtonFilterProjects> {
  HomeController homeController = Get.find<HomeController>();
  String dropdownValue = "";
  String dropdownValueStudies = "";
  bool showStudy = false;
  LoadingState studiesLoadingState = LoadingState.empty;

  @override
  void initState() {
    super.initState();
    dropdownValue = widget.dropDownitems[0];
    dropdownValueStudies = widget.dropDownItemsStudies[0];
    studiesLoadingState = LoadingState.empty;
  }

  @override
  Widget build(BuildContext context) {
    NotebookAPI notebookAPI = Get.find<NotebookAPI>();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(
        height: 5,
      ),
      Container(
          padding: EdgeInsets.all(2),
          child: DropdownSearch<String>(
            popupProps: PopupProps.dialog(
              searchFieldProps: TextFieldProps(
                  autofocus: true,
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
            selectedItem: dropdownValue,
            dropdownDecoratorProps: DropDownDecoratorProps(
                // dropdownSearchDecoration: InputDecoration(
                //   labelText: "Menu mode",
                //   hintText: "country in menu mode",
                // ),
                ),
            onChanged: (String? newValue) async {
              studiesLoadingState = LoadingState.waiting;
              if (newValue != null) {
                homeController
                    .setQueryParameters({widget.identifier: newValue});
                dropdownValue = newValue;
                var newDrops = ['Any'];
                print("CALL FROM DROPDOWN BUTTON");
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
                    dropdownValueStudies = widget.dropDownItemsStudies[0];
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
        "${widget.dropDownItemsStudies.isEmpty ? "Choose project first" : "Study"}",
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
                            autofocus: true,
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
                      selectedItem: dropdownValueStudies,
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
                            dropdownValueStudies = newValue;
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
