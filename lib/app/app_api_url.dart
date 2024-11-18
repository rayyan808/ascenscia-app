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
  static final String uploadDeviceInfo = "api/app/deviceInfo";
  static final String getUserByUsername =
      "api/users/%s/username/%s"; //organization//username
}

class DeeplTranslateUrl {
  static final String translateUrl = "https://api-free.deepl.com/v2/translate";
}

class OpenAIUrl {
  static final String url = "https://api.openai.com/v1/chat/completions";
}
