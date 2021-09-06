import 'package:elementa/app/app_api_url.dart';
import 'package:elementa/app/data/models/auth_model.dart';
//import 'package:elementa/app/data/models/user_model.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/get_state_manager.dart';

class AuthApi extends GetxService {
  var networkService = Get.put(NetworkService());
  Future<AuthModel> login(String username, String password) async {
    var response = await networkService.post(AppApiUrl.login,
        body: {"username": username, "password": password});
    return AuthModel.fromJson(response.data);
  }
}
