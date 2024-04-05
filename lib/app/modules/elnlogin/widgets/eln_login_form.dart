import 'package:ascenscia/app/modules/elnlogin/controllers/eln_login_controller.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ElnLoginForm extends StatefulWidget {
  final String eln;
  final List<FormItem> formItems;
  final List<String>? dropdownItems;

  const ElnLoginForm(
      {super.key,
      required this.eln,
      required this.formItems,
      this.dropdownItems});

  @override
  State<ElnLoginForm> createState() => _ElnLoginFormState();
}

class _ElnLoginFormState extends State<ElnLoginForm> {
  ElnLoginController controller = Get.find<ElnLoginController>();
  // List<String>? _dropdownItems;
  // String? _dropdownValue;

  @override
  void initState() {
    super.initState();
    // _dropdownItems = widget.dropdownItems;
    // _dropdownValue = widget.dropdownItems?[0];
    // _customUrlValue = "";
  }

  @override
  Widget build(BuildContext context) {
    //

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Dropdown
        // if (_dropdownItems != null) ...[
        //   DropdownButton(
        //     items:
        //         _dropdownItems?.map<DropdownMenuItem<String>>((String value) {
        //       return DropdownMenuItem<String>(
        //         value: value,
        //         child: Text(value),
        //       );
        //     }).toList(),
        //     style: Theme.of(Get.context!)
        //         .textTheme
        //         .labelLarge!
        //         .copyWith(color: Theme.of(context).colorScheme.secondary),
        //     value: _dropdownValue,
        //     onChanged: (String? newValue) {
        //       setState(() {
        //         print(newValue);
        //         if (newValue != null) {
        //           _dropdownValue = newValue;
        //         }
        //       });
        //     },
        //     isExpanded: true,
        //   ),
        // ],

        // TextFormFields
        ListView.builder(
          shrinkWrap: true,
          itemCount: widget.formItems.length,
          itemBuilder: ((context, index) {
            return Column(
              children: [
                SizedBox(
                  height: 20,
                ),
                TextFormField(
                    initialValue: widget.formItems[index].initialValue ?? '',
                    style: Theme.of(context).textTheme.labelLarge!.copyWith(
                        color: Theme.of(context).colorScheme.secondary),
                    textInputAction: TextInputAction.done,
                    obscureText: widget.formItems[index].obscureText == true,
                    decoration: InputDecoration(
                        hintText: widget.formItems[index].hintText,
                        fillColor: Theme.of(context).colorScheme.surface),
                    onChanged: widget.formItems[index].onChanged),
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
                onPressed: () {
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

      // ],
      // ],
    );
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
