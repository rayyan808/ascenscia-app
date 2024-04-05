import 'package:ascenscia/app/modules/elnlogin/controllers/eln_login_controller.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class RSpaceLoginForm extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _RSpaceLoginViewWithState();
  }
}

class _RSpaceLoginViewWithState extends State<RSpaceLoginForm> {
  ElnLoginController controller = Get.find();
  final List<String> items = ['RSpace Community', 'RSpace Demos', 'Custom'];
  String dropdownValue = "";
  String customUrlValue = "";

  @override
  void initState() {
    super.initState();
    dropdownValue = items[0];
    customUrlValue = "";
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          height: 40,
        ),
        SizedBox(
          height: 20,
        ),
        DropdownButton(
          items: items.map<DropdownMenuItem<String>>((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(value),
            );
          }).toList(),
          style: Theme.of(Get.context!)
              .textTheme
              .labelLarge!
              .copyWith(color: Theme.of(context).colorScheme.secondary),
          value: dropdownValue,
          onChanged: (String? newValue) {
            setState(() {
              if (newValue != null) {
                dropdownValue = newValue;
              }
            });
          },
          isExpanded: true,
        ),
        SizedBox(
          height: 10,
        ),
        dropdownValue == "Custom"
            ? TextFormField(
                initialValue: '',
                textInputAction: TextInputAction.done,
                style: Theme.of(context)
                    .textTheme
                    .labelLarge!
                    .copyWith(color: Theme.of(context).colorScheme.secondary),
                decoration: InputDecoration(
                    hintText: "Custom RSpace URL",
                    fillColor: Theme.of(context).colorScheme.surface),
                onChanged: (value) {
                  setState(() {
                    customUrlValue = value;
                  });
                },
              )
            : Container(),
        SizedBox(
          height: 10,
        ),
        TextFormField(
          initialValue: '',
          textInputAction: TextInputAction.done,
          style: Theme.of(context)
              .textTheme
              .labelLarge!
              .copyWith(color: Theme.of(context).colorScheme.secondary),
          decoration: InputDecoration(
              hintText: "RSpace API code",
              fillColor: Theme.of(context).colorScheme.surface),
          onChanged: (value) {
            controller.token = value;
          },
        ),
        SizedBox(
          height: 20,
        ),
        
        SizedBox(
          height: 45,
          width: MediaQuery.of(context).size.width * 0.7,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: UiConstants.primaryColor,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12))),
            onPressed: () {
              if (dropdownValue == "Custom" && customUrlValue != "") {
                //&& customUrlValue
                debugPrint('selected custom!');
                print(customUrlValue);
                controller.rSpaceLogin(customUrlValue.replaceAll(' ', ''));
              } else {
                controller.rSpaceLogin(
                    UiConstants.rspaceURLs[dropdownValue]!.replaceAll(' ', ''));
              }
            },
            child: Text("Login".toUpperCase(),
                style: Theme.of(Get.context!)
                    .textTheme
                    .labelLarge!
                    .copyWith(fontSize: 16)),
          ),
        ),
        SizedBox(
          height: 20,
        )
      ],
    );
  }
}
