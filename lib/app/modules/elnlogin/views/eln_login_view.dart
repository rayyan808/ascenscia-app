import 'package:ascenscia/app/modules/elabjournallogin/views/login_view.dart';
import 'package:ascenscia/app/modules/elnlogin/controllers/eln_login_controller.dart';
import 'package:ascenscia/app/modules/elnlogin/widgets/biovia_login_form.dart';
import 'package:ascenscia/app/modules/elnlogin/widgets/elabftw_login_form.dart';
import 'package:ascenscia/app/modules/elnlogin/widgets/eln_login.dart';
import 'package:ascenscia/app/modules/elnlogin/widgets/labfolder_login_form.dart';
import 'package:ascenscia/app/modules/elnlogin/widgets/laboperator_login_form.dart';
import 'package:ascenscia/app/modules/elnlogin/widgets/rspace_login_form.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ElnLoginView extends GetView<ElnLoginController> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<ElnLoginController>(
      builder: (controller) {
        // Make ENUM out of this, to ensure that every option is available
        switch (controller.settingsService.getElnOrganization()) {
          // Constants gebruiken
          case "ElabJournal":
            return ElabJournalLoginView();
          case "RSpace":
            return ElnLogin(
                title: 'RSpace',
                cachedNetworkImage: true,
                imageUrl:
                    "https://store-images.s-microsoft.com/image/apps.27424.9f613b82-c06d-4945-b485-c937d1143fe1.06557e50-7d0d-41e9-a5b7-a9cd600985a2.20461b29-72e5-4386-a343-bc325e561076.png",
                body: RSpaceLoginForm());
          case "LabFolder":
            return ElnLogin(
                title: "LabFolder",
                imageUrl: "assets/images/connection_logos/labfolder.png",
                body: LabFolderLoginForm());
          case "LabOperator":
            return ElnLogin(
                title: "LabOperator",
                imageUrl: "assets/images/connection_logos/laboperator.png",
                body: LabOperatorLoginForm());
          case "Biovia":
            return ElnLogin(
                title: "BioVia",
                imageUrl: "assets/images/connection_logos/biovia_logo.png",
                body: BioviaLoginForm());
          case "ElabFTW":
            return ElnLogin(
                title: "ElabFTW",
                imageUrl: "assets/images/connection_logos/elabftw-logo.png",
                body: ElabFTWLoginForm());
          default:
            return ElnLogin(
                title: 'RSpace',
                imageUrl:
                    "https://store-images.s-microsoft.com/image/apps.27424.9f613b82-c06d-4945-b485-c937d1143fe1.06557e50-7d0d-41e9-a5b7-a9cd600985a2.20461b29-72e5-4386-a343-bc325e561076.png",
                body: RSpaceLoginForm());
        }
      },
    );
  }
}
