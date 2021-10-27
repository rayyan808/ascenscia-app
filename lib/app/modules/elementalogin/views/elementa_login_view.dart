import 'package:elementa/app/modules/elementalogin/controllers/elementa_login_controller.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:elementa/app/utilities/hex_color.dart';
import 'package:elementa/app/widgets/cached_network_image.dart';
import 'package:elementa/app/widgets/main_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ElementaLoginView extends GetView<ElementaLoginController> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
          extendBodyBehindAppBar: true,
          resizeToAvoidBottomInset: false,
          appBar: MainAppBAar(
            title: Text(
              'Login',
              style: Theme.of(context).textTheme.headline1,
            ),
            leading: Text("leading?"),
            actions: [],
          ),
          body: Container(
            padding: EdgeInsets.all(20),
            width: double.infinity,
            height: double.infinity,
            decoration:
                BoxDecoration(gradient: UiConstants.mainBackgroundGradient),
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
                        padding: EdgeInsets.all(20),
                        decoration: BoxDecoration(
                            border: Border.all(
                                width: 1.0, color: HexColor("#E1E1E1")),
                            borderRadius: BorderRadius.circular(10)),
                        height: 150,
                        width: 150,
                        child: CachedNetworkImage(
                          fit: BoxFit.contain,
                          url:
                              "https://is5-ssl.mzstatic.com/image/thumb/Purple125/v4/8e/21/68/8e2168d6-f139-4ab3-ba9d-76bb16a81a85/source/512x512bb.jpg",
                          height: double.infinity,
                          width: double.infinity,
                          timeout: Duration(seconds: 5),
                          errorWidget: ErrorWidget("Error loading pic"),
                        ),
                      ),
                      SizedBox(
                        height: 20,
                      ),
                      TextFormField(
                        initialValue: controller.username,
                        decoration: InputDecoration(hintText: "Name"),
                        onChanged: (value) {
                          controller.username = value;
                        },
                      ),
                      SizedBox(
                        height: 20,
                      ),
                      TextFormField(
                        initialValue: controller.password,
                        obscureText: true,
                        decoration: InputDecoration(hintText: "Password"),
                        onChanged: (value) {
                          controller.password = value;
                        },
                      ),
                    ],
                  )),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        controller.login();
                      },
                      child: Text(
                        "Login".toUpperCase(),
                        style: Theme.of(Get.context!).textTheme.button,
                      ),
                    ),
                  )
                ],
              ),
            ),
          )),
    );
  }
}
