import 'package:elementa/app/app_api_url.dart';
import 'package:elementa/app/data/models/auth_model.dart';
//import 'package:elementa/app/data/models/user_model.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/get_state_manager.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:elementa/app/routes/app_pages.dart';

class AuthApi extends GetxService {
  var networkService = Get.put(NetworkService());
  //@TOOD: Where is this networking coming from?
  Future<AuthModel> login(String username, String password) async {
    //@TODO: Intepret json  HEADER
    var response = await networkService.post(AppApiUrl.login,
        body: {"username": username, "password": password});
    return AuthModel.fromJson(response.data);
  }

  Future<void> elementaLogin(String username, String password) async {
    //@TODO: Intepret json  HEADER
    try {
      FirebaseAuth auth = FirebaseAuth.instance;
      auth.authStateChanges().listen((User? user) {
        if (user == null) {
          notifyClient('You are logged out.');
        } else {
          notifyClient('You are logged in.');
          Get.offAndToNamed(Routes
              .ELN); //@TODO: Route to ELN Login, Re-factor ELN Login Route name
        }
      });
      UserCredential userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: username, password: password);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        notifyClient('No user found for that email.');
      } else if (e.code == 'wrong-password') {
        notifyClient('Wrong password provided for that user.');
      }
    }
  }

  void notifyClient(String s) async {
    await Future.delayed(Duration(seconds: 1));
    Get.snackbar("Elementa info", s,
        backgroundColor: UiConstants.primaryColor,
        colorText: UiConstants.redAccent,
        snackPosition: SnackPosition.BOTTOM);
  }
}
