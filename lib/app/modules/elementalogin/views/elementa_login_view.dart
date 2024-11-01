import 'package:ascenscia/main.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:lottie/lottie.dart';
import 'package:toggle_switch/toggle_switch.dart';
import 'package:ascenscia/app/modules/elementalogin/controllers/elementa_login_controller.dart';
import 'package:ascenscia/app/modules/elementalogin/views/components/forgot_password_overlay.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/ui_constants.dart';

class ElementaLoginView extends StatefulWidget {
  const ElementaLoginView();

  @override
  State<StatefulWidget> createState() {
    return _ElementaLoginViewWithState();
  }
}

class _ElementaLoginViewWithState extends State<ElementaLoginView>
    with RestorationMixin {
  late ElementaLoginController elementaLoginController = ElementaLoginController(context);
  final SettingsService settingsService = getIt<SettingsService>();
  final NotificationService notificationService = getIt<NotificationService>();

  RestorableString inputUsername = RestorableString('');
  RestorableString inputOrganization = RestorableString('');
  RestorableString inputPassword = RestorableString('');
  RestorableString inputOnPremiseURL = RestorableString('');
  RestorableString inputUrl = RestorableString('');
  RestorableInt initialLabelIndex = RestorableInt(0);
  RestorableBool _isVisible = RestorableBool(true);
  RestorableBool _onPremiseMode = RestorableBool(false);

  final List<FocusNode> _focusNodes = [
    FocusNode(),
    FocusNode(),
    FocusNode(),
    FocusNode(),
    FocusNode()
  ];

  @override
  String? get restorationId => 'login_view';

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    print("RESTORING");
    registerForRestoration(inputUrl, 'inputUrl');
    registerForRestoration(initialLabelIndex, 'initialLabelIndex');
    registerForRestoration(_isVisible, 'isVisible');
    registerForRestoration(_onPremiseMode, 'onPremiseMode');
    registerForRestoration(inputUsername, 'inputUsername');
    registerForRestoration(inputOrganization, 'inputOrganization');
    registerForRestoration(inputPassword, 'inputPassword');
    registerForRestoration(inputOnPremiseURL, 'inputOnPremiseURL');
  }

  @override
  void initState() {
    super.initState();
    elementaLoginController.inputOrganization = settingsService.getOrganizationName() ?? '';

    _focusNodes.forEach((element) {
      element.addListener(() {
        if (element.hasFocus) {
          setState(() {
            _isVisible.value = false;
          });
        } else {
          setState(() {
            _isVisible.value = true;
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
    return ListenableBuilder(
        listenable: elementaLoginController,
        builder: (BuildContext context, Widget? child) {
          return GestureDetector(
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
            child: elementaLoginController.loadingState == false
                ? Column(children: [
                    Visibility(
                        visible: _isVisible.value,
                        child: SizedBox(height: 20)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Visibility(
                            visible: _isVisible.value,
                            child: Image.asset(
                              "assets/images/ascenscia_icon.png",
                              height: 100,
                              width: 100,
                            ),
                          ),
                          SizedBox(height: 20),
                          Visibility(
                            visible: _isVisible.value,
                            child: ToggleSwitch(
                              minWidth: 100.0,
                              initialLabelIndex: initialLabelIndex.value,
                              cornerRadius: 20.0,
                              activeFgColor: Theme.of(context).colorScheme.background,
                              inactiveBgColor: Theme.of(context).colorScheme.surface,
                              inactiveFgColor: Theme.of(context).colorScheme.secondary,
                              totalSwitches: 2,
                              labels: ['Cloud', 'Local'],
                              icons: [Icons.cloud, Icons.home],
                              activeBgColors: [
                                [Theme.of(context).colorScheme.secondary],
                                [Theme.of(context).colorScheme.secondary]
                              ],
                              onToggle: (index) {
                                setState(() {
                                  initialLabelIndex.value = index!;
                                  elementaLoginController.switcherValue = elementaLoginController.options[index];
                                });
                              },
                            ),
                          ),
                          SizedBox(height: 20),
                          initialLabelIndex.value == 1
                              ? Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text("On-premise deployment",
                                        style: TextStyle(
                                            color: Theme.of(context)
                                                .colorScheme.secondary)),
                                    Switch(
                                        value: _onPremiseMode.value,
                                        activeColor: Theme.of(context).colorScheme.primary,
                                        onChanged: (value) {
                                          setState(() {
                                            _onPremiseMode.value = value;
                                          });
                                          elementaLoginController.inputonPremiseMode = value;
                                        })
                                  ])
                              : Container(),
                          SizedBox(height: 10),
                          AutofillGroup(
                            child: Column(
                              children: [
                                buildTextField(
                                  initialValue: inputOrganization.value,
                                  hintText: "Organization code",
                                  focusNode: _focusNodes[0],
                                  onChanged: (value) {
                                    elementaLoginController.inputOrganization = value;
                                    inputOrganization.value = value;
                                  },
                                ),
                                SizedBox(height: 5),
                                buildTextField(
                                  initialValue: inputUsername.value,
                                  hintText: "Username",
                                  focusNode: _focusNodes[1],
                                  onChanged: (value) {
                                    inputUsername.value = value;
                                    elementaLoginController.inputUsername = value;
                                  },
                                  autofillHints: [AutofillHints.username],
                                ),
                                SizedBox(height: 5),
                                buildTextField(
                                  initialValue: inputPassword.value,
                                  hintText: "Password",
                                  focusNode: _focusNodes[2],
                                  onChanged: (value) {
                                    elementaLoginController.inputPassword = value;
                                    inputPassword.value = value;
                                  },
                                  isPassword: true,
                                  autofillHints: [AutofillHints.password],
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 5),
                          initialLabelIndex.value == 1
                              ? buildTextField(
                                  initialValue: inputUrl.value,
                                  hintText: "Local URL",
                                  focusNode: _focusNodes[3],
                                  onChanged: (value) {
                                    inputUrl.value = value;
                                    elementaLoginController.inputUrl = value;
                                  },
                                )
                              : Container(),
                          SizedBox(height: 5),
                          initialLabelIndex.value == 1 && _onPremiseMode.value
                              ? buildTextField(
                                  initialValue: inputOnPremiseURL.value,
                                  hintText: "Ascenscia speech URL",
                                  focusNode: _focusNodes[4],
                                  onChanged: (value) {
                                    inputOnPremiseURL.value = value;
                                    elementaLoginController.inputonPremiseURL = value;
                                  },
                                )
                              : Container(),
                          SizedBox(height: 20),
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: 'Forgot password',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelLarge!
                                      .copyWith(color: UiConstants.primaryColor),
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () {
                                      showDialog(
                                        context: context,
                                        builder: (_) => ForgotPasswordOverlay(
                                          notificationService: notificationService,
                                          elementaLoginController: elementaLoginController,
                                        ),
                                      );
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
                      width: MediaQuery.of(context).size.width * 0.7,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: UiConstants.primaryColor,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12))),
                        onPressed: () async {
                          await elementaLoginController.newLogin();
                        },
                        child: elementaLoginController.loadingState
                            ? CircularProgressIndicator(color: Colors.white)
                            : Text(
                                "Login".toUpperCase(),
                                style: Theme.of(context).textTheme.labelLarge,
                              ),
                      ),
                    )
                  ])
                : buildLoadingIndicator(),
          ),
        ),
      ),
    );});
  }

  Widget buildTextField({
    required String hintText,
    required FocusNode focusNode,
    required Function(String) onChanged,
    String? initialValue,
    bool isPassword = false,
    List<String>? autofillHints,
  }) {
    return TextFormField(
      focusNode: focusNode,
      initialValue: initialValue,
      autofillHints: autofillHints,
      obscureText: isPassword,
      decoration: InputDecoration(hintText: hintText),
      onChanged: onChanged,
    );
  }

  Widget buildLoadingIndicator() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('Waking up assistant...',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.displayLarge),
        SizedBox(height: 10),
        Container(
          height: 250,
          width: 250,
          child: Lottie.asset('assets/lottie/loading.json'),
        ),
      ],
    );
  }
}