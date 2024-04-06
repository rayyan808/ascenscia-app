import 'package:ascenscia/app/modules/elnlogin/controllers/eln_login_controller.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ElnLoginForm extends StatefulWidget {
  final String eln;
  final List<FormItem> formItems;
  final List<String>? dropdownItems;
  final Function(String)? selectedDropdown;
  final Function()? onPressed;

  const ElnLoginForm({
    super.key,
    required this.eln,
    required this.formItems,
    this.dropdownItems,
    this.selectedDropdown,
    this.onPressed,
  });

  @override
  State<ElnLoginForm> createState() => _ElnLoginFormState();
}

class _ElnLoginFormState extends State<ElnLoginForm> {
  ElnLoginController controller = Get.find<ElnLoginController>();
  List<String>? _dropDownItems;
  String? _dropdownValue;
  late List<FormItem> _shownFormItems;

  @override
  void initState() {
    super.initState();
    _dropDownItems = widget.dropdownItems;
    _dropdownValue = _dropDownItems?[0];
    _shownFormItems = shownFormItems(_dropdownValue ?? null);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Dropdown
        if (_dropDownItems != null) ...[
          DropdownButton(
            items:
                _dropDownItems?.map<DropdownMenuItem<String>>((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(value),
              );
            }).toList(),
            style: Theme.of(Get.context!)
                .textTheme
                .labelLarge!
                .copyWith(color: Theme.of(context).colorScheme.secondary),
            value: _dropdownValue,
            onChanged: (String? newValue) {
              setState(() {
                if (newValue != null) {
                  _dropdownValue = newValue;
                  _shownFormItems = shownFormItems(newValue);
                  selectedDropdownItem(newValue);
                }
              });
            },
            isExpanded: true,
          ),
        ],

        ListView.builder(
          shrinkWrap: true,
          itemCount: _shownFormItems.length,
          itemBuilder: ((context, index) {
            return Column(
              children: [
                SizedBox(
                  height: 20,
                ),
                TextFormField(
                    initialValue: _shownFormItems[index].initialValue ?? '',
                    style: Theme.of(context).textTheme.labelLarge!.copyWith(
                        color: Theme.of(context).colorScheme.secondary),
                    textInputAction: TextInputAction.done,
                    obscureText: _shownFormItems[index].obscureText == true,
                    decoration: InputDecoration(
                        hintText: _shownFormItems[index].hintText,
                        fillColor: Theme.of(context).colorScheme.surface),
                    onChanged: _shownFormItems[index].onChanged),
              ],
            );
          }),
        ),
        SizedBox(
          height: 20,
        ),
        Column(
          children: [
            SizedBox(
              height: 45,
              width: MediaQuery.of(context).size.width * 0.7,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: UiConstants.primaryColor,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12))),
                onPressed: widget.onPressed ??
                    () {
                      controller.login(widget.eln);
                    },
                child: Text(
                  "Login".toUpperCase(),
                  style: Theme.of(Get.context!).textTheme.labelLarge,
                ),
              ),
            ),
          ],
        ),
        SizedBox(
          height: 20,
        ),
      ],
    );
  }

  void selectedDropdownItem(String dropdownValue) {
    widget.selectedDropdown!(dropdownValue);
  }

  List<FormItem> shownFormItems(String? dropdownValue) {
    switch (dropdownValue) {
      case "RSpace Community":
        return [widget.formItems[1]];
      case "RSpace Demos":
        return [widget.formItems[1]];
      default:
        return widget.formItems;
    }
  }
}

class FormItem {
  final String hintText;
  final Function(String) onChanged;
  final bool? obscureText;
  final String? initialValue;

  FormItem(
      {required this.hintText,
      required this.onChanged,
      this.obscureText,
      this.initialValue});
}
