import 'package:ascenscia/app/app_api_url.dart';
import 'package:ascenscia/app/modules/elnlogin/controllers/eln_login_controller.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BioviaLoginForm extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _BioviaLoginViewWithState();
  }
}

class _BioviaLoginViewWithState extends State<BioviaLoginForm> {
  ElnLoginController controller = Get.find();

  TextEditingController textEditingControllerUsername = TextEditingController();
  TextEditingController textEditingControllerPassword = TextEditingController();
  TextEditingController textEditingControllerUrl =
      TextEditingController(text: BioviaApi.standardBioviaUrl);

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
          controller: textEditingControllerUsername,
          style: Theme.of(context)
              .textTheme
              .labelLarge!
              .copyWith(color: Theme.of(context).colorScheme.secondary),
          textInputAction: TextInputAction.done,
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
          controller: textEditingControllerPassword,
          style: Theme.of(context)
              .textTheme
              .labelLarge!
              .copyWith(color: Theme.of(context).colorScheme.secondary),
          textInputAction: TextInputAction.next,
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
        TextFormField(
          controller: textEditingControllerUrl,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
              hintText: "URL",
              fillColor: Theme.of(context).colorScheme.surface),
          onChanged: (value) {
            controller.url = value;
          },
        ),
        SizedBox(height: 20),
        SizedBox(
          height: 45,
          width: MediaQuery.of(context).size.width * 0.7,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: UiConstants.primaryColor,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12))),
            onPressed: () {
              if (textEditingControllerUsername.text.isEmpty ||
                  textEditingControllerPassword.text.isEmpty ||
                  textEditingControllerUrl.text.isEmpty) {
                controller.notificationService.notifyClientError(
                    "Unable to login: Not all fields are filled in.");
              } else {
                controller.bioviaLogin();
              }
            },
            child: Text(
              "Login".toUpperCase(),
              style: Theme.of(Get.context!).textTheme.labelLarge,
            ),
          ),
        ),
        SizedBox(
          height: 20,
        ),
      ],
    );
  }
}
