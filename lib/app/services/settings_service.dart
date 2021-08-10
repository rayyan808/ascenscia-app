import 'package:elementa/app/data/models/auth_model.dart';
import 'package:elementa/app/data/models/user_model.dart';
import 'package:get/get_state_manager/get_state_manager.dart';

class SettingsService extends GetxService {
  late AuthModel currentUser = new AuthModel(token: "initial", user: UserModel(userID: 0, username: "", email: "", firstName: "", lastName: ""));
}
