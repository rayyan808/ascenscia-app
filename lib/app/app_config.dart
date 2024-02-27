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
  static String cloudEndpoint =
      "https://ascenscia-prediction-luis.cognitiveservices.azure.com/luis/v2.0/apps/%s?q=%s";
  // static String endpoint =
  //     "http://onpremdev.westeurope.cloudapp.azure.com:7000/luis/v2.0/apps/%s?q=%s";
  static String endpoint =
      "http://onpremdev.westeurope.cloudapp.azure.com:7000/luis/prediction/v3.0/apps/%s/slots/production/predict?verbose=true&show-all-intents=true&log=true&subscription-key=580ca395d1d84ed09b6a2ea92b942bf3&query=%s";
}

class LoadingConfig {
  static int itemNumber = 1;
  static String msg = "Getting things ready";
}
