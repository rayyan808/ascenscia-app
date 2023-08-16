class UserSchema {
  late String id;
  late String username;
  late String access_token;
  late String email;
  late String password;
  late String role;
  late String organization;
  late int loginCounter;
  UserSchema(
      {required this.id,
      required this.username,
      required this.access_token,
      required this.email,
      required this.password,
      required this.role,
      required this.organization,
      required this.loginCounter});

  UserSchema.fromJson(Map<String, dynamic> mongoJson) {
    this.id = mongoJson['id'];
    this.username = mongoJson['username'];
    this.access_token = mongoJson['access_token'];
    this.email = mongoJson['email'];
    this.password = mongoJson['password'];
    this.role = mongoJson['role'];
    this.organization = mongoJson['organization'];
    this.loginCounter = mongoJson['loginCounter'] ?? 0;
    logAttributes();
  }

  logAttributes() {
    print(
        "id: $id, username: $username, access_token: $access_token, email: $email, password: $password, role: $role, organization: $organization, loginCounter: $loginCounter");
  }
}
