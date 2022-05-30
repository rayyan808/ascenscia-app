import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';

class DropDownButtonFilter extends StatefulWidget {
  final List<String> dropDownitems;
  final String identifier;
  final Function(Map<dynamic, String>) setQueryParameters;
  const DropDownButtonFilter({Key? key, required this.setQueryParameters, required this.dropDownitems, required this.identifier}) : super(key: key);

  @override
  State<DropDownButtonFilter> createState() => _DropDownButtonFilterState();
}


class _DropDownButtonFilterState extends State<DropDownButtonFilter> {
  String dropdownValue = "";
  @override
  void initState() {
    super.initState();
    dropdownValue = widget.dropDownitems[0];
  }



  @override
  Widget build(BuildContext context) {
    return Container(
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
            widget.setQueryParameters({widget.identifier: newValue});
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
        ));
  }
}