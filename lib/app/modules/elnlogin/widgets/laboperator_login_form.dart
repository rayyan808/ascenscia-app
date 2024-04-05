import 'package:ascenscia/app/modules/elnlogin/controllers/eln_login_controller.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LabOperatorLoginForm extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _LabOperatorLoginViewWithState();
  }
}

class _LabOperatorLoginViewWithState extends State<LabOperatorLoginForm> {
  ElnLoginController controller = Get.find();

  TextEditingController textEditingControllerOrg = TextEditingController();
  TextEditingController textEditingControllerClientID = TextEditingController();
  TextEditingController textEditingControllerSecret = TextEditingController();

  bool _isVisible = true;

  final List<FocusNode> _focusNodes = [FocusNode(), FocusNode(), FocusNode()];

  @override
  void initState() {
    super.initState();
    _focusNodes.forEach((element) {
      element.addListener(() {
        if (element.hasFocus) {
          setState(() {
            _isVisible = false;
            print(_isVisible);
          });
        } else {
          setState(() {
            _isVisible = true;
          });
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Visibility(
            visible: _isVisible,
            child: Column(children: [
              SizedBox(
                height: 40,
              ),
            ])),
        SizedBox(
          height: 20,
        ),
        TextFormField(
          controller: textEditingControllerOrg,
          focusNode: _focusNodes[0],
          textInputAction: TextInputAction.next,
          style: Theme.of(context)
              .textTheme
              .labelLarge!
              .copyWith(color: Theme.of(context).colorScheme.secondary),
          decoration: InputDecoration(
              hintText: "Organization Name",
              fillColor: Theme.of(context).colorScheme.surface),
          onChanged: (value) {
            controller.orgName = value;
          },
        ),
        SizedBox(
          height: 10,
        ),
        TextFormField(
          controller: textEditingControllerClientID,
          focusNode: _focusNodes[1],
          textInputAction: TextInputAction.next,
          style: Theme.of(context)
              .textTheme
              .labelLarge!
              .copyWith(color: Theme.of(context).colorScheme.secondary),
          decoration: InputDecoration(
              hintText: "App ID",
              fillColor: Theme.of(context).colorScheme.surface),
          onChanged: (value) {
            controller.appid = value;
          },
        ),
        SizedBox(
          height: 10,
        ),
        TextFormField(
          controller: textEditingControllerSecret,
          focusNode: _focusNodes[2],
          textInputAction: TextInputAction.done,
          style: Theme.of(context)
              .textTheme
              .labelLarge!
              .copyWith(color: Theme.of(context).colorScheme.secondary),
          decoration: InputDecoration(
              hintText: "Secret",
              fillColor: Theme.of(context).colorScheme.surface),
          onChanged: (value) {
            controller.secret = value;
          },
        ),
        SizedBox(
          height: 20,
        ),
        Column(children: [
          SizedBox(
            height: 45,
            width: MediaQuery.of(context).size.width * 0.7,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: UiConstants.primaryColor,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12))),
              onPressed: () {
                if (textEditingControllerClientID.text.isEmpty ||
                    textEditingControllerOrg.text.isEmpty ||
                    textEditingControllerSecret.text.isEmpty) {
                  controller.notificationService.notifyClientError(
                      "Unable to login: Not all fields are filled in.");
                } else {
                  controller.labOperatorLogin();
                }
              },
              child: Text(
                "Login".toUpperCase(),
                style: Theme.of(Get.context!).textTheme.labelLarge,
              ),
            ),
          ),
        ]),
        SizedBox(
          height: 20,
        ),
      ],
    );
  }
}
