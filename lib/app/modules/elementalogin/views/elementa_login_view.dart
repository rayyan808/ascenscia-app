import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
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
  late final ElementaLoginController controller;
  RestorableString inputUsername = RestorableString('');
  final RestorableString inputUrl = RestorableString('');
  final RestorableInt initialLabelIndex = RestorableInt(0);
  final RestorableBool _isVisible = RestorableBool(true);
  final RestorableBool _onPremiseMode = RestorableBool(false);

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
    registerForRestoration(inputUrl, 'inputUrl');
    registerForRestoration(initialLabelIndex, 'initialLabelIndex');
    registerForRestoration(_isVisible, 'isVisible');
    registerForRestoration(_onPremiseMode, 'onPremiseMode');
    registerForRestoration(inputUsername, 'inputUsername');
  }

  @override
  void initState() {
    super.initState();
    // Initialize the controller from Provider context
    controller = Provider.of<ElementaLoginController>(context, listen: false);
    controller.inputOrganization = Provider.of<SettingsService>(context, listen: false).getOrganizationName() ?? '';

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
    return Consumer<ElementaLoginController>(
      builder: (context, controller, child) => GestureDetector(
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
                  ? Column(children: [
                      Visibility(
                          visible: _isVisible.value,
                          child: SizedBox(
                            height: 20,
                          )),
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
                                    controller.switcherValue = controller.options[index];
                                  });
                                },
                              ),
                            ),
                            SizedBox(height: 20),
                            controller.switcherValue == "Local"
                                ? Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                        Text("On-premise deployment",
                                            style: TextStyle(
                                                color: Theme.of(context)
                                                    .colorScheme.secondary)),
                                        Switch(
                                            value: _onPremiseMode.value,
                                            activeColor: Theme.of(context)
                                                .colorScheme.primary,
                                            onChanged: (value) {
                                              setState(() {
                                                _onPremiseMode.value = value;
                                              });
                                              controller.inputonPremiseMode = value;
                                            })
                                      ])
                                : Container(),
                            SizedBox(height: 10),
                            AutofillGroup(
                              child: Column(
                                children: [
                                  buildTextField(
                                    "Organization code",
                                    _focusNodes[0],
                                    (value) => controller.inputOrganization = value,
                                    initialValue: controller.inputOrganization,
                                  ),
                                  buildTextField(
                                    initialValue: inputUsername.value,
                                    "Username",
                                    _focusNodes[1],
                                    (value) => {
                                      inputUsername.value = value,
                                      controller.inputUsername = value},
                                    autofillHints: [AutofillHints.username],
                                  ),
                                  buildTextField(
                                    "Password",
                                    _focusNodes[2],
                                    (value) => controller.inputPassword = value,
                                    isPassword: true,
                                    autofillHints: [AutofillHints.password],
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 10),
                            controller.switcherValue == "Local"
                                ? buildTextField(
                                    "Local URL",
                                    _focusNodes[3],
                                    (value) => controller.inputUrl = value,
                                  )
                                : Container(),
                            controller.switcherValue == "Local" &&
                                    _onPremiseMode.value
                                ? buildTextField(
                                    "Ascenscia speech URL",
                                    _focusNodes[4],
                                    (value) => controller.inputonPremiseURL = value,
                                  )
                                : Container(),
                            SizedBox(height: 20),
                            controller.spinnerStop ? CircularProgressIndicator() : Text("NOTHIBNG"),
                            RichText(
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text: 'Forgot password',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelLarge!
                                        .copyWith(
                                            color: UiConstants.primaryColor),
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () {
                                        showDialog(
                                          context: context,
                                          builder: (_) => ForgotPasswordOverlay(
                                            notificationService: Provider.of<NotificationService>(context, listen: false),
                                            elementaLoginController: controller,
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
                            await controller.newLogin(context);
                          },
                          child: controller.loadingState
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
      ),
    );
  }

  Widget buildTextField(String hintText, FocusNode focusNode, Function(String) onChanged,
      {String? initialValue, bool isPassword = false, List<String>? autofillHints}) {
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
