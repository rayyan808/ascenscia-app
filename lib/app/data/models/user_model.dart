class UserModel {
  int userID = 0;
  String username = "";
  String email = "";
  String firstName = "";
  String lastName = "";

  UserModel({
    this.userID,
    this.username,
    this.email,
    this.firstName,
    this.lastName,
  });

  UserModel.fromJson(Map<String, dynamic> json) {
    userID = json['userID'];
    username = json['username'];
    email = json['email'];
    firstName = json['firstName'];
    lastName = json['lastName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['userID'] = this.userID;
    data['username'] = this.username;
    data['email'] = this.email;
    data['firstName'] = this.firstName;
    data['lastName'] = this.lastName;
    return data;
  }
}
