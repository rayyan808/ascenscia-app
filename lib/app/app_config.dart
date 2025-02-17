class AppConfig {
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

class LuisAppIDs {
  var languageAppIDs = {
    "en-US": "e76c5d71-abeb-4968-ac13-f92471a2a127",
    "es-ES": "6af0186a-41e4-4163-b14f-339058871941",
    "fr-FR": "7b1fc786-75c9-499d-a196-177cab0500f1",
    "de-DE": "946146cf-dfa3-4434-ac31-249b649c9a7e",
    "fi-FI": "75e9d54d-a596-4fe1-aaf7-d0e239dde9fd",
    "nl-NL" : "e6b77c60-195a-4f0c-a9b9-353560f7c97b"
  };
  var labOperatorAppID = "b2c76734-0400-4dba-a53f-a4268d3c97bb";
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

class AIConfig {
  static String endpoint =
      "https://azureopenaiascenscia.openai.azure.com/openai/deployments/ascenscia-gpt4o/chat/completions?api-version=2024-02-15-preview";
}

class EnvironmentVariables {
  static String azureOpenAIKey = "UNINITIALIZED_API_KEY";
  static String openAIToken = "UNINITIALIZED_TOKEN";
  static String deepLToken = "UNINITIALIZED_TOKEN";
  static String labOperatorClientID = "UNINITIALIZED_CLIENT_ID";
  static String labOperatorClientSecret = "UNINITIALIZED_CLIENT_SECRET";
  static String azureOcrKey = "UNINITIALIZED OCR KEY";
}

class LoadingConfig {
  static int itemNumber = 1;
  static String msg = "Getting things ready";
}
