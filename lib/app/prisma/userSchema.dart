import 'package:flutter/foundation.dart';

class UserSchema {
  late String id;
  late String username;
  late String email;
  late String role;
  late String organization;
  late int loginCounter;
  UserSchema(
      {required this.id,
      required this.username,
      required this.email,
      required this.role,
      required this.organization,
      required this.loginCounter});

  UserSchema.fromJson(Map<String, dynamic> mongoJson) {
    this.id = mongoJson['_id'];
    this.username = mongoJson['username'];
    this.email = mongoJson['email'];
    this.role = mongoJson['role'];
    this.organization = mongoJson['organization'];
    this.loginCounter = mongoJson['loginCounter'] ?? 0;
    logAttributes();
  }

  logAttributes() {
    debugPrint(
        "id: $id, username: $username, email: $email, role: $role, organization: $organization, loginCounter: $loginCounter");
  }
}
