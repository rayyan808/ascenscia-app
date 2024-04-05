import 'package:ascenscia/app/modules/biovialogin/views/biovialogin_view.dart';
import 'package:ascenscia/app/modules/elabftwlogin/views/elabftwlogin_view.dart';
import 'package:ascenscia/app/modules/elabjournallogin/views/login_view.dart';
import 'package:ascenscia/app/modules/elabjournallogin/views/qr_scanner.dart';
import 'package:ascenscia/app/modules/elnlogin/controllers/eln_login_controller.dart';
import 'package:ascenscia/app/modules/elnlogin/widgets/eln_login.dart';
import 'package:ascenscia/app/modules/labfolderlogin/controllers/labfolderlogin_controller.dart';
import 'package:ascenscia/app/modules/labfolderlogin/views/labfolderlogin_view.dart';
import 'package:ascenscia/app/modules/laboperatorlogin/views/laboperatorlogin_view.dart';
import 'package:ascenscia/app/modules/rspacelogin/views/rpacelogin_view.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/widgets/main_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ElnLoginView extends GetView<ElnLoginController> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<ElnLoginController>(builder: (controller) {
      // Make ENUM or class out of this, to ensure that every option is availbale
      switch (
        controller.settingsService.getElnOrganization()) {
        case "ElabJournal":
          return ElabJournalLoginView();
        case "RSpace":
          return RSpaceLoginView();
        case "LabFolder":
          return LabFolderLoginView();
        case "LabOperator":
          return LabOperatorLoginView();
        case "Biovia":
          return BioviaLoginView();
        case "ElabFTW":
          return ElabFTWLoginView();
        default:
          return ElnLogin.elab();
      }
    });
  }
}



