import 'package:elementa/app/modules/elementalogin/controllers/elementa_login_controller.dart';
import 'package:elementa/app/modules/elementalogin/views/components/forgot_password_overlay.dart';
import 'package:elementa/app/services/elementa_service.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:elementa/app/utilities/hex_color.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ElementaLoginView extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _ElementaLoginViewWithState();
  }
}

class _ElementaLoginViewWithState extends State<ElementaLoginView> {
  final ElementaLoginController controller =
      Get.find<ElementaLoginController>();
  SettingsService settingsService = Get.find();
  final List<String> items = ['001', '002', '003', '004', '005', '006', '007'];
  String dropdownValue = "";
  bool _valueCheck = false;

  @override
  void initState() {
    super.initState();
    dropdownValue = items[0];
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
          extendBodyBehindAppBar: true,
          resizeToAvoidBottomInset: false,
          body: Container(
            padding: EdgeInsets.all(20),
            width: double.infinity,
            height: double.infinity,
            decoration:
                BoxDecoration(gradient: UiConstants.mainBackgroundGradient),
            child: SafeArea(
              child: Column(
                children: [
                  SizedBox(
                    height: 20,
                  ),
                  Text(
                    'Log in',
                    style: Theme.of(context).textTheme.headline1,
                  ),
                  Expanded(
                      child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        height: 40,
                      ),
                      Container(
                          //padding: EdgeInsets.all(20),
                          decoration: BoxDecoration(
                              border: Border.all(
                                  width: 1.0, color: HexColor("#E1E1E1")),
                              borderRadius: BorderRadius.circular(10)),
                          height: 150,
                          width: 150,
                          child: Image.asset(
                            "assets/images/elementa-icon.png",
                            fit: BoxFit.cover,
                            height: double.infinity,
                            width: double.infinity,
                          )),
                      SizedBox(
                        height: 20,
                      ),
                      TextFormField(
                        initialValue: settingsService.getElementaUsername(),
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(hintText: "Username"),
                        onChanged: (value) {
                          controller.username = value;
                        },
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      TextFormField(
                        initialValue: "",
                        textInputAction: TextInputAction.done,
                        obscureText: true,
                        decoration: InputDecoration(hintText: "Password"),
                        onChanged: (value) {
                          controller.password = value;
                        },
                      ),
                      SizedBox(
                        height: 20,
                      ),
                      // @TODO: RAYYAN JUST UNCOMMENT
                      // Container(
                      //     padding: EdgeInsets.all(10),
                      //     decoration: BoxDecoration(
                      //       borderRadius: new BorderRadius.circular(10.0),
                      //       color: Colors.white,
                      //     ),
                      //     child: DropdownButton(
                      //       underline: SizedBox(),
                      //       items: items
                      //           .map<DropdownMenuItem<String>>((String value) {
                      //         return DropdownMenuItem<String>(
                      //           value: value,
                      //           child: Text(value),
                      //         );
                      //       }).toList(),
                      //       // style: Theme.of(Get.context!)
                      //       //     .textTheme
                      //       //     .button!
                      //       //     .copyWith(color: UiConstants.secondaryColor),
                      //       value: dropdownValue,
                      //       isExpanded: true,
                      //       onChanged: (String? newValue) {
                      //         controller.changeOrganization(
                      //             UiConstants.orgMappings[newValue]!);
                      //         setState(() {
                      //           if (newValue != null) {
                      //             dropdownValue = newValue;
                      //           }
                      //         });
                      //       },
                      //     )),
                      SizedBox(
                        height: 20,
                      ),
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: 'Forgot password',
                              style: TextStyle(color: Colors.blue),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () {
                                  Get.dialog(ForgotPasswordOverlay());
                                },
                            ),
                          ],
                        ),
                      ),
                    ],
                  )),
                  SizedBox(
                    height: 45,
                    width: MediaQuery.of(context).size.width * 0.7,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12))),
                      onPressed: () async {
                        await controller.newLogin();
                      },
                      child: controller.loadingState
                          ? CircularProgressIndicator(color: Colors.white)
                          : Text(
                              "Login".toUpperCase(),
                              style: Theme.of(Get.context!).textTheme.button,
                            ),
                    ),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                ],
              ),
            ),
          )),
    );
  }
}
