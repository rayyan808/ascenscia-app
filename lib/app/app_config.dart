class AppConfig {
  static String rootUrl = "https://elabjournal.com/api/v1/";
  static String rootUrlProduction = "https://elabjournal.com/api";
  static String elementaRootUrl =
      "https://blabla.com/"; //@TODO: Add firebase root url
  //@TODO: Refactor rootURL to elabjournalURL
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