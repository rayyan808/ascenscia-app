import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';

class NestedFilterDropdown extends StatefulWidget {
  final HomeController homeController;
  final List<String> dropDownitems;
  final String identifier;
  final void Function(String? filtervalue) onChanged;

  const NestedFilterDropdown({
    Key? key,
    required this.homeController,
    required this.dropDownitems,
    required this.identifier, 
    required this.onChanged,
  }) : super(key: key);

  @override
  State<NestedFilterDropdown> createState() => _NestedFilterDropdownState();
}

class _NestedFilterDropdownState extends State<NestedFilterDropdown>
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
            onChanged: widget.onChanged));
  }
}
