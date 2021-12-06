import 'dart:convert';
import 'dart:io' as dartIO;
import 'dart:io';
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



/*============================================ HOW IT WORKS //@TODO: Lirry start here ========================================*/
/* tHE EXPERIMENT API class invokes Google Services when Google is the current API. The entry point is getExperiments.
ISSUE: The sequence of async operations isn't always correct which breaks some shit*/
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

  /* */
Future<List<ExperimentModel>> getExperiments() async {
  Map<String, String> experimentRegister = {};
  List<ExperimentModel> experimentList = [];
    //@TODO: Hook API call to get 'elementa' folder, Download all xml files, arrange into a Map<String, dynamic> (FileName, XMLData), Send to XMLParserToModels
    var pageToken;
   do {
      print("[GOOGLE SERVICE] Getting page filelist");
      //Get the list of files from Google data, this is a FileList resource. We use this metadata to get the name and id of each text file that has been returned. (Query will be refined later)
      var fileList = await googleDrive?.files.list(q: "mimeType = 'text/plain'", includeItemsFromAllDrives: true, supportsAllDrives: true).then((value) => {
        print("[GOOGLE SERVICE] FileList recieved : ${value.toJson()} length: ${value.files!.length}"),
        value.files!.forEach((e) async => {
          //For each file found in the FileList, download the actual file contents by providing the id and name
        print("[GOOGLE SERVICE] MEtadata for file: ${e.toJson()} "),
        print("[GOOGLE SERVICE] Experiment JSON file is NEW. Downloading and parsing.."),
          await _downloadGoogleDriveFile(e.name!, e.id!).then((newName) => {
            //The result of the downloadGoogleDrivefile function is a STRING, with the new name of the experiment. 
          experimentList.add(ExperimentModel.fromGoogleDrive(e.id!, newName)),
          print("[GOOGLE SERVICE] EXPERIMENT ADDED. ")
         })
        }),
        pageToken = value.nextPageToken,
      }).onError((error, stackTrace) => {
        print("[GOOGLE SERVICE] Error during File List Retrieval: $error $stackTrace")
      });
   }while (pageToken != null);
   //Experiment register is currently unusued, ignore.
   print("[GOOGLE SERVICE] Experiment Register ${experimentRegister.length}");
   //@TODO: Parse ExperimentFiles by sorting as <fileName, driveID> ..????
    return await experimentList;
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
                              /*========================== not used ===============================*/
/* Matches the registery file list against current directory file names. Only reads files when it is new, 
   otherwise the filename has previously been parsed and assigned the experiment name. */
Future<List<ExperimentModel>> loadExperimentNames(Map<String, String> experimentRegister) async {
  List<ExperimentModel> experimentList = [];
  return experimentList;
}

void throwAPIError(ApiRequestError error){
  print("[GOOGLE SERVICE] [ERROR] Error during API Request ${error.message}!");
}

/* Downloads experiment file, parses the experiment-name, renames the file and returns the new filename*/
Future<String> _downloadGoogleDriveFile(String fName, String gdID) async {  
    drive.Media file;
    var directory = await getApplicationDocumentsDirectory();
    List<int> dataStore = [];
    var tempnAME = "";
    dartIO.File saveFile = dartIO.File('${directory.path}/$fName');
    String dir = "initialValue";
    Future<ExperimentModel> experimentModel;
    //Get files content
    await googleDrive?.files.get(gdID, downloadOptions: drive.DownloadOptions.fullMedia).then((value) async => {
          file = (value as drive.Media),
          print(file.stream),
          print(directory.path),
          file.stream.listen((data) {   //Recieve the content as a STREAM of binary data
            print("DataReceived: ${data.length}");  
            dataStore.insertAll(dataStore.length, data);  
          }, onDone: () async {  
            
            print("Task Done");  
            //Write the raw bytes to file.
            await saveFile.writeAsBytes(dataStore).then((v) async => {
              dir = '${directory.path}/$fName',
              print("File saved at ${saveFile.path}"),
              //Once the file has been written, we can read it, convert to JSON, and get the experiments real name. (We shouldn't assume the experiment name is the same as the file nname)
              tempnAME = (jsonDecode(saveFile.readAsStringSync())['experiment-name']),
              print("[DEBUG GOOGLE SERVICE] EXPERIMENT NAME PARSED AS $tempnAME"),
              //Once the filename has been changed, we can move forward
              await changeFileNameOnly(saveFile, tempnAME),
              print("EXPERIMENT NAME = $tempnAME"),
              //Create an experiment model, this is experimental, not actually used rn
              experimentModel = ExperimentModel.fromGoogleDrive(gdID, tempnAME) as Future<ExperimentModel>,
              print("[GOOGLE SERVICE] EXPERIMENT ADDED. ")
            });  

          }, onError: (error) {  
            print("Some Error");
            dir = "error";
        })
    }).onError((error, stackTrace) => {
        print("[GOOGLE SERVICE] [ERROR] Error during API Request ${error} ${stackTrace}!"),
        dir = "Error"
    });
    return await dir;
}  
/* RETURNS DATA STORE 
List<int> getFileObject(String fName, String gdID) async {  
    List<int> dataStore = [];
    drive.Media file = await googleDrive?.files.get(gdID, downloadOptions: drive.DownloadOptions.fullMedia) as drive.Media;
    print(file.stream);
    file.stream.listen((data) {  
        print("DataReceived: ${data.length}");  
        dataStore.insertAll(dataStore.length, data);  
    }, onDone: () async {  
      print("Task Done");  
      return dataStore;
    });
}  */
Future<dartIO.File> changeFileNameOnly(dartIO.File file, String newFileName) {
  var path = file.path;
  var lastSeparator = path.lastIndexOf(Platform.pathSeparator);
  var newPath = path.substring(0, lastSeparator + 1) + newFileName;
  return file.rename(newPath);
}

  /*
    googleDrive?.files.export(id, "text/plain", downloadOptions: drive.DownloadOptions.fullMedia).then((file) => {
        print("FILE RECIEVED:  ${file?.stream}"),
        file?.stream.listen((intList) {
          print("[GOOGLE SERVICE] Getting int List Stream..");
          dataStore.insertAll(intList.length, intList);
      }, onDone: () async {
          await dump.writeAsBytes(dataStore);
          print("[GOOGLE SERVICE] Successfully saved JSON.");
          print("[GOOGLE SERVICE] Extracting Experiment name via XMLParser...");
          experimentList.add(ExperimentModel.fromGoogleDrive(id, await xmlParser.getExperimentName(dump)));
          print("[GOOGLE SERVICE] Experiment added.");
    }, onError: (error) {  
          print("[GOOGLE SERVICE] Error during XML Download ${error.toString()}");
    })
  }).onError((error, stackTrace) => {
          print("[GOOGLE SERVICE] ERROR During EXPORT ${error} ${stackTrace}")
  });*/
}
