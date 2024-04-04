import 'package:ascenscia/app/modules/elnlogin/controllers/eln_login_controller.dart';
import 'package:ascenscia/app/modules/labfolderlogin/controllers/labfolderlogin_controller.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/widgets/main_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ElnLoginView extends StatefulWidget {
  const ElnLoginView({super.key});

  @override
  State<ElnLoginView> createState() => _ElnLoginViewState();
}

class _ElnLoginViewState extends State<ElnLoginView> {
  ElnLoginController controller = Get.find();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
          extendBodyBehindAppBar: true,
          resizeToAvoidBottomInset: false,
          appBar: MainAppBAar(
            title: Text(
              controller.settingsService.getElnOrganization(),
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
                        SizedBox(
                          height: 40,
                        ),
                        // Image
                        Container(
                            height: 150,
                            width: 150,
                            child: Container(
                                padding: EdgeInsets.all(5),
                                child: Image.asset(
                                  "assets/images/connection_logos/labfolder.png",
                                  fit: BoxFit.contain,
                                  height: double.infinity,
                                  width: double.infinity,
                                ))),
                        SizedBox(
                          height: 20,
                        ),

                        // Form / QR /
                        TextFormField(
                          initialValue: '',
                          textInputAction: TextInputAction.done,
                          style: Theme.of(context)
                              .textTheme
                              .labelLarge!
                              .copyWith(
                                  color:
                                      Theme.of(context).colorScheme.secondary),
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
                          initialValue: '',
                          textInputAction: TextInputAction.done,
                          style: Theme.of(context)
                              .textTheme
                              .labelLarge!
                              .copyWith(
                                  color:
                                      Theme.of(context).colorScheme.secondary),
                          obscureText: true,
                          decoration: InputDecoration(
                              hintText: "Password",
                              fillColor: Theme.of(context).colorScheme.surface),
                          onChanged: (value) {
                            controller.password = value;
                          },
                        ),
                      ],
                    ),
                  ),

                  // Login button
                  SizedBox(
                    height: 45,
                    width: MediaQuery.of(context).size.width * 0.7,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: UiConstants.primaryColor,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12))),
                      onPressed: () {
                        controller.login();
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
