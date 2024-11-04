import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';
import 'package:flutter/material.dart';

class DropdownButtonFilterStudies extends StatefulWidget {
  // TODO: Remove widget as it is unused ???
  final List<String> dropDownitems;
  final String identifier;
  final HomeController homeController;

  const DropdownButtonFilterStudies(
      {Key? key,
      required this.dropDownitems,
      required this.identifier,
      required this.homeController})
      : super(key: key);

  @override
  State<DropdownButtonFilterStudies> createState() =>
      _DropdownButtonFilterStudiesState();
}

class _DropdownButtonFilterStudiesState
    extends State<DropdownButtonFilterStudies> with RestorationMixin {
  late HomeController homeController;
  RestorableString dropdownValue = RestorableString("");

  @override
  String? get restorationId => 'dropdown_button_studies';

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    registerForRestoration(dropdownValue, 'dropdownValue');
  }

  @override
  void initState() {
    homeController = widget.homeController;
    dropdownValue.value = widget.dropDownitems[0];
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
        padding: EdgeInsets.all(2),
        child: DropdownButton<String>(
          dropdownColor: Theme.of(context).colorScheme.secondary,
          value: dropdownValue.value,
          //icon: Icon(Icons.menu_book),
          style: TextStyle(color: Colors.white),
          // underline: Container(
          //   height: 2,
          //   color: Colors.deepPurpleAccent,
          // ),
          onChanged: (String? newValue) {
            setState(() {
              if (newValue != null) {
                dropdownValue.value = newValue;
                homeController
                    .setQueryParameters({widget.identifier: newValue});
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
