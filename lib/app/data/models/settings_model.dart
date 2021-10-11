class SettingsModel {
  bool surveyVirgin = true;

  SettingsModel({required this.surveyVirgin});

  SettingsModel.fromJson(Map<String, dynamic> json) {
    print("Reading Settings Model from JSON..");
    this.surveyVirgin =
        json['surveyVirgin'].isEmpty ? true : json['surveyVirgin'];
    return;
  }

  Map<String, dynamic> toJson() {
    print("Converting Settings Model to JSON..");
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['surveyVirgin'] = this.surveyVirgin;
    return data;
  }
}
