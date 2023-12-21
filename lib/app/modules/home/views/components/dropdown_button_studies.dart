import 'package:ascenscia/app/data/api/notebook_api.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DropdownButtonFilterStudies extends StatefulWidget {
  final List<String> dropDownitems;
  final String identifier;
  const DropdownButtonFilterStudies(
      {Key? key, required this.dropDownitems, required this.identifier})
      : super(key: key);

  @override
  State<DropdownButtonFilterStudies> createState() =>
      _DropdownButtonFilterStudiesState();
}

class _DropdownButtonFilterStudiesState
    extends State<DropdownButtonFilterStudies> {
  String dropdownValue = "";
  @override
  void initState() {
    super.initState();
    dropdownValue = widget.dropDownitems[0];
  }

  @override
  Widget build(BuildContext context) {
    NotebookAPI notebookAPI = Get.find<NotebookAPI>();
    return Container(
        padding: EdgeInsets.all(2),
        child: DropdownButton<String>(
          dropdownColor: Theme.of(context).colorScheme.secondary,
          value: dropdownValue,
          //icon: Icon(Icons.menu_book),
          style: TextStyle(color: Colors.white),
          // underline: Container(
          //   height: 2,
          //   color: Colors.deepPurpleAccent,
          // ),
          onChanged: (String? newValue) {
            setState(() {
              if (newValue != null) {
                dropdownValue = newValue;
                notebookAPI.setQueryParameters({widget.identifier: newValue});
              } else {
                debugPrint("NULL DROP DOWN VALUE.");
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
        ));
  }
}
