import 'package:ascenscia/app/modules/agreement/bindings/agreement_binding.dart';
import 'package:ascenscia/app/modules/agreement/views/agreement_view.dart';
import 'package:ascenscia/app/modules/autologin/bindings/autologin_binding.dart';
import 'package:ascenscia/app/modules/autologin/views/autologin_view.dart';
import 'package:ascenscia/app/modules/biovialogin/bindings/biovialogin_binding.dart';
import 'package:ascenscia/app/modules/elabftwlogin/bindings/elabftwlogin_binding.dart';
import 'package:ascenscia/app/modules/elabftwlogin/views/elabftwlogin_view.dart';
import 'package:ascenscia/app/modules/elementalogin/bindings/elementa_login_binding.dart';
import 'package:ascenscia/app/modules/elementalogin/views/elementa_login_view.dart';
import 'package:ascenscia/app/modules/labfolderlogin/bindings/labfolderlogin_binding.dart';
import 'package:ascenscia/app/modules/labfolderlogin/views/labfolderlogin_view.dart';
import 'package:ascenscia/app/modules/laboperatorlogin/bindings/laboperatorlogin_binding.dart';
import 'package:ascenscia/app/modules/laboperatorlogin/views/laboperatorlogin_view.dart';
import 'package:ascenscia/app/modules/protocols/bindings/protocols_binding.dart';
import 'package:ascenscia/app/modules/protocols/views/protocols_view.dart';
import 'package:ascenscia/app/modules/rspacelogin/bindings/rspacelogin_binding.dart';
import 'package:ascenscia/app/modules/rspacelogin/views/rpacelogin_view.dart';
import 'package:ascenscia/app/modules/survey/bindings/survey_binding.dart';
import 'package:ascenscia/app/modules/survey/views/survey_view.dart';
import 'package:ascenscia/app/modules/tutorial/bindings/tutorial_binding.dart';
import 'package:ascenscia/app/modules/tutorial/views/tutorial_view.dart';
import 'package:get/get.dart';

import 'package:ascenscia/app/modules/eln/bindings/eln_binding.dart';
import 'package:ascenscia/app/modules/eln/views/eln_view.dart';
import 'package:ascenscia/app/modules/experiment/bindings/experiment_binding.dart';
import 'package:ascenscia/app/modules/experiment/views/experiment_view.dart';
import 'package:ascenscia/app/modules/help/bindings/help_binding.dart';
import 'package:ascenscia/app/modules/help/views/help_view.dart';
import 'package:ascenscia/app/modules/home/bindings/home_binding.dart';
import 'package:ascenscia/app/modules/home/views/home_view.dart';
import 'package:ascenscia/app/modules/elabjournallogin/bindings/login_binding.dart';
import 'package:ascenscia/app/modules/elabjournallogin/views/login_view.dart';
import 'package:ascenscia/app/modules/note/bindings/note_binding.dart';
import 'package:ascenscia/app/modules/note/views/note_view.dart';
import 'package:ascenscia/app/modules/splash/bindings/splash_binding.dart';
import 'package:ascenscia/app/modules/splash/views/splash_view.dart';

import '../modules/biovialogin/views/biovialogin_view.dart';

part 'app_routes.dart';

class AppPages {
  static const INITIAL = Routes.SPLASH;

  static final routes = [
    GetPage(
      name: Routes.AGREEMENT,
      page: () => AgreementView(),
      binding: AgreementBinding(),
    ),
    GetPage(
      name: Routes.RSPACELOGIN,
      page: () => RSpaceLoginView(),
      binding: RSpaceLoginBinding(),
    ),
    GetPage(
      name: Routes.LABFOLDERLOGIN,
      page: () => LabFolderLoginView(),
      binding: LabFolderLoginBinding(),
    ),
    GetPage(
      name: Routes.LABOPERATORLOGIN,
      page: () => LabOperatorLoginView(),
      binding: LabOperatorLoginBinding(),
    ),
    GetPage(
      name: Routes.HOME,
      page: () => HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: Routes.SPLASH,
      page: () => SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: Routes.SURVEY,
      page: () => surveyApp(),
      binding: SurveyBinding(),
    ),
    GetPage(
      name: Routes.PROTOCOLS,
      page: () => ProtocolsView(),
      binding: ProtocolsBinding(),
    ),
    GetPage(
      name: Routes.AUTOLOGIN,
      page: () => AutoLoginView(),
      binding: AutoLoginBinding(),
    ),
    GetPage(
      name: Routes.ELEMENTALOGIN,
      page: () => ElementaLoginView(),
      binding: ElementaLoginBinding(),
    ),
    GetPage(
      name: Routes.BIOVIALOGIN,
      page: () => BioviaLoginView(),
      binding: BioviaLoginBinding(),
    ),
    GetPage(
      name: Routes.ELABFTWLOGIN,
      page: () => ElabFTWLoginView(),
      binding: ElabFTWLoginBinding(),
    ),
    GetPage(
      name: Routes.ELABJOURNALLOGIN,
      page: () => ElabJournalLoginView(),
      binding: ElabJournalLoginBinding(),
    ),
    GetPage(
      name: Routes.ELN,
      page: () => ElnView(),
      binding: ElnBinding(),
    ),
    GetPage(
      name: Routes.EXPERIMENT,
      page: () => ExperimentView(),
      binding: ExperimentBinding(),
    ),
    GetPage(
        name: Routes.NOTE,
        page: () => NoteView(),
        binding: NoteBinding(),
        transition: Transition.fade,
        fullscreenDialog: true),
    GetPage(
      name: Routes.HELP,
      page: () => HelpView(),
      binding: HelpBinding(),
    ),
    GetPage(
      name: Routes.TUTORIAL,
      page: () => TutorialView(),
      binding: TutorialBinding(),
    ),
  ];
}
