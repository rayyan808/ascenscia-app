import 'package:ascenscia/app/routes/app_route.dart';
import 'package:flutter/material.dart';

class AppRouteInformationParser extends RouteInformationParser<AppRoute> {
  @override
  Future<AppRoute> parseRouteInformation(
      RouteInformation routeInformation) async {
    final uri = routeInformation.uri;

    if (uri.pathSegments.length == 1) {
      switch (uri.pathSegments[0]) {
        case 'splash':
          return AppRoute.splash;
        case 'login':
          return AppRoute.login;
        case 'protocols':
          return AppRoute.protocols;
      }

      if (uri.pathSegments.length == 2 && uri.pathSegments[0] == 'protocols') {
        if (uri.pathSegments[1] == 'experiment') {
          return AppRoute.experiment;
        }
      }

      if (uri.pathSegments.length == 3 &&
          uri.pathSegments[0] == 'protocols' &&
          uri.pathSegments[1] == 'experiment') {
        switch (uri.pathSegments[2]) {
          case 'table':
            return AppRoute.table;
          case 'note':
            return AppRoute.note;
          case 'help':
            return AppRoute.help;
        }
      }
    }
    return AppRoute.splash;
  }

  @override
  RouteInformation? restoreRouteInformation(AppRoute configuration) {
    return configuration.path != null
        ? RouteInformation(uri: Uri.parse(configuration.path ?? '/'))
        : null;
  }
}
