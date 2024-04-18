import 'package:ascenscia/app/app_config.dart';

class NativeConfigs {
  static final callBackSchema = "https://dev.ascenscia.app";
}

class NativeConfigs {
  static final callBackSchema = "https://dev.ascenscia.app";
}

class ElementaApi {
  static final String login = "api/auth/login";
  static final String refreshToken = "api/auth/refresh";
  static final String validate = "api/auth/validate";
  static final String verifySession = "api/verifySession";
  static final String requestPassword = "api/auth/requestReset";
  static final String audioSocket = "audio/";
  static final String uploadActivity = "api/activities/upload";
  static final String getUserByUsername =
      "api/users/%s/username/%s"; //organization//username
}

class RSpaceApi {
  static String experiments = "documents?pageNumber=%s&pageSize=20";
  static String search = "documents?query=%s";
  static String protocols = "documents/%s";
  static String whoAmI = "userDetails/whoami";
  static String images = "files";
  // INVENTORY FOR SAMPLES
  static String samples = "inventory/v1/listOfMaterials/forDocument/%s";
}

class SciNoteApi {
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
  static String protocols = "protocols/%s/steps";
  static String checklists = "checklists";
  static String checklistItems = "checklist_items";
  static String images = "attachments";
  static String stepNote = "step_texts";
  static String results = "results";
  static String resultText = "texts";
}

class ElabftwApi {
  static String experiments = "experiments";
  static String experiment = "experiments/%s";
  static String protocols = "experiments/%s";
  static String status = "info";
  static String images = "experiments/%s/uploads";
  static String notes = "experiments/%s/comments";
}

class DeeplTranslateUrl {
  static final String translateUrl = "https://api-free.deepl.com/v2/translate";
}

class OpenAIUrl {
  static final String openAIUrl = "https://api.openai.com/v1/completions";
}
