import 'package:elementa/app/app_config.dart';

class AppApiUrl {
  static final String login = AppConfig.rootUrl + "auth/user";
  static final String experiments = AppConfig.rootUrl + "experiments";
  static final String protocols = AppConfig.rootUrl + "protocols";
  static final String notes = AppConfig.rootUrl + "notes";
  static final String sections = AppConfig.rootUrl + "experiments/%s/sections";
  static final String sectionContent =
      AppConfig.rootUrl + "experiments/sections/%s/content";
}
