import 'package:ascenscia/app/modules/elnlogin/controllers/eln_login_controller.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LabFolderLoginForm extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _LabFolderLoginViewWithState();
  }
}

class _LabFolderLoginViewWithState extends State<LabFolderLoginForm> {
  ElnLoginController controller = Get.find();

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
        TextFormField(
          initialValue: '',
          textInputAction: TextInputAction.done,
          style: Theme.of(context)
              .textTheme
              .labelLarge!
              .copyWith(color: Theme.of(context).colorScheme.secondary),
          decoration: InputDecoration(
              hintText: "Username",
              fillColor: Theme.of(context).colorScheme.surface),
          onChanged: (value) {
            controller.username = value;
          },
        ),
        SizedBox(
          height: 20,
        ),
        TextFormField(
          initialValue: '',
          textInputAction: TextInputAction.done,
          style: Theme.of(context)
              .textTheme
              .labelLarge!
              .copyWith(color: Theme.of(context).colorScheme.secondary),
          obscureText: true,
          decoration: InputDecoration(
              hintText: "Password",
              fillColor: Theme.of(context).colorScheme.surface),
          onChanged: (value) {
            controller.password = value;
          },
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
                  controller.labFolderLogin();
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
}
