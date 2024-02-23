class AppConfig {
  static String rootUrl = "https://elabjournal.com/api/v1/";
  static String ascensciaRootUrl = "https://ascenscia.app/";
  static String researchField = "empty";
}

class ErrorConfig {
  static String errorMessage = "";
  static String requestOptions = "";
}

class LUISConfig {
  static String endpoint =
      "http://onpremdev.westeurope.cloudapp.azure.com:7000/luis/v2.0/apps/%s?q=%s";
}

class LoadingConfig {
  static int itemNumber = 1;
  static String msg = "Getting things ready";
}
