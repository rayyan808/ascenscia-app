import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';

class DropDownButtonFilter extends StatefulWidget {
  final HomeController homeController;

  final List<String> dropDownitems;
  final String identifier;

  const DropDownButtonFilter({
    Key? key,
    required this.homeController,
    required this.dropDownitems,
    required this.identifier,
  }) : super(key: key);

  @override
  State<DropDownButtonFilter> createState() => _DropDownButtonFilterState();
}

class _DropDownButtonFilterState extends State<DropDownButtonFilter>
    with RestorationMixin {
  late HomeController homeController;
  RestorableString dropdownValue = RestorableString("");

  @override
  String? get restorationId => 'dropdown_button';

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    registerForRestoration(dropdownValue, 'dropdownValue');
  }

  @override
  void initState() {
    homeController = widget.homeController;
    dropdownValue = RestorableString(widget.dropDownitems[0]);

    if (widget.identifier == "team" || widget.identifier == "group" || widget.identifier == "project") {
      homeController.dropDownLayerOne = widget.dropDownitems[0];
    } else if (widget.identifier == "project") {
      homeController.dropDownLayerTwo = widget.dropDownitems[0];
    } else if (widget.identifier == "experiment" ||
        widget.identifier == "studies") {
      homeController.dropDownLayerThree = widget.dropDownitems[0];
    }
    super.initState();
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
            selectedItem: dropdownValue.value,
            dropdownDecoratorProps: DropDownDecoratorProps(),
            onChanged: (String? newValue) {
              setState(() {
                if (newValue != null) {
                  dropdownValue.value = newValue;
                  if (widget.identifier == "team" ||
                      widget.identifier == "group" || 
                      widget.identifier == "project"
                      ) {
                    homeController.dropDownLayerOne = newValue;
                  } else if (widget.identifier == "project") {
                    homeController.dropDownLayerTwo = newValue;
                  } else if (widget.identifier == "experiment" ||
                      widget.identifier == "studies") {
                    homeController.dropDownLayerThree = newValue;
                  }
                } else {
                  debugPrint("NULL DROP DOWN VALUE.");
                }
              });
            }));
  }
}
