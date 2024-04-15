import 'package:ascenscia/app/modules/laboperatorlogin/controllers/laboperatorlogin_controller.dart';
import 'package:ascenscia/app/modules/scinotelogin/controllers/scinotelogin_controller.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/widgets/main_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SciNoteLoginView extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _SciNoteLoginViewWithState();
  }
}

class _SciNoteLoginViewWithState extends State<SciNoteLoginView> {
  SciNoteLoginController controller = Get.find();

  TextEditingController textEditingControllerServerName =
      TextEditingController();
  TextEditingController textEditingControllerAuthCode = TextEditingController();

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
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
          extendBodyBehindAppBar: true,
          resizeToAvoidBottomInset: false,
          appBar: MainAppBAar(
            title: Text(
              'SciNote',
              style: Theme.of(context).textTheme.displayLarge,
            ),
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back,
                color: Theme.of(context).iconTheme.color,
              ), //BACK BUTTON
              onPressed: () async {
                controller.settingsService.setAPI("empty");
                Get.offAndToNamed(Routes.ELN);
              },
            ),
            actions: [],
          ),
          body: Container(
            padding: EdgeInsets.all(20),
            width: double.infinity,
            height: double.infinity,
            decoration:
                BoxDecoration(color: Theme.of(context).colorScheme.background),
            child: SafeArea(
              child: Column(
                children: [
                  Expanded(
                      child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Visibility(
                          visible: _isVisible,
                          child: Column(children: [
                            SizedBox(
                              height: 40,
                            ),
                            Container(
                                //padding: EdgeInsets.all(20),
                                //   decoration: BoxDecoration(
                                //       border: Border.all(
                                //           width: 1.0, color: HexColor("#E1E1E1")),
                                //       borderRadius: BorderRadius.circular(10)),
                                height: 150,
                                width: 150,
                                child: Container(
                                    padding: EdgeInsets.all(5),
                                    child: Image.asset(
                                      "assets/images/connection_logos/scinote-logo.png",
                                      fit: BoxFit.contain,
                                      height: double.infinity,
                                      width: double.infinity,
                                    ))),
                          ])),
                      SizedBox(
                        height: 20,
                      ),
                      // TextFormField(
                      //   focusNode: _focusNodes[0],
                      //   initialValue: '',
                      //   textInputAction: TextInputAction.next,
                      //   decoration: InputDecoration(hintText: "Username"),
                      //   onChanged: (value) {
                      //     controller.username = value;
                      //   },
                      // ),
                      // SizedBox(
                      //   height: 10,
                      // ),
                      // TextFormField(
                      //   focusNode: _focusNodes[1],
                      //   initialValue: '',
                      //   textInputAction: TextInputAction.next,
                      //   obscureText: true,
                      //   decoration: InputDecoration(hintText: "Password"),
                      //   onChanged: (value) {
                      //     controller.password = value;
                      //   },

                      // ),
                      SizedBox(
                        height: 10,
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      TextFormField(
                        controller: textEditingControllerServerName,
                        focusNode: _focusNodes[0],
                        textInputAction: TextInputAction.done,
                        decoration: InputDecoration(
                            hintText: "Server Name",
                            fillColor: Theme.of(context).colorScheme.surface),
                        onChanged: (value) {
                          controller.serverName = value;
                        },
                      ),
                      SizedBox(
                        height: 10,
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
                            controller.getAuthCode();
                          },
                          child: Text(
                            "Get Authorization code".toUpperCase(),
                            style: Theme.of(Get.context!).textTheme.labelLarge,
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      TextFormField(
                        controller: textEditingControllerAuthCode,
                        focusNode: _focusNodes[1],
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                            hintText: "Authorization code (copy from website)",
                            fillColor: Theme.of(context).colorScheme.surface),
                        onChanged: (value) {
                          controller.authCode = value.removeAllWhitespace;
                        },
                      ),
                      SizedBox(
                        height: 10,
                      ),
                    ],
                  )),
                  SizedBox(
                    height: 45,
                    width: MediaQuery.of(context).size.width * 0.7,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: controller.authCode != ""
                              ? UiConstants.primaryColor
                              : Colors.grey.shade400,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12))),
                      onPressed: () {
                        if (controller.authCode != "") {
                          controller.login();
                        } else {
                          debugPrint('put something innn');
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
              ),
            ),
          )),
    );
  }
}
