import 'package:ascenscia/app/modules/agreement/bindings/agreement_binding.dart';
import 'package:ascenscia/app/modules/agreement/views/agreement_view.dart';
import 'package:ascenscia/app/modules/elementalogin/bindings/elementa_login_binding.dart';
import 'package:ascenscia/app/modules/elementalogin/views/elementa_login_view.dart';
import 'package:ascenscia/app/modules/scinotelogin/bindings/scinotelogin_binding.dart';
import 'package:ascenscia/app/modules/scinotelogin/views/scinotelogin_view.dart';
import 'package:get/get.dart';

import 'package:ascenscia/app/modules/eln/bindings/eln_binding.dart';
import 'package:ascenscia/app/modules/eln/views/eln_view.dart';
import 'package:ascenscia/app/modules/elnlogin/bindings/eln_login_binding.dart';
import 'package:ascenscia/app/modules/elnlogin/views/eln_login_view.dart';
import 'package:ascenscia/app/modules/experiment/bindings/experiment_binding.dart';
import 'package:ascenscia/app/modules/experiment/views/experiment_view.dart';
import 'package:ascenscia/app/modules/help/bindings/help_binding.dart';
import 'package:ascenscia/app/modules/help/views/help_view.dart';
import 'package:ascenscia/app/modules/home/bindings/home_binding.dart';
import 'package:ascenscia/app/modules/home/views/home_view.dart';
import 'package:ascenscia/app/modules/note/bindings/note_binding.dart';
import 'package:ascenscia/app/modules/note/views/note_view.dart';
import 'package:ascenscia/app/modules/splash/bindings/splash_binding.dart';
import 'package:ascenscia/app/modules/splash/views/splash_view.dart';

part 'app_routes.dart';

class AppPages {
  static const INITIAL = Routes.SPLASH;

  static final routes = [
    GetPage(
      name: Routes.SPLASH,
      page: () => SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: Routes.AGREEMENT,
      page: () => AgreementView(),
      binding: AgreementBinding(),
    ),
    GetPage(
      name: Routes.ELEMENTALOGIN,
      page: () => ElementaLoginView(),
      binding: ElementaLoginBinding(),
    ),
    GetPage(
      name: Routes.ELN,
      page: () => ElnView(),
      binding: ElnBinding(),
    ),
    GetPage(
      name: Routes.ELNLOGIN,
      page: () => ElnLoginView(),
      binding: ElnLoginBinding(),
    ),
    GetPage(
      name: Routes.HOME,
      page: () => HomeView(),
      binding: HomeBinding(),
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
      name: Routes.SCINOTELOGIN,
      page: () => SciNoteLoginView(),
      binding: SciNoteLoginBinding(),
    ),
  ];
}
