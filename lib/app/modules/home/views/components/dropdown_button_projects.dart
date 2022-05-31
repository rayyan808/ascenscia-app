import 'package:elementa/app/data/api/experiment_api.dart';
import 'package:elementa/app/modules/home/controllers/home_controller.dart';
import 'package:elementa/app/modules/home/views/components/dropdown_button_studies.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DropdownButtonFilterProjects extends StatefulWidget {
  final List<String> dropDownitems;
  List<String> dropdownItemsStudies;
  final String identifier;
  DropdownButtonFilterProjects({Key? key, required this.dropDownitems, required this.dropdownItemsStudies,  required this.identifier}) : super(key: key);

  @override
  State<DropdownButtonFilterProjects> createState() => _DropdownButtonFilterProjectsState();
}


class _DropdownButtonFilterProjectsState extends State<DropdownButtonFilterProjects> {
  HomeController controller = Get.find<HomeController>();
  String dropdownValue = "";
  bool showStudy = false;
  @override
  void initState() {
    super.initState();
    dropdownValue = widget.dropDownitems[0];
  }



  @override
  Widget build(BuildContext context) {

    ExperimentAPI experimentAPI = Get.find<ExperimentAPI>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
      onChanged: (String? newValue) {
        setState(() {
          if(newValue != null) {
            dropdownValue = newValue;
            experimentAPI.setQueryParameters({widget.identifier: newValue});
            if(newValue.toString() != 'Any'){
              print('Unblocking study dropdownfilter');
              showStudy = true;
            } else{
              showStudy = false;
            }

          } else {
            print("NULL DROP DOWN VALUE.");
          }
        });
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
          "${!showStudy ? "Choose project first" : "Study"}",
          style: Theme.of(context)
              .textTheme
              .headline1!
              .copyWith(color: Colors.white, fontSize: 18),
        ),
        !showStudy ? Container() :
        DropdownButtonFilterStudies(dropDownitems: experimentAPI.getCollection().studies.values.toList(), identifier: "study",),
    ]);
  }
}