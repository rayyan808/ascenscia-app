import 'dart:io' as dartIO;

import 'package:elementa/app/app_api_url.dart';
import 'package:elementa/app/data/converters/XMLParser.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:elementa/app/services/notification_service.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:googleapis/drive/v3.dart';
import 'package:elementa/app/data/models/experiment_model.dart';
import 'package:path_provider/path_provider.dart';
class GoogleService extends GetxService {

NotificationService notificationService = Get.find<NotificationService>();
GoogleSignIn _googleSignIn = GoogleSignIn(clientId: '800223213229-qtpp6t5gbr5poidhv8iud90330i0e608.apps.googleusercontent.com', scopes: <String>[DriveApi.driveFileScope],);
NetworkService networkService = Get.find<NetworkService>(); 
SettingsService settingsService = Get.find();
DriveApi? googleDrive;
Drive elementaDrive = Drive(id: "1337", name: "elementa-experiments");
GoogleSignInAccount? userAccount;
XMLParser xmlParser = XMLParser();
FilesResource? fileManager;
String experimentsPath = "/";

                        /*========================== Google Authentication ===============================*/
 Future<bool> signInWithGoogle() async {

   var dir = await getApplicationDocumentsDirectory();
   experimentsPath = dir.path;
   bool result = false;
   print("[GOOGLE SERVICE] Triggering Google Sign-In..");
    GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
    _googleSignIn.onCurrentUserChanged.listen((GoogleSignInAccount? account) async {
      print("[GOOGLE SERVICE] Current User changed..Attempting login!");
        userAccount = account;
        if(account != null){
          var httpClient = (await _googleSignIn.authenticatedClient())!;
          googleDrive = DriveApi(httpClient);
          print("[GOOGLE SERVICE] Authenticating client..");
          GoogleSignInAuthentication googleAuth = await account.authentication;
          if(googleAuth.accessToken != null){
            print("[GOOGLE SERVICE] Switching Router to 'Google', Storing Access Token and assigning rootURL..");
            settingsService.currentSettings.accessToken = googleAuth.accessToken as String;
            settingsService.setCredentials(googleAuth.accessToken as String, GoogleApi.rootUrl);
            settingsService.setAPI("Google");
            settingsService.saveSettings();
            print("[GOOGLE SERVICE] Google Sign-In success! Credentials {userName: ${googleUser?.displayName} accessToken: ${googleAuth.accessToken}");
            result = true;
          } else {
            print("[GOOGLE SERVICE] [ERROR] Google Sign-In FAILURE, credentials {userName: ${googleUser?.displayName} accessToken: ${googleAuth.accessToken}");
            result =  false;
          }
        }
     });
     return result;
  }
                                            /*========================== Google Drive Experiment Request ===============================*/

  /* Serves XML Parser (via Experiment API) with a constructed list of Experiment Models with filePath attached. Dumps XML files into 'Experiments Folder Path [$experimentsPath]' */
Future<List<ExperimentModel>> getExperiments() async {
  Map<String, String> experimentRegister = {};
    //@TODO: Hook API call to get 'elementa' folder, Download all xml files, arrange into a Map<String, dynamic> (FileName, XMLData), Send to XMLParserToModels
  if(await doesDriveExist()){
      googleDrive?.files.list(driveId: "1337", orderBy: 'recency').then((v) => { v.files?.map((e) => experimentRegister.addIf(e.fileExtension?.contains('xml'), e.originalFilename!, e.id!))} , onError: (e) => throwAPIError(e));
  } else {
    return [];
  }
  return loadExperimentNames(experimentRegister);
}

/* Services Protocol API with a raw string value of the stored XML file. */
Future<String> getProtocol(String experimentID){
  return dartIO.File("$experimentsPath/experiment-$experimentID.xml").readAsString();
}

/* Verifies existence of elementa folder, creates and throws error if non-existent. */
Future<bool> doesDriveExist() async {
  bool val = false;
  googleDrive?.drives.create(elementaDrive, "elementa-create-experiments-folder").then((drive) => {
      notificationService.notifyClient("Your 'elementa-experiments' folder is empty.")
    },onError: (e) => {
      if(e is ApiRequestError){
        throwAPIError(e), //401 ERROR means folder exists
        val = true,
        print("[GOOGLE SERVICE] Reading experiments from Google Drive.."),
        notificationService.notifyClient("Reading experiments from Google Drive...")
      }
    }
  );
  return val;
}
                              /*========================== SYNC ELEMENTA WITH GOOGLE ===============================*/
/* Matches the registery file list against current directory file names. Only reads files when it is new, 
   otherwise the filename has previously been parsed and assigned the experiment name. */
Future<List<ExperimentModel>> loadExperimentNames(Map<String, String> experimentRegister) async {
    List<ExperimentModel> experimentList = [];

    experimentRegister.forEach((originalFilename, id) { 
    List<int> dataStore = [];
    String filename = "$experimentsPath/$originalFilename.xml";
    if(dartIO.File(filename).existsSync()){ 
      print("[GOOGLE SERVICE] Experiment XML file already exists on system. Skipping name assingment.");
      experimentList.add(ExperimentModel.fromGoogleDrive(id, experimentsPath));
    }

    dartIO.File dump = dartIO.File(filename);
    print("[GOOGLE SERVICE] Writing experiment $filename to XML file...");

    var response = googleDrive?.files.get(id, downloadOptions: DownloadOptions.fullMedia) as Media;
    response.stream.listen((data) {
      dataStore.insertAll(dataStore.length, data);
    }, onDone: () async {
        await dump.writeAsBytes(dataStore);
        print("[GOOGLE SERVICE] Successfully saved XML.");
        print("[GOOGLE SERVICE] Extracting Experiment name via XMLParser...");
        experimentList.add(ExperimentModel.fromGoogleDrive(id, await xmlParser.getExperimentName(dump)));
        print("[GOOGLE SERVICE] Experiment added.");
    } );
  });
  return experimentList;
}

void throwAPIError(ApiRequestError error){
  print("[GOOGLE SERVICE] [ERROR] Error during API Request ${error.message}!");
}


}