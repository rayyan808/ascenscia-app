import 'package:elementa/app/app_api_url.dart';
import 'package:elementa/app/data/models/auth_model.dart';
//import 'package:elementa/app/data/models/user_model.dart';
import 'package:elementa/app/services/network_service.dart';

import 'package:get/get.dart';
import 'package:get/get_state_manager/get_state_manager.dart';


// WE DONT USE THIS NOW, USED FOR LOG IN WITH USERNAME + PASS
class AuthApi extends GetxService {
  NetworkService networkService = Get.find<NetworkService>();
  //@TOOD: Where is this networking coming from?
  Future<AuthModel> login(String username, String password) async {
    //@TODO: Intepret json  HEADER
    var response = await networkService.post(AppApiUrl.login,
        body: {"username": username, "password": password});
    return AuthModel.fromJson(response.data);
  }
}
