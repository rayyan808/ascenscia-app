import 'package:elementa/app/modules/login/views/qr_scanner.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:elementa/app/widgets/main_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';
import 'package:elementa/app/modules/login/controllers/login_controller.dart';

class LoginView extends GetView<LoginController> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<LoginController>(
        builder: (loginController) => Scaffold(
              extendBodyBehindAppBar: true,
              resizeToAvoidBottomInset: false,
              appBar: MainAppBAar(
                title: Text(
                  'Scan QR',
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
                  child: QRScanner(),
                ),
              ),
            ));
  }
}
