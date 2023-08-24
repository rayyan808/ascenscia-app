import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  static String rootUrl = "https://elabjournal.com/api/v1/";
  static String rootUrlProduction = "https://elabjournal.com/api";
  static String ascensciaRootUrl = "https://ascenscialabs.app/";
  static String researchField = "empty";
}

class ErrorConfig {
  static String errorMessage = "";
  static String requestOptions = "";
}

class LoadingConfig {
  static int itemNumber = 1;
  static String msg = "Getting things ready";
}
