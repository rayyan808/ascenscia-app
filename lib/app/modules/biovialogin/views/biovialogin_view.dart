import 'package:ascenscia/app/app_api_url.dart';
import 'package:ascenscia/app/modules/biovialogin/controllers/biovialogin_controller.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/utilities/hex_color.dart';
import 'package:ascenscia/app/widgets/cached_network_image.dart';
import 'package:ascenscia/app/widgets/main_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BioviaLoginView extends StatefulWidget {

  @override
  State<StatefulWidget> createState() {
    return _BioviaLoginViewWithState();
  }
}

class _BioviaLoginViewWithState extends State<BioviaLoginView> {
  BioviaLoginController controller = Get.find();
  bool _valueCheck = false;

  TextEditingController textEditingControllerUsername = TextEditingController();
  TextEditingController textEditingControllerPassword = TextEditingController();
  TextEditingController textEditingControllerUrl = TextEditingController(text: BioviaApi.standardBioviaUrl);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
          extendBodyBehindAppBar: true,
          resizeToAvoidBottomInset: false,
          appBar: MainAppBAar(
            title: Text(
              'BIOVIA Notebook',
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
                          Container(
                            //padding: EdgeInsets.all(20),
                            //   decoration: BoxDecoration(
                            //       border: Border.all(
                            //           width: 1.0, color: HexColor("#E1E1E1")),
                            //       borderRadius: BorderRadius.circular(10)),
                              height: 150,
                              width: 150,
                              child:
                                  Container(
                                    padding: EdgeInsets.all(5),
                                    child: Image.asset(
                                      "assets/images/connection_logos/biovia_logo.png",
                                      fit: BoxFit.contain,
                                      height: double.infinity,
                                      width: double.infinity,
                                    )
                                  )
                              ),
                          SizedBox(
                            height: 20,
                          ),
                          TextFormField(
                            controller: textEditingControllerUsername,
                            style: Theme.of(context).textTheme.labelLarge!.copyWith(color: Theme.of(context).colorScheme.secondary),
                            textInputAction: TextInputAction.done,
                            decoration: InputDecoration(hintText: "Username", fillColor: Theme.of(context).colorScheme.surface),
                            onChanged: (value) {
                              controller.username = value;
                            },
                          ),
                          SizedBox(
                            height: 20,
                          ),
                          TextFormField(
                            controller: textEditingControllerPassword,
                            style: Theme.of(context).textTheme.labelLarge!.copyWith(color: Theme.of(context).colorScheme.secondary),
                            textInputAction: TextInputAction.next,
                            obscureText: true,
                            decoration: InputDecoration(hintText: "Password", fillColor: Theme.of(context).colorScheme.surface),
                            onChanged: (value) {
                              controller.password = value;
                            },
                          ),
                          SizedBox(
                            height: 20,
                          ),
                          TextFormField(
                            controller: textEditingControllerUrl,
                            textInputAction: TextInputAction.done,
                            decoration: InputDecoration(hintText: "URL", fillColor: Theme.of(context).colorScheme.surface),
                            onChanged: (value) {
                              controller.url = value;
                            },
                          ),
                        ],
                      )),
                  SizedBox(
                    height: 45,
                    width: MediaQuery.of(context).size.width * 0.7,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: UiConstants.primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12))),
                      onPressed: () {
                        if(textEditingControllerUsername.text.isEmpty || textEditingControllerPassword.text.isEmpty || textEditingControllerUrl.text.isEmpty){
                          controller.notificationService.notifyClientError("Unable to login: Not all fields are filled in.");
                        }
                        else{
                          controller.login();
                        }
                      },
                      child: Text(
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
