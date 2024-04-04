import 'package:ascenscia/app/modules/elabjournallogin/views/qr_scanner.dart';
import 'package:ascenscia/app/modules/elnlogin/controllers/eln_login_controller.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/widgets/main_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ElnLogin extends StatefulWidget {
  const ElnLogin(
      {super.key, required this.title, this.imageUrl, required this.body});

  factory ElnLogin.elab({
    String? title,
    Widget? body,
    bool? qr,
  }) =>
      ElnLogin(
        title: 'Scan QR',
        body: Text(''),
      );

  factory ElnLogin.rspace({
    String? title,
    String? imageUrl,
    Widget? body,
  }) =>
      ElnLogin(
          title: 'Rspace',
          imageUrl:
              "https://store-images.s-microsoft.com/image/apps.27424.9f613b82-c06d-4945-b485-c937d1143fe1.06557e50-7d0d-41e9-a5b7-a9cd600985a2.20461b29-72e5-4386-a343-bc325e561076.png",
          body: Text(''));

  factory ElnLogin.labFolder({
    String? title,
    String? imageUrl,
    Widget? body,
  }) =>
      ElnLogin(
          title: 'LabFolder',
          imageUrl: "assets/images/connection_logos/labfolder.png",
          body: Text(''));

  factory ElnLogin.labOperator({
    String? title,
    String? imageUrl,
    Widget? body,
  }) =>
      ElnLogin(
          title: 'LabOperator',
          imageUrl: "assets/images/connection_logos/laboperator.png",
          body: Text(''));

  factory ElnLogin.biovia({
    String? title,
    String? imageUrl,
    Widget? body,
  }) =>
      ElnLogin(
          title: 'BIOVIA Notebook',
          imageUrl: "assets/images/connection_logos/biovia_logo.png",
          body: Text(''));

  factory ElnLogin.elabFtw({
    String? title,
    String? imageUrl,
    Widget? body,
  }) =>
      ElnLogin(
          title: 'ElabFTW',
          imageUrl: "assets/images/connection_logos/elabftw-logo.png",
          body: Text(''));

  final String title;
  final String? imageUrl;
  final Widget? body;

  @override
  State<ElnLogin> createState() => _ElnLoginState();
}

class _ElnLoginState extends State<ElnLogin> {
  @override
  Widget build(BuildContext context) {
    return 
    widget.title == "Scan QR" ?
    GetBuilder<ElnLoginController>(
        builder: (loginController) => Scaffold(
              extendBodyBehindAppBar: true,
              resizeToAvoidBottomInset: false,
              appBar: MainAppBAar(
                title: Text(
                  'Scan QR',
                  style: Theme.of(context).textTheme.displayLarge,
                ),
                leading: IconButton(
                  icon: Icon(
                    Icons.arrow_back,
                    color: Theme.of(context).iconTheme.color,
                  ), //BACK BUTTON
                  onPressed: () async {
                    // controller.settingsService.setAPI("empty");
                    Get.offAndToNamed(Routes.ELN);
                  },
                ),
                actions: [],
              ),
              body: Container(
                padding: EdgeInsets.all(30),
                width: double.infinity,
                height: double.infinity,
                decoration:
                    BoxDecoration(color: Theme.of(context).colorScheme.background),
                child: SafeArea(
                  child: QRScanner(),
                ),
              ),
            )):
    
    
    GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
          extendBodyBehindAppBar: true,
          resizeToAvoidBottomInset: false,
          appBar: MainAppBAar(
            title: Text(
              widget.title,
              style: Theme.of(context).textTheme.displayLarge,
            ),
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back,
                color: Theme.of(context).iconTheme.color,
              ), //BACK BUTTON
              // TODO: add controller/onPressed
              onPressed: () async {
                // controller.settingsService.setAPI("empty");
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

                        // In case of image show image
                        if (widget.imageUrl != null) ...[
                          Container(
                              height: 150,
                              width: 150,
                              child: Container(
                                  padding: EdgeInsets.all(5),
                                  child: Image.asset(
                                    widget.imageUrl!,
                                    fit: BoxFit.contain,
                                    height: double.infinity,
                                    width: double.infinity,
                                  ))),
                        ],
                        SizedBox(
                          height: 20,
                        ),
                      
                        // if (widget. == true) ...[
                        //   Container(
                        //     padding: EdgeInsets.all(30),
                        //     width: double.infinity,
                        //     height: double.infinity,
                        //     decoration: BoxDecoration(
                        //         color:
                        //             Theme.of(context).colorScheme.background),
                        //     child: SafeArea(
                        //       child: QRScanner(),
                        //     ),
                        //   ),
                        // ],

                        // Form / QR /
                        if (widget.title == "LabFolder")
                        ...[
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
                            // TODO: add controller/onChanged
                            // controller.username = value;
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
                            // TODO: add controller/onPressed
                            // controller.password = value;
                          },
                        ),
                        ],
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
                      // TODO: add controller/onPressed
                      onPressed: () {
                        // controller.login();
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
