class AppConfig {
  static String rootUrl = "https://elabjournal.com/api/v1/";
  static String ascensciaRootUrl = "https://ascenscia.app/";
  static String researchField = "empty";
  static String cloudEndPoint = "elementaspeech.cognitiveservices.azure.com/";
  static String cloudLUISEndpoint =
      "ascenscia-prediction-luis.cognitiveservices.azure.com";
  static String onPremiseEndpoint = "onpremdev.westeurope.cloudapp.azure.com";
}

class HttpProtocols {
  static String https = "https://";
  static String http = "http://";
  static String websocket = "ws://";
}

class ErrorConfig {
  static String errorMessage = "";
  static String requestOptions = "";
}

class OnPremiseConfig {
  static String luisPort = "7000";
  static String sttPort = "8000";
  static String ttsPort = "9000";
}

class AzureConfig {
  static String region = "westeurope";
  static String subscriptionKey =
      "8a490f415de745bd86b0ba8edb8b1e6e"; //@TODO: Security Fix: Move this to ENV
  static String luisSubscriptionKey = "580ca395d1d84ed09b6a2ea92b942bf3";
  static String luisV3Query =
      "luis/prediction/v3.0/apps/%s/slots/production/predict?verbose=true&show-all-intents=false&log=true&subscription-key=$luisSubscriptionKey&query=%s";
  static String cloudLUISEndpoint =
      "${HttpProtocols.https}${AppConfig.cloudLUISEndpoint}/$luisV3Query";
  static String onPremiseLUISEndpoint =
      "${HttpProtocols.http}${AppConfig.onPremiseEndpoint}:${OnPremiseConfig.luisPort}/$luisV3Query";
  static String onPremiseTTSEndpoint =
      "${HttpProtocols.http}${AppConfig.onPremiseEndpoint}:${OnPremiseConfig.ttsPort}";
  static String onPremiseSTTEndpoint =
      "${HttpProtocols.websocket}${AppConfig.onPremiseEndpoint}:${OnPremiseConfig.sttPort}";
}

class LoadingConfig {
  static int itemNumber = 1;
  static String msg = "Getting things ready";
}
