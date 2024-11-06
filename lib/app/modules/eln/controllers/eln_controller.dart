import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/api/notebook_api.dart';
import 'package:ascenscia/app/data/api/notebooks/labfolder/constants.dart';
import 'package:ascenscia/app/data/api/notebooks/laboperator/constants.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/main.dart';
import 'package:flutter/widgets.dart';
import 'package:get_storage/get_storage.dart';
import 'package:sprintf/sprintf.dart';

class ElnController extends ChangeNotifier {
  String selectedAPI = "empty";
  final count = 0;
  final box = GetStorage();
  NotebookAPI notebookAPI = getIt<NotebookAPI>();
  SettingsService settingsService = getIt<SettingsService>();
  LoadingState loadingState = LoadingState.waiting;
  void setSelectedAPI(String chosen) {
    selectedAPI = chosen;
    settingsService.setAPI(chosen);
  }

  ElnController() {
    isAPISaved(settingsService.getAPI()).then((signedIn) {
      if (!signedIn) {
        this.loadingState = LoadingState.done;
        selectedAPI = UiConstants.elnTiles.entries.first.key;
        settingsService.setAPI(selectedAPI);
        notifyListeners();
      } else {
        this.disposeAndTransfer();
      }
    });
  }
  Future<bool> isAPISaved(String previousAPI) async {
    if (previousAPI != "empty") {
      print('User was signed into $previousAPI, Attempting re-login..');
      selectedAPI = previousAPI;
      await callAPILogin();
      return true;
    } else {
      print('User was logged out, allowing ELN selection');
      return false;
    }
  }

  Future<bool?> callAPILogin() async {
    var isTokenValid = settingsService.getAccessToken() != "empty";
    if (!isTokenValid) {
      // TODO check correct way of processing this
      // Navigator.restorablePushNamedAndRemoveUntil(
      //     context, Routes.ELNLOGIN, (route) => false);
      return false;
    } else {
      var rootUrl = settingsService.getSavedRootURL();
      switch (selectedAPI) {
        case "ElabJournal":
          print(await loginElab(isTokenValid, rootUrl));
          return await loginElab(isTokenValid, rootUrl);
        case "RSpace":
          return await loginRSpace(isTokenValid, rootUrl);
        case "LabFolder":
          return await loginLabFolder(isTokenValid, rootUrl);
        case "LabOperator":
          return await loginLabOperator(isTokenValid, rootUrl);
        case "Biovia":
          return await loginBiovia(isTokenValid, rootUrl);
        case "ElabFTW":
          return await loginElabFTW(isTokenValid, rootUrl);
        case "SciNote":
          return await loginSciNote(isTokenValid, rootUrl);
        case "LabGuru":
          return await loginLabGuru(isTokenValid, rootUrl);
        default:
          print("Logical error, callAPILogin with $selectedAPI");
          return null;
      }
    }
  }

  Future<bool> loginLabFolder(bool isTokenValid, String rootUrl) async {
    if (isTokenValid) {
      debugPrint("Attempting to verify previous access token..");
      var organization = settingsService.getELNOrganization();
      var auth = await notebookAPI.loadAPI(
          "LabFolder",
          sprintf(LabFolderAPI.defaultURL, [organization]),
          settingsService.getAccessToken());
      if (auth) {
        disposeAndTransfer();
        return true;
      } else {
        return false;
      }
    } else {
      return false;
    }
  }

  Future<bool> loginBiovia(bool isTokenValid, String rootUrl) async {
    if (isTokenValid) {
      debugPrint("Attempting to verify previous access token..");
      var auth = await notebookAPI.loadAPI(
          "Biovia", rootUrl, settingsService.getAccessToken());
      if (auth) {
        disposeAndTransfer();
        return true;
      } else {
        return false;
      }
    } else {
      return false;
    }
  }

  Future<bool> loginElabFTW(bool isTokenValid, String rootUrl) async {
    if (isTokenValid) {
      debugPrint("Attempting to verify previous access token..");
      var auth = await notebookAPI.loadAPI(
          "ElabFTW", rootUrl, settingsService.getAccessToken());
      if (auth) {
        disposeAndTransfer();
        return true;
      } else {
        return false;
      }
    } else {
      return false;
    }
  }

  Future<bool> loginLabOperator(bool isTokenValid, String rootUrl) async {
    if (isTokenValid) {
      var organization = settingsService.getELNOrganization();
      print("READING STORAGE VALUE: $organization");
      var auth = await notebookAPI.loadAPI(
          "LabOperator",
          sprintf(LabOperatorAPI.defaultURL, [organization]),
          settingsService.getAccessToken());
      if (auth) {
        disposeAndTransfer();
        return true;
      } else {
        return false;
      }
    } else {
      return false;
    }
  }

  Future<bool> loginSciNote(bool isTokenValid, String rootUrl) async {
    if (isTokenValid) {
      print("Attempting to verify previous client ID and secret..");
      var auth = await notebookAPI.loadAPI(
          "SciNote", rootUrl, settingsService.getAccessToken());

      if (auth) {
        disposeAndTransfer();
        return true;
      } else {
        return false;
      }
    } else {
      return false;
    }
  }

  Future<bool> loginElab(bool isTokenValid, String rootUrl) async {
    if (isTokenValid) {
      debugPrint("Attempting to verify previous credentials..");
      var auth = await notebookAPI.loadAPI(
          "ElabJournal", rootUrl, settingsService.getAccessToken());
      print('auth $auth');
      if (auth) {
        // disposeAndTransfer();
        return true;
      } else {
        return false;
      }
    } else {
      return false;
    }
  }

  Future<bool> loginLabGuru(bool isTokenValid, String rootUrl) async {
    if (isTokenValid) {
      print("Attempting to verify previous client ID and secret..");
      var auth = await notebookAPI.loadAPI(
          "LabGuru", rootUrl, settingsService.getAccessToken());

      if (auth) {
        disposeAndTransfer();
        return true;
      } else {
        return false;
      }
    } else {
      return false;
    }
  }

  /*============= RSPACE LOGIN ================= */
  Future<bool> loginRSpace(bool isTokenValid, String rootUrl) async {
    if (isTokenValid) {
      var auth = await notebookAPI.loadAPI(
          "RSpace", rootUrl, settingsService.getAccessToken());
      if (auth) {
        disposeAndTransfer();
        return true;
      } else {
        return false;
      }
    } else {
      return false;
    }
  }

  void disposeAndTransfer() {
    // Navigator.restorablePushNamedAndRemoveUntil(
    //   context,
    //   Routes.HOME,
    //   (Route<dynamic> route) => false, // Remove all previous routes
    // );
  }

  Future<bool> logOut() async {
    settingsService.setElnCredentials("empty", "empty", "empty");
    settingsService.unmakeAdmin();
    settingsService.setElementaToken("");
    settingsService.setElementaUsername("");
    settingsService.setElementaRefreshToken("");
    settingsService.setElementaOrganization("");
    settingsService.saveCredentials();
    settingsService.saveSettings();

    return true;
  }
}
