import 'package:ascenscia/app/data/api/notebook_api.dart';
import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DropDownButtonFilter extends StatefulWidget {
  final List<String> dropDownitems;
  final String identifier;
  const DropDownButtonFilter(
      {Key? key, required this.dropDownitems, required this.identifier})
      : super(key: key);

  @override
  State<DropDownButtonFilter> createState() => _DropDownButtonFilterState();
}

class _DropDownButtonFilterState extends State<DropDownButtonFilter> {
  String dropdownValue = "";
  HomeController homeController = Get.find<HomeController>();
  @override
  void initState() {
    super.initState();
    dropdownValue = widget.dropDownitems[0];
  }

  @override
  Widget build(BuildContext context) {
    return Container(
        padding: EdgeInsets.all(2),
        child: DropdownSearch<String>(
            popupProps: PopupProps.dialog(
              showSelectedItems: true,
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
            onChanged: (String? newValue) {
              setState(() {
                if (newValue != null) {
                  dropdownValue = newValue;
                  homeController
                      .setQueryParameters({widget.identifier: newValue});
                  //   this.reassemble();
                } else {
                  debugPrint("NULL DROP DOWN VALUE.");
                }
              });
            }));
  }
}
