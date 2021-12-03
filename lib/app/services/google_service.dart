import 'dart:io' as dartIO;
import 'package:elementa/app/data/converters/XMLParser.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:elementa/app/app_api_url.dart';
import 'package:elementa/app/data/converters/XMLParser.dart';
import 'package:elementa/app/services/google_auth_client.dart';
import 'package:elementa/app/services/notification_service.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:google_sign_in/google_sign_in.dart' as signIn;
import 'package:elementa/app/data/models/experiment_model.dart';
import 'package:googleapis/drive/v3.dart';
import 'package:http/io_client.dart';
import 'package:path_provider/path_provider.dart';
class GoogleService extends GetxService {
String driveID = "1337";
NotificationService notificationService = Get.find<NotificationService>();
SettingsService settingsService = Get.find<SettingsService>();
DriveApi? googleDrive;
Drive elementaDrive = Drive(id: "1337", name: "elementa-experiments");
GoogleSignInAccount? userAccount;
XMLParser xmlParser = XMLParser();
List<drive.File> experimentFiles = [];
FilesResource? fileManager;
String experimentsPath = "/";

                        /*========================== Google Authentication ===============================*/
 Future<void> signInWithGoogle() async {

   var dir = await getApplicationDocumentsDirectory();
   experimentsPath = dir.path;
   print("[GOOGLE SERVICE] Triggering Google Sign-In..");

    signIn.GoogleSignIn _googleSignIn = signIn.GoogleSignIn.standard(scopes: <String>['email',drive.DriveApi.driveScope]);
    var googleSignIn = signIn.GoogleSignIn.standard(scopes: [drive.DriveApi.driveScope]);
    signIn.GoogleSignInAccount? account = await googleSignIn.signIn();
    if(account != null){
      print("User account $account");
      Map<String,String>? authHeaders = await account.authHeaders;
      var authenticateClient = GoogleAuthClient(authHeaders);
      googleDrive = drive.DriveApi(authenticateClient);
      print("[GOOGLE SERVICE] Switching Router to 'Google', Storing Access Token and assigning rootURL..");
      settingsService.currentSettings.accessToken = account.serverAuthCode as String;
      settingsService.setCredentials(account.serverAuthCode as String, GoogleApi.rootUrl);
      settingsService.setAPI("Google");
      settingsService.saveSettings();
      print("[GOOGLE SERVICE] Google Sign-In success! Credentials {userName: ${account.displayName} accessToken: ${settingsService.currentSettings.accessToken}");
      Get.offAndToNamed(Routes.HOME);
    } else {
      print("[GOOGLE SERVICE] User credentials not verified.");
      notificationService.notifyClientError("Login failed");
    }
  }
                                            /*========================== Google Drive Experiment Request ===============================*/

  /* Serves XML Parser (via Experiment API) with a constructed list of Experiment Models with filePath attached. Dumps XML files into 'Experiments Folder Path [$experimentsPath]' */
Future<List<ExperimentModel>> getExperiments() async {
  Map<String, String> experimentRegister = {};
    //@TODO: Hook API call to get 'elementa' folder, Download all xml files, arrange into a Map<String, dynamic> (FileName, XMLData), Send to XMLParserToModels
    var pageToken;
   do {
      print("[GOOGLE SERVICE] Getting page filelist");
      var fileList = await googleDrive?.files.list(q: "name contains 'xml'").then((value) => {
        print("[GOOGLE SERVICE] FileList recieved : ${value.toJson()} length: ${value.files!.length}"),
        value.files!.forEach((e) => {
        print("[GOOGLE SERVICE] Added file: ${e.toJson()} "),
          experimentRegister.addAll({e.name!:e.id!})
        }),
        pageToken = value.nextPageToken,
      });
   }while (pageToken != null);
   print("[GOOGLE SERVICE] Experiment Register ${experimentRegister.length}");
   //@TODO: Parse ExperimentFiles by sorting as <fileName, driveID> ..????

  return loadExperimentNames(experimentRegister);
}

/* Services Protocol API with a raw string value of the stored XML file. */
Future<String> getProtocol(String experimentID){
  return dartIO.File("$experimentsPath/experiment-$experimentID.xml").readAsString();
}

/* Verifies existence of elementa folder, creates and throws error if non-existent. */
Future<bool> doesDriveExist() async {
  bool val = false;
  googleDrive?.drives.get(driveID).then((value) => {
      val = true
  }, onError: (e) => {
        throwAPIError(e), //401 ERROR means folder exists
        googleDrive?.drives.create(elementaDrive, "elementa-create-experiments-folder").then((drive) => {
        notificationService.notifyClient("Your 'elementa-experiments' folder did not exit. Created for you.")
    })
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
    var media = googleDrive?.files.export(id, "application/vnd.google-apps.document").then((value) => {
      value?.stream.listen((intList) {
        print("[GOOGLE SERVICE] Getting int List Stream..");
        dataStore.insertAll(intList.length, intList);
      }, onDone: () async {
        await dump.writeAsBytes(dataStore);
        print("[GOOGLE SERVICE] Successfully saved XML.");
        print("[GOOGLE SERVICE] Extracting Experiment name via XMLParser...");
        experimentList.add(ExperimentModel.fromGoogleDrive(id, await xmlParser.getExperimentName(dump)));
        print("[GOOGLE SERVICE] Experiment added.");
    })
  } , 
  onError: (error) {  
     print("[GOOGLE SERVICE] Error during XML Download ${error.toString()}");
   } );
    });
  return experimentList;
}

void throwAPIError(ApiRequestError error){
  print("[GOOGLE SERVICE] [ERROR] Error during API Request ${error.message}!");
}

/*
Future<void> _downloadGoogleDriveFile(String fName, String gdID) async {  
       var client = GoogleA(await googleSignInAccount.authHeaders);  
       drive.Media file = await googleDrive.files  
           .get(gdID, downloadOptions: ga.DownloadOptions.FullMedia);  
       print(file.stream);  
       
       final directory = await getExternalStorageDirectory();  
       print(directory.path);  
       final saveFile = File('${directory.path}/${new DateTime.now().millisecondsSinceEpoch}$fName');  
       List<int> dataStore = [];  
       file.stream.listen((data) {  
         print("DataReceived: ${data.length}");  
         dataStore.insertAll(dataStore.length, data);  
       }, onDone: () {  
         print("Task Done");  
         saveFile.writeAsBytes(dataStore);  
         print("File saved at ${saveFile.path}");  
       }, onError: (error) {  
         print("Some Error");  
       });  
     }  
*/

}
