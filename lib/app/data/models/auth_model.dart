import 'package:elementa/app/data/models/user_model.dart';

class AuthModel {
  String token = "initial";
  UserModel user = new UserModel(userID: 0, username: "", email: "", firstName: "", lastName: "");

  AuthModel({required this.token, required this.user}){

  }

   AuthModel.fromJson(Map<String, dynamic> json) {
    this.token = json['token'];
    this.user = (json['user'] != null ? new UserModel.fromJson(json['user']) : null)!;
    return;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['token'] = this.token;
    if (this.user != null) {
      data['user'] = this.user.toJson();
    }
    return data;
  }
}
