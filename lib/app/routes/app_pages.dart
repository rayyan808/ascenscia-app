import 'package:ascenscia/app/modules/agreement/views/agreement_view.dart';
import 'package:ascenscia/app/modules/elementalogin/views/elementa_login_view.dart';
import 'package:ascenscia/app/modules/eln/views/eln_view.dart';
import 'package:ascenscia/app/modules/elnlogin/views/eln_login_view.dart';
import 'package:ascenscia/app/modules/home/views/home_view.dart';
import 'package:ascenscia/app/modules/splash/views/splash_view.dart';
import 'package:flutter/material.dart';

/// Route constants
abstract class Routes {
  static const SPLASH = '/splash';
  static const AGREEMENT = '/agreement';
  static const ELEMENTALOGIN = '/elementalogin';
  static const ELN = '/eln';
  static const ELNLOGIN = '/elnlogin';
  static const HOME = '/home';
  static const PROTOCOLS = '/protocols';
  static const EXPERIMENT = '/experiment';
  static const TABLE = '/table';
  static const NOTE = '/note';
  static const HELP = '/help';
}

/// Route generator function for MaterialApp
Route<dynamic>? generateRoute(RouteSettings settings) {
  switch (settings.name) {
    case Routes.SPLASH:
      return MaterialPageRoute(
        builder: (_) => SplashView(),
      );

    case Routes.AGREEMENT:
      return MaterialPageRoute(
        builder: (_) => AgreementView(),
      );

    case Routes.ELEMENTALOGIN:
      return MaterialPageRoute(
        builder: (_) => ElementaLoginView(),
      );

    case Routes.ELN:
      return MaterialPageRoute(
        builder: (_) => ElnView(),
      );

    case Routes.ELNLOGIN:
      return MaterialPageRoute(
        builder: (_) => ElnLoginView(),
      );

    case Routes.HOME:
      return MaterialPageRoute(
        builder: (_) => HomeView(),
      );

    // Define additional routes with the same pattern
    default:
      return MaterialPageRoute(
        builder: (_) => SplashView(),
      );
  }
}
