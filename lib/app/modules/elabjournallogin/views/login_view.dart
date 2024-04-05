import 'package:ascenscia/app/modules/elabjournallogin/views/qr_scanner.dart';
import 'package:ascenscia/app/modules/elnlogin/controllers/eln_login_controller.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/widgets/main_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ElabJournalLoginView extends GetView<ElnLoginController> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<ElnLoginController>(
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
                    controller.settingsService.setAPI("empty");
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
            ));
  }
}
