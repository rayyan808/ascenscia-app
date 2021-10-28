class SettingsModel {
  bool surveyVirgin = true;
  String accessToken = "empty";
  String rootURL = "empty";
  SettingsModel(
      {required this.surveyVirgin,
      required this.accessToken,
      required this.rootURL});

  SettingsModel.fromJson(Map<String, dynamic> json) {
    print("Reading Settings Model from JSON..");
    this.surveyVirgin =
        json['surveyVirgin'].isEmpty ? true : json['surveyVirgin'];
    this.accessToken =
        json['accessToken'].isEmpty ? "empty" : json['accessToken'];
    this.rootURL = json['rootURL'].isEmpty ? "empty" : json['rootURL'];
    return;
  }

  Map<String, dynamic> toJson() {
    print("Converting Settings Model to JSON..");
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['surveyVirgin'] = this.surveyVirgin;
    data['accessToken'] = this.accessToken;
    data['rootURL'] = this.rootURL;
    return data;
  }
}
