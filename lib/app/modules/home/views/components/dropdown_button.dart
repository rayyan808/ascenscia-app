import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';

class DropDownButtonFilter extends StatefulWidget {
  const DropDownButtonFilter({Key? key}) : super(key: key);

  @override
  State<DropDownButtonFilter> createState() => _DropDownButtonFilterState();
}

class _DropDownButtonFilterState extends State<DropDownButtonFilter> {
  String dropdownValue = 'Study';

  @override
  Widget build(BuildContext context) {
    return Container(
        padding: EdgeInsets.all(2),
        child: DropdownButton<String>(
      value: dropdownValue,
      //icon: Icon(Icons.menu_book),
      style: TextStyle(color: UiConstants.secondaryColor),
      // underline: Container(
      //   height: 2,
      //   color: Colors.deepPurpleAccent,
      // ),
      onChanged: (String? newValue) {
        setState(() {
          dropdownValue = newValue!;
        });
      },
      items: <String>['Study', 'Two', 'Free', 'Four']
          .map<DropdownMenuItem<String>>((String value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(value),
        );
      }).toList(),
        ));
  }
}