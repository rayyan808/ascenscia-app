class UserModel {
  int userID = 0;
  String username = "";
  String email = "";
  String firstName = "";
  String lastName = "";
  bool surveyVirgin = true;
  UserModel(
      {required this.userID,
      required this.username,
      required this.email,
      required this.firstName,
      required this.lastName,
      required this.surveyVirgin});

  UserModel.fromJson(Map<String, dynamic> json) {
    userID = json['userID'];
    username = json['username'];
    email = json['email'];
    firstName = json['firstName'];
    lastName = json['lastName'];
    surveyVirgin = json['surveyVirgin'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['userID'] = this.userID;
    data['username'] = this.username;
    data['email'] = this.email;
    data['firstName'] = this.firstName;
    data['lastName'] = this.lastName;
    data['surveyVirgin'] = this.surveyVirgin;
    return data;
  }
}
