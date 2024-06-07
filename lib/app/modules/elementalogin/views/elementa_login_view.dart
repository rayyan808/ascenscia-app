import 'package:ascenscia/app/modules/elementalogin/controllers/elementa_login_controller.dart';
import 'package:ascenscia/app/modules/elementalogin/views/components/forgot_password_overlay.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:toggle_switch/toggle_switch.dart';

class ElementaLoginView extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _ElementaLoginViewWithState();
  }
}

class _ElementaLoginViewWithState extends State<ElementaLoginView> {
  // final ElementaLoginController controller =
  //     Get.find<ElementaLoginController>();
  // SettingsService settingsService = Get.find();

  final _formKey = GlobalKey<FormState>();

  late String inputUrl;
  late int initialLabelIndex;
  late List<String> options;
  late bool _isVisible = true;
  late bool _onPremiseMode = false;

  late List<FocusNode> _focusNodes;

  @override
  void initState() {
    super.initState();
    inputUrl = '';
    initialLabelIndex = 0;
    options = ['Cloud', 'Local'];
    _isVisible = true;
    _onPremiseMode = false;

    _focusNodes = [
      FocusNode(),
      FocusNode(),
      FocusNode(),
      FocusNode(),
      FocusNode()
    ];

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
  void dispose() {
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ElementaLoginController>(
        builder: (controller) => PopScope(
              canPop: false,
              child: GestureDetector(
                onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
                child: Scaffold(
                  extendBodyBehindAppBar: true,
                  resizeToAvoidBottomInset: false,
                  body: Container(
                    padding: EdgeInsets.all(20),
                    width: double.infinity,
                    height: double.infinity,
                    decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.background),
                    child: SafeArea(
                      child: controller.loadingState == false
                          ? Form(
                              key: _formKey,
                              child: Column(children: [
                                Visibility(
                                    visible: _isVisible,
                                    child: SizedBox(
                                      height: 20,
                                    )),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Visibility(
                                          visible: _isVisible,
                                          child: SizedBox(
                                            height: 20,
                                          )),
                                      Visibility(
                                        visible: _isVisible,
                                        child: Container(
                                            //padding: EdgeInsets.all(20),
                                            decoration: BoxDecoration(
                                                border: Border.all(
                                                    width: 1.0,
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .background),
                                                borderRadius:
                                                    BorderRadius.circular(10)),
                                            height: 100,
                                            width: 100,
                                            child: Image.asset(
                                              "assets/images/ascenscia_icon.png",
                                              fit: BoxFit.cover,
                                              height: double.infinity,
                                              width: double.infinity,
                                            )),
                                      ),
                                      Visibility(
                                          visible: _isVisible,
                                          child: SizedBox(
                                            height: 20,
                                          )),
                                      Visibility(
                                          visible: _isVisible,
                                          child: ToggleSwitch(
                                            minWidth: 100.0,
                                            initialLabelIndex:
                                                initialLabelIndex,
                                            cornerRadius: 20.0,
                                            activeFgColor: Theme.of(context)
                                                .colorScheme
                                                .background,
                                            inactiveBgColor: Theme.of(context)
                                                .colorScheme
                                                .surface,
                                            inactiveFgColor: Theme.of(context)
                                                .colorScheme
                                                .secondary,
                                            totalSwitches: 2,
                                            labels: ['Cloud', 'Local'],
                                            icons: [Icons.cloud, Icons.home],
                                            activeBgColors: [
                                              [
                                                Theme.of(context)
                                                    .colorScheme
                                                    .secondary
                                              ],
                                              [
                                                Theme.of(context)
                                                    .colorScheme
                                                    .secondary
                                              ]
                                            ],
                                            onToggle: (index) {
                                              debugPrint('switched to: $index');
                                              setState(() {
                                                initialLabelIndex = index!;
                                                controller.switcherValue =
                                                    controller.options[index];
                                              });
                                              print(controller.switcherValue);
                                            },
                                          )),
                                      SizedBox(
                                        height: 20,
                                      ),
                                      controller.switcherValue == "Local"
                                          ? Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                  Text("On-premise deployment",
                                                      style: TextStyle(
                                                          color:
                                                              Theme.of(context)
                                                                  .colorScheme
                                                                  .secondary)),
                                                  Switch(
                                                      value: _onPremiseMode,
                                                      activeColor:
                                                          Theme.of(context)
                                                              .colorScheme
                                                              .primary,
                                                      onChanged: (value) => {
                                                            setState(() {
                                                              _onPremiseMode =
                                                                  value;
                                                            }),
                                                            controller
                                                                    .inputonPremiseMode =
                                                                value
                                                          })
                                                ])
                                          : Container(),
                                      SizedBox(
                                        height: 10,
                                      ),
                                      AutofillGroup(
                                        child: Column(
                                          children: [
                                            TextFormField(
                                              autofillHints: const [
                                                AutofillHints.name
                                              ],
                                              keyboardType: TextInputType.name,
                                              focusNode: _focusNodes[0],
                                              initialValue: "",
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelLarge!
                                                  .copyWith(
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .secondary),
                                              textInputAction:
                                                  TextInputAction.next,
                                              decoration: InputDecoration(
                                                  hintText: "Username",
                                                  fillColor: Theme.of(context)
                                                      .colorScheme
                                                      .surface),
                                              onChanged: (value) {
                                                controller.inputUsername =
                                                    value;
                                              },
                                            ),
                                            SizedBox(
                                              height: 10,
                                            ),
                                            TextFormField(
                                              autofillHints: const [
                                                AutofillHints.password
                                              ],
                                              keyboardType: TextInputType.text,
                                              focusNode: _focusNodes[1],
                                              initialValue: "",
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelLarge!
                                                  .copyWith(
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .secondary),
                                              textInputAction:
                                                  TextInputAction.next,
                                              obscureText: true,
                                              decoration: InputDecoration(
                                                  hintText: "Password",
                                                  fillColor: Theme.of(context)
                                                      .colorScheme
                                                      .surface),
                                              onChanged: (value) {
                                                controller.inputPassword =
                                                    value;
                                              },
                                            ),
                                            SizedBox(
                                              height: 10,
                                            ),
                                            TextFormField(
                                              autofillHints: [
                                                AutofillHints.organizationName
                                              ],
                                              keyboardType: TextInputType.name,
                                              focusNode: _focusNodes[2],
                                              initialValue: "",
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelLarge!
                                                  .copyWith(
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .secondary),
                                              textInputAction:
                                                  controller.switcherValue ==
                                                          "Local"
                                                      ? TextInputAction.next
                                                      : TextInputAction.done,
                                              decoration: InputDecoration(
                                                  hintText: "Organization code",
                                                  fillColor: Theme.of(context)
                                                      .colorScheme
                                                      .surface),
                                              onChanged: (value) {
                                                controller.inputOrganization =
                                                    value;
                                              },
                                            ),
                                            SizedBox(
                                              height: 10,
                                            ),
                                          ],
                                        ),
                                      ),
                                      controller.switcherValue == "Local"
                                          ? TextFormField(
                                              focusNode: _focusNodes[3],
                                              initialValue: "",
                                              textInputAction:
                                                  TextInputAction.done,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelLarge!
                                                  .copyWith(
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .secondary),
                                              decoration: InputDecoration(
                                                  hintText: "Local URL",
                                                  fillColor: Theme.of(context)
                                                      .colorScheme
                                                      .surface),
                                              onChanged: (value) {
                                                controller.inputUrl = value;
                                              },
                                            )
                                          : Container(),
                                      SizedBox(
                                        height: 10,
                                      ),
                                      controller.switcherValue == "Local" &&
                                              _onPremiseMode == true
                                          ? TextFormField(
                                              focusNode: _focusNodes[4],
                                              initialValue: "",
                                              textInputAction:
                                                  TextInputAction.done,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelLarge!
                                                  .copyWith(
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .secondary),
                                              decoration: InputDecoration(
                                                  hintText:
                                                      "Ascenscia speech URL",
                                                  fillColor: Theme.of(context)
                                                      .colorScheme
                                                      .surface),
                                              onChanged: (value) {
                                                controller.inputonPremiseURL =
                                                    value;
                                              },
                                            )
                                          : Container(),
                                      SizedBox(
                                        height: 20,
                                      ),
                                      RichText(
                                        text: TextSpan(
                                          children: [
                                            TextSpan(
                                              text: 'Forgot password',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelLarge!
                                                  .copyWith(
                                                      color: UiConstants
                                                          .primaryColor),
                                              recognizer: TapGestureRecognizer()
                                                ..onTap = () {
                                                  Get.dialog(
                                                      ForgotPasswordOverlay());
                                                },
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(
                                  height: 45,
                                  width:
                                      MediaQuery.of(context).size.width * 0.7,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            UiConstants.primaryColor,
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12))),
                                    onPressed: () async {
                                      //  TextInput.finishAutofillContext();
                                      await controller.newLogin();
                                    },
                                    child: controller.loadingState
                                        ? CircularProgressIndicator(
                                            color: Colors.white)
                                        : Text(
                                            "Login".toUpperCase(),
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelLarge,
                                          ),
                                  ),
                                )
                              ]),
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('Waking up assistant..',
                                    textAlign: TextAlign.center,
                                    style: Theme.of(Get.context!)
                                        .textTheme
                                        .displayLarge),
                                SizedBox(
                                  height: 10,
                                ),
                                //Text('${controller.untranscribedNotesCount}', textAlign: TextAlign.center,
                                //style: Theme.of(Get.context!).textTheme.displayLarge),
                                Container(
                                  height: 250,
                                  width: 250,
                                  child: Lottie.asset(
                                      'assets/lottie/loading.json'),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
            ));
  }

  final MaterialStateProperty<Icon?> thumbIcon =
      MaterialStateProperty.resolveWith<Icon?>(
    (Set<MaterialState> states) {
      // Thumb icon when the switch is selected.
      if (states.contains(MaterialState.selected)) {
        return const Icon(Icons.check);
      }
      return const Icon(Icons.close);
    },
  );
}
