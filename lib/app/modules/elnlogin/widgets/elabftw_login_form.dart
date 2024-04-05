import 'package:ascenscia/app/modules/elnlogin/controllers/eln_login_controller.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ElabFTWLoginForm extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _ElabFTWLoginViewWithState();
  }
}

class _ElabFTWLoginViewWithState extends State<ElabFTWLoginForm> {
  ElnLoginController controller = Get.find();

  TextEditingController textEditingControllerUrl = TextEditingController();
  TextEditingController textEditingControllerApiKey = TextEditingController();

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
        Column(
          children: [
            TextFormField(
              controller: textEditingControllerUrl,
              textInputAction: TextInputAction.done,
              style: Theme.of(context)
                  .textTheme
                  .labelLarge!
                  .copyWith(color: Theme.of(context).colorScheme.secondary),
              decoration: InputDecoration(
                  hintText: "Connection url",
                  fillColor: Theme.of(context).colorScheme.surface),
              onChanged: (value) {
                controller.connectionUrl = value;
              },
            ),
            SizedBox(
              height: 20,
            ),
            TextFormField(
              controller: textEditingControllerApiKey,
              style: Theme.of(context)
                  .textTheme
                  .labelLarge!
                  .copyWith(color: Theme.of(context).colorScheme.secondary),
              textInputAction: TextInputAction.done,
              obscureText: true,
              decoration: InputDecoration(
                  hintText: "API Key",
                  fillColor: Theme.of(context).colorScheme.surface),
              onChanged: (value) {
                controller.apiKey = value;
              },
            ),
          ],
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
              if (textEditingControllerUrl.text.isEmpty ||
                  textEditingControllerApiKey.text.isEmpty) {
                controller.notificationService.notifyClientError(
                    "Unable to login: Not all fields are filled in.");
              } else {
                controller.elabFTWLogin();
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
