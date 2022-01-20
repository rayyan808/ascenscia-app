class SettingsModel {
  bool surveyVirgin = true;
  String accessToken = "empty";
  String rootURL = "empty";
  String elementaUsername = "empty";
  String elementaPassword = "empty";
  bool admin = false;
  String currentAPI = "empty";
  String language = "English";
  String researchField = "empty";
  SettingsModel(
      {required this.surveyVirgin,
        required this.elementaUsername,
        required this.elementaPassword,
      required this.accessToken,
      required this.rootURL,
      required this.currentAPI,
        required this.language
      });

  SettingsModel.fromJson(Map<String, dynamic> json) {
    print("Reading Settings Model from JSON..");
    this.surveyVirgin = json['surveyVirgin'];
    this.elementaUsername = json['elementaUsername'];
    this.accessToken = json['accessToken'];
    this.rootURL = json['rootURL'];
    this.currentAPI = json['API'];
    this.elementaPassword = json['elementaPassword'];
    this.language = json['language'];
    return;
  }
  
  Map<String, dynamic> toJson() {
    print("Converting Settings Model to JSON..");
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['elementaUsername'] = this.elementaUsername;
    data['surveyVirgin'] = this.surveyVirgin;
    data['accessToken'] = this.accessToken;
    data['rootURL'] = this.rootURL;
    data['API'] = this.currentAPI;
    data['elementaPassword'] = this.elementaPassword;
    data['language'] = this.language;
    return data;
  }
}
