import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/modules/elementalogin/controllers/elementa_login_controller.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ForgotPasswordOverlay extends StatefulWidget {
  final ElementaLoginController elementaLoginController;
  final NotificationService notificationService;

  ForgotPasswordOverlay(
      {required this.notificationService,
      required this.elementaLoginController});

  @override
  State<StatefulWidget> createState() {
    return _ForgotPasswordOverlayWithState();
  }
}

class _ForgotPasswordOverlayWithState extends State<ForgotPasswordOverlay>
    with RestorationMixin {
  RestorableString recoveryEmail = RestorableString('');
  RestorableString recoveryOrganization = RestorableString('');
  RestorableString recoveryUrl = RestorableString(AppConfig.ascensciaRootUrl);

  Color emailBorderColor = UiConstants.primaryColor;
  RestorableBool safeToSend = RestorableBool(false);

  late ElementaLoginController elementaLoginController;
  late NotificationService notificationService;

  @override
  void initState() {
    super.initState();
    elementaLoginController = widget.elementaLoginController;
    notificationService = widget.notificationService;
  }

  @override
  String? get restorationId => 'elementa_login_view';

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    registerForRestoration(recoveryEmail, 'recoveryEmail');
    registerForRestoration(recoveryOrganization, 'recoveryOrganization');
    registerForRestoration(recoveryUrl, 'recoveryURL');
    registerForRestoration(safeToSend, 'safeToSend');
  }

  @override
  Widget build(BuildContext context) {
    bool passwordSent = elementaLoginController.passwordSent;
    return Builder(
        builder: (context) => Scaffold(
            backgroundColor: Colors.black.withOpacity(0.7),
            body: Padding(
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: EdgeInsets.all(20),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: Theme.of(context).colorScheme.tertiary),
                          child: passwordSent
                              ? Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      "Forgot password",
                                      style: Theme.of(context)
                                          .textTheme
                                          .displayLarge!
                                          .copyWith(
                                              color: Colors.white,
                                              fontSize: 24),
                                    ),
                                    SizedBox(
                                      height: 20,
                                    ),
                                    Text(
                                      "Thanks! If your address is in our system you will get a recovery email now. Don't forget to check your spam folder!",
                                      style: TextStyle(color: Colors.white),
                                    ),
                                    SizedBox(
                                      height: 20,
                                    ),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Container(),
                                        ),
                                        SizedBox(
                                          width: 5,
                                        ),
                                        Expanded(
                                            child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                              backgroundColor: Theme.of(context)
                                                  .colorScheme
                                                  .primary),
                                          onPressed: () {
                                            passwordSent = false;
                                            Navigator.pop(context);
                                          },
                                          child: Text(
                                            "Return".toUpperCase(),
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelLarge,
                                          ),
                                        )),
                                      ],
                                    )
                                  ],
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      "Forgot password",
                                      style: Theme.of(context)
                                          .textTheme
                                          .displayLarge!
                                          .copyWith(
                                              color: Colors.white,
                                              fontSize: 24),
                                    ),
                                    SizedBox(
                                      height: 20,
                                    ),
                                    Text(
                                      "Please fill in the email you use as a username so we can send you a recovery email!",
                                      style: TextStyle(color: Colors.white),
                                    ),
                                    SizedBox(
                                      height: 20,
                                    ),
                                    TextFormField(
                                      initialValue: recoveryEmail.value,
                                      validator: validateEmail,
                                      textInputAction: TextInputAction.next,
                                      decoration: InputDecoration(
                                        hintText: "Email",
                                        fillColor: Theme.of(context)
                                            .inputDecorationTheme
                                            .fillColor,
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(10.0),
                                          borderSide: BorderSide(
                                            color: emailBorderColor,
                                            width: 2.0,
                                          ),
                                        ),
                                      ),
                                      onChanged: (value) {
                                        setState(() {
                                          if (validateEmail(value) != null) {
                                            emailBorderColor =
                                                Color(0xFFE91e63);
                                            safeToSend.value = false;
                                          } else {
                                            emailBorderColor =
                                                Colors.grey.shade300;
                                            recoveryEmail.value = value;
                                            safeToSend.value = true;
                                          }
                                        });
                                      },
                                    ),
                                    SizedBox(
                                      height: 10,
                                    ),
                                    TextFormField(
                                      initialValue: recoveryOrganization.value,
                                      textInputAction: TextInputAction.next,
                                      decoration: InputDecoration(
                                          hintText: "Organization",
                                          fillColor: Theme.of(context)
                                              .inputDecorationTheme
                                              .fillColor),
                                      onChanged: (value) {
                                        recoveryOrganization.value = value;
                                      },
                                    ),
                                    SizedBox(
                                      height: 10,
                                    ),
                                    TextFormField(
                                      initialValue: recoveryUrl.value,
                                      textInputAction: TextInputAction.done,
                                      decoration: InputDecoration(
                                          hintText: "Url",
                                          fillColor: Theme.of(context)
                                              .inputDecorationTheme
                                              .fillColor),
                                      onChanged: (value) {
                                        recoveryUrl.value = value;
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
                                            backgroundColor: Theme.of(context)
                                                .colorScheme
                                                .shadow,
                                          ),
                                          onPressed: () {
                                            Navigator.pop(context);
                                          },
                                          child: Text(
                                            "Back".toUpperCase(),
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelLarge,
                                          ),
                                        )),
                                        SizedBox(
                                          width: 5,
                                        ),
                                        Expanded(
                                            child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Theme.of(context)
                                                .colorScheme
                                                .primary,
                                          ),
                                          onPressed: () {
                                            setState(() {
                                              if (recoveryEmail == "") {
                                                safeToSend.value = false;
                                              }
                                            });
                                            if (safeToSend == true &&
                                                recoveryOrganization != "") {
                                              /*  elementaLoginController
                                                  .resetPassword(
                                                      recoveryEmail.value,
                                                      recoveryOrganization
                                                          .value,
                                                      recoveryUrl.value);*/
                                            } else {
                                              notificationService.notifyClientError(
                                                  context, "Please fill your email and organisation before you submit");
                                            }
                                          },
                                          child: Text(
                                            "Send email".toUpperCase(),
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelLarge,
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
                ))));
  }

  String? validateEmail(String? value) {
    const pattern = r"(?:[a-z0-9!#$%&'*+/=?^_`{|}~-]+(?:\.[a-z0-9!#$%&'"
        r'*+/=?^_`{|}~-]+)*|"(?:[\x01-\x08\x0b\x0c\x0e-\x1f\x21\x23-\x5b\x5d-'
        r'\x7f]|\\[\x01-\x09\x0b\x0c\x0e-\x7f])*")@(?:(?:[a-z0-9](?:[a-z0-9-]*'
        r'[a-z0-9])?\.)+[a-z0-9](?:[a-z0-9-]*[a-z0-9])?|\[(?:(?:(2(5[0-5]|[0-4]'
        r'[0-9])|1[0-9][0-9]|[1-9]?[0-9]))\.){3}(?:(2(5[0-5]|[0-4][0-9])|1[0-9]'
        r'[0-9]|[1-9]?[0-9])|[a-z0-9-]*[a-z0-9]:(?:[\x01-\x08\x0b\x0c\x0e-\x1f\'
        r'x21-\x5a\x53-\x7f]|\\[\x01-\x09\x0b\x0c\x0e-\x7f])+)\])';
    final regex = RegExp(pattern);

    return value!.isNotEmpty && !regex.hasMatch(value)
        ? 'Enter a valid email address'
        : null;
  }
}
