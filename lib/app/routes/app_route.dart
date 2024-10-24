enum AppRoute {
  splash,
  agreement,
  login,
  eln,
  elnlogin,
  home,
  protocols,
  experiment,
  table,
  note,
  help,
  unknown,
}

extension AppRouteExtension on AppRoute {
  String? get path {
    switch (this) {
      case AppRoute.splash:
        return '/splash';
      case AppRoute.agreement:
        return '/agreement';
      case AppRoute.login:
        return '/login';
      case AppRoute.eln:
        return '/eln';
      case AppRoute.elnlogin:
        return '/elnlogin';
      case AppRoute.home:
        return '/home';
      case AppRoute.protocols:
        return '/protocols';
      case AppRoute.experiment:
        return '/protocols/experiment';
      case AppRoute.table:
        return '/protocols/experiment/table';
      case AppRoute.note:
        return '/protocols/experiment/note';
      case AppRoute.help:
        return '/protocols/experiment/help';
      case AppRoute.unknown:
        return null;
    }
  }

  bool get isUnknown {
    return this == AppRoute.unknown;
  }
}
