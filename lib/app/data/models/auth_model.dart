import 'package:elementa/app/data/models/user_model.dart';

class AuthModel {
  String token = "initial";
  bool surveyVirgin = true;
  UserModel user = new UserModel(
      userID: 0,
      username: "",
      email: "",
      firstName: "",
      lastName: "",
      surveyVirgin: false);

  AuthModel({required this.token, required this.user});

  AuthModel.fromJson(Map<String, dynamic> json) {
    this.token = json['token'];
    this.user =
        (json['user'] != null ? new UserModel.fromJson(json['user']) : null)!;
    this.surveyVirgin = json['surveyVirgin'];
    return;
  }
  //@TODO: Add asttribute 'virgin' and re-connect hierarchy
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['token'] = this.token;
    data['user'] = this.user.toJson();
    data['surveyVirgin'] = this.surveyVirgin;
    return data;
  }
}
