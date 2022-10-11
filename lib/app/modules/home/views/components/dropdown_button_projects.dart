import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/api/notebook_api.dart';
import 'package:elementa/app/modules/home/controllers/home_controller.dart';
import 'package:elementa/app/modules/home/views/components/dropdown_button_studies.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DropdownButtonFilterProjects extends StatefulWidget {
  HomeController homeController = Get.find();
  final List<String> dropDownitems;
  List<String> dropDownItemsStudies;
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
      Container(
          padding: EdgeInsets.all(2),
          child: DropdownButton<String>(
            dropdownColor: UiConstants.secondaryColor,
            value: dropdownValue,
            //icon: Icon(Icons.menu_book),
            style: TextStyle(color: Colors.white),
            // underline: Container(
            //   height: 2,
            //   color: Colors.deepPurpleAccent,
            // ),
            onChanged: (String? newValue) async {
              studiesLoadingState = LoadingState.waiting;
              if (newValue != null) {
                await notebookAPI
                    .setQueryParameters({widget.identifier: newValue});
                dropdownValue = newValue;
                var newDrops = ['Any'];
                newDrops.addAll(
                    notebookAPI.getCollection().studies.values.toList());
                if (newDrops.length > 0) {
                  Future.delayed(
                      Duration.zero,
                      () => setState(() {
                            widget.dropDownItemsStudies = newDrops;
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
                            widget.dropDownItemsStudies = [];
                            studiesLoadingState = LoadingState.done;
                          })).then(
                      (value) => print("NO STUDIES FOUND ASSINGING TO NULL"));
                }
              } else {
                throw ("NULL DROP DOWN VALUE.");
              }
            },
            isExpanded: true,
            items: widget.dropDownitems
                .map<DropdownMenuItem<String>>((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(value),
              );
            }).toList(),
          )),
      SizedBox(
        height: 5,
      ),
      SizedBox(
        height: 20,
      ),
      Text(
        "${widget.dropDownItemsStudies == null ? "Choose project first" : "Study"}",
        style: Theme.of(context)
            .textTheme
            .headline1!
            .copyWith(color: Colors.white, fontSize: 18),
      ),
      widget.dropDownItemsStudies == null
          ? Container()
          : Container(
              padding: EdgeInsets.all(2),
              child: studiesLoadingState == LoadingState.waiting ? CircularProgressIndicator(color: Colors.white,) :
              DropdownButton<String>(
                dropdownColor: UiConstants.secondaryColor,
                value: dropdownValueStudies,
                //icon: Icon(Icons.menu_book),
                style: TextStyle(color: Colors.white),
                // underline: Container(
                //   height: 2,
                //   color: Colors.deepPurpleAccent,
                // ),
                onChanged: (String? newValue) {
                  setState(() {
                    if (newValue != null) {
                      setState(() {
                        //dropdownValue = widget.dropDownitems[0];
                      });
                      dropdownValueStudies = newValue;
                      notebookAPI.setQueryParameters({'study': newValue});
                    } else {
                      print("NULL DROP DOWN VALUE.");
                    }
                  });
                },
                isExpanded: true,
                items: widget.dropDownItemsStudies
                    .map<DropdownMenuItem<String>>((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
              ))
    ]);
  }
}
