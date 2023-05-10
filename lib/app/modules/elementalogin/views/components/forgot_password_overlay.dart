import 'package:elementa/app/modules/elementalogin/controllers/elementa_login_controller.dart';
import 'package:elementa/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

class ForgotPasswordOverlay extends StatelessWidget {
  final ElementaLoginController controller =
      Get.find<ElementaLoginController>();
  String recoveryEmail = '';
  String recoveryOrganization = '';
  String recoveryUrl = 'https://elementalabs.app/';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.7),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            controller.passwordSpinner
                ? CircularProgressIndicator(color: Colors.white)
                : Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: UiConstants.modalBackground),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Forgot password",
                          style: Theme.of(context)
                              .textTheme
                              .headline1!
                              .copyWith(color: Colors.white, fontSize: 24),
                        ),
                        SizedBox(
                          height: 20,
                        ),
                        Text(
                          "Please fill in the email you use as a username so we can send you a recovery email! Check your spam folder as well.",
                          style: TextStyle(color: Colors.white),
                        ),
                        SizedBox(
                          height: 20,
                        ),
                        TextFormField(
                          initialValue: recoveryEmail,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(hintText: "Email"),
                          onChanged: (value) {
                            recoveryEmail = value;
                          },
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        TextFormField(
                          initialValue: recoveryOrganization,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(hintText: "Organization"),
                          onChanged: (value) {
                            recoveryOrganization = value;
                          },
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        TextFormField(
                          initialValue: recoveryUrl,
                          textInputAction: TextInputAction.done,
                          decoration: InputDecoration(hintText: "Url"),
                          onChanged: (value) {
                            recoveryUrl = value;
                          },
                        ),
                        SizedBox(
                          height: 30,
                        ),
                        Row(
                          children: [
                            Expanded(
                                child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                primary: UiConstants.secondaryColor,
                              ),
                              onPressed: () {
                                Get.back();
                              },
                              child: Text(
                                "Back".toUpperCase(),
                                style: Theme.of(context).textTheme.button,
                              ),
                            )),
                            SizedBox(
                              width: 5,
                            ),
                            Expanded(
                                child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                primary: UiConstants.primaryColor,
                              ),
                              onPressed: () {
                                controller.resetPassword(recoveryEmail,
                                    recoveryOrganization, recoveryUrl);
                                Get.back();
                              },
                              child: Text(
                                "Send email".toUpperCase(),
                                style: Theme.of(context).textTheme.button,
                              ),
                            )),
                          ],
                        )
                      ],
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
