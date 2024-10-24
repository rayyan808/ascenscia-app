import 'package:ascenscia/app/modules/agreement/views/agreement_view.dart';
import 'package:ascenscia/app/modules/elementalogin/views/elementa_login_view.dart';
import 'package:ascenscia/app/modules/experiment/views/experiment_view.dart';
import 'package:ascenscia/app/modules/help/views/help_view.dart';
import 'package:ascenscia/app/modules/note/views/note_view.dart';
import 'package:ascenscia/app/modules/splash/controllers/splash_controller.dart';
import 'package:ascenscia/app/modules/splash/views/splash_view.dart';
import 'package:ascenscia/app/modules/table/views/table_view.dart';
import 'package:ascenscia/app/routes/app_route.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AppRouterDelegate extends RouterDelegate<AppRoute>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<AppRoute> {
  AppRoute? _currentRoute;
  AppRoute? _subRoute;

  AppRouterDelegate();
  AppRoute? get currentConfiguration => _currentRoute;

  @override
  GlobalKey<NavigatorState>? get navigatorKey => GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    Get.lazyPut<SplashController>(() => SplashController());

    return Navigator(
      key: navigatorKey,
      pages: [
        if (_currentRoute == AppRoute.splash) MaterialPage(child: SplashView()),
        if (_currentRoute == AppRoute.agreement)
          MaterialPage(child: AgreementView()),
        if (_currentRoute == AppRoute.login)
          MaterialPage(child: ElementaLoginView()),
        if (_currentRoute == AppRoute.home)
          MaterialPage(child: ElementaLoginView()),
        if (_currentRoute == AppRoute.experiment) ...[
          MaterialPage(child: ExperimentView()),
          if (_subRoute == AppRoute.table) MaterialPage(child: TableView()),
          if (_subRoute == AppRoute.note) MaterialPage(child: NoteView()),
          if (_subRoute == AppRoute.help) MaterialPage(child: HelpView()),
        ],
      ],
      onPopPage: (route, result) => route.didPop(result),
    );
  }

  @override
  Future<void> setNewRoutePath(AppRoute configuration) async {
    _currentRoute = configuration;
    notifyListeners();
  }

  @override
  Future<bool> popRoute() {
    if (_subRoute != null) {
      _subRoute = null;
      notifyListeners();
      return Future.value(true);
    } else if (_currentRoute != AppRoute.splash) {
      _currentRoute = AppRoute.splash;
      notifyListeners();
      return Future.value(true);
    }
    return Future.value(false);
  }
}
