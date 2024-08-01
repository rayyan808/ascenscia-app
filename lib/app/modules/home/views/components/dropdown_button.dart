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
    if(widget.identifier == "team" || widget.identifier == "group"){
       debugPrint('SETTING TO FIRST TEAM ${widget.dropDownitems[0]}');
        homeController.dropDownLayerOne = widget.dropDownitems[0];
    } else if(widget.identifier == "project"){
        homeController.dropDownLayerTwo = widget.dropDownitems[0];
         debugPrint('SETTING TO FIRST PROJECT ${widget.dropDownitems[0]}');
    } else if(widget.identifier == "experiment" || widget.identifier == "studies"){
      debugPrint('SETTING TO FIRST EXPERIMENT ${widget.dropDownitems[0]}');
      homeController.dropDownLayerThree = widget.dropDownitems[0];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
        padding: EdgeInsets.all(2),
        child: DropdownSearch<String>(
            popupProps: PopupProps.dialog(
              showSelectedItems: true,
              showSearchBox: widget.dropDownitems.length > 5 ? true : false,
            ),
            items: widget.dropDownitems,
            selectedItem: dropdownValue,
            dropdownDecoratorProps: DropDownDecoratorProps(
                ),
            onChanged: (String? newValue) {
              setState(() {
                if (newValue != null) {
                  dropdownValue = newValue;
                  if(widget.identifier == "team" || widget.identifier == "group"){
                    homeController.dropDownLayerOne = newValue;
                  } else if(widget.identifier == "project"){
                    homeController.dropDownLayerTwo = newValue;
                  } else if(widget.identifier == "experiment" || widget.identifier == "studies"){
                    homeController.dropDownLayerThree = newValue;
                  }
                } else {
                  debugPrint("NULL DROP DOWN VALUE.");
                }
              });
            }));
  }
}
