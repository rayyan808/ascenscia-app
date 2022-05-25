import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class DropDownButtonFilter extends StatefulWidget {
  final List<String> dropDownitems;
  const DropDownButtonFilter({Key? key, required this.dropDownitems}) : super(key: key);

  @override
  State<DropDownButtonFilter> createState() => _DropDownButtonFilterState();
}

class _DropDownButtonFilterState extends State<DropDownButtonFilter> {
  String dropdownValue = '';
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