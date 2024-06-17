class SciNoteApi {
  static var defaultUrl = "https://%s.scinote.net/";
  static final Map<String, String> authObject = {
    "grant_type": "client_credentials",
    "client_id": "clientId",
    "client_secret": "clientSecret"
  };
  static final String oAuthAuthorize =
      "oauth/authorize/?client_id=%s&redirect_uri=%s&response_type=code";
  static final String clientID = "2f1cf862-7a13-4899-8bbd-2b8d882d47e6";
  static final String redirectUri = "urn:ietf:wg:oauth:2.0:oob";
  static final String clientSecret = "9f603828-9a92-41a5-a677-de8b4ac963f8";
  static final String oAuthExchange = "oauth/token";
  static final String v1 = "v1/";
  static final String v2 = "v2/";
  static String teams = "teams";
  static String projects = "projects";
  static String experiments = "experiments";
  static String protocolID = "protocols";
  static String protocolsPaged = "protocols/%s/steps?page[size]=100";
  static String protocols = "protocols/%s/steps";
  static String stepText = "step_texts";
  static String tables = "tables";
  static String checklistItems = "checklist_items";
  static String images = "attachments";
  static String stepNote = "step_texts";
  static String results = "results";
  static String resultText = "texts";
}
