import 'package:ascenscia/app/modules/elnlogin/controllers/eln_login_controller.dart';
import 'package:ascenscia/app/modules/elnlogin/widgets/eln_login.dart';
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

    print(controller.settingsService.getElnOrganization());
    // Make ENUM or class out of this, to ensure that every option is availbale
    switch ("ElabJournal") {
      case "ElabJournal":
        return ElnLogin.elab();
      case "RSpace":
        return ElnLogin.rspace(); 
      case "LabFolder":
        return ElnLogin.labFolder(); 
      case "LabOperator":
        return ElnLogin.labOperator(); 
      case "Biovia":
        return ElnLogin.biovia(); 
      case "ElabFTW":
        return ElnLogin.elabFtw(); 
      default:
        return ElnLogin.elab();
    }
  }
}
