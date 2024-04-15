import 'package:ascenscia/app/app_config.dart';

class NativeConfigs {
  static final callBackSchema = "https://dev.ascenscia.app";
}

//@TODO: Abstract constants to allow switching between APIs

class GoogleApi {
  static final String rootUrl = "https://www.googleapis.com/auth/drive/";
  static final String experiments = rootUrl + "experiments";
  static final String protocols = AppConfig.rootUrl + "protocols";
  static final String notes = AppConfig.rootUrl + "notes";
  static final String sections = AppConfig.rootUrl + "experiments/%s/sections";
  static final String sectionContent =
      AppConfig.rootUrl + "experiments/sections/%s/content";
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

class DeeplTranslateUrl {
  static final String translateUrl = "https://api-free.deepl.com/v2/translate";
}

class OpenAIUrl {
  static final String openAIUrl = "https://api.openai.com/v1/completions";
}
