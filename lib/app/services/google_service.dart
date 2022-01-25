import 'dart:convert';
import 'dart:io' as dartIO;
import 'dart:io';
import 'package:elementa/app/data/converters/XMLParser.dart';
import 'package:elementa/app/data/models/note_model.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:elementa/app/app_api_url.dart';
import 'package:elementa/app/data/converters/XMLParser.dart';
import 'package:elementa/app/services/google_auth_client.dart';
import 'package:elementa/app/services/notification_service.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:get/get.dart';
import 'package:googleapis/analytics/v3.dart';
import 'package:googleapis/androidmanagement/v1.dart';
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
var dir;
                        /*========================== Google Authentication ===============================*/
 Future<void> signInWithGoogle() async {

    dir = await getApplicationDocumentsDirectory();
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
      var accessToken = "none";
      if(account.serverAuthCode != null) { accessToken = account.serverAuthCode as String; } else { print("[GOOGLE SERVICE] Server AuthCode was null, assigning 'none'.."); }
      settingsService.setCredentials(accessToken, GoogleApi.rootUrl);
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

  
  List<ExperimentModel> tempExperimentList = [];
  /* */


Future<List<ExperimentModel>> getExperiments() async {
  List<ExperimentModel> experimentList = [];
    //@TODO: Hook API call to get 'elementa' folder, Download all xml files, arrange into a Map<String, dynamic> (FileName, XMLData), Send to XMLParserToModels
  var pageToken; var queryFolderName = "Elementa Experiments";
   do {
     List<ExperimentModel> temp = [];
      print("[GOOGLE SERVICE] Getting page filelist");
      var folderQuery = await getFileList("mimeType='application/vnd.google-apps.folder' and name='$queryFolderName' and trashed=false");
      File? workingDirectory = folderQuery?.files![0];
      //If Folder doesn't exist, create and recursively call function again.
      if(workingDirectory == null){
        await createParentFolder(queryFolderName);
        return getExperiments();
      } else {
        var fileList = await getFileList("'${workingDirectory.id}' in parents and not name contains '_Notes' and mimeType='text/plain' and trashed=false");
        //var fileList = await googleDrive?.files.list(q: "'${workingDirectory.id}' in parents and not name contains '_Notes' and mimeType='text/plain' and trashed=false", includeItemsFromAllDrives: true, supportsAllDrives: true); 
        print("[GOOGLE SERVICE] FileList recieved : ${fileList?.toJson()} length: ${fileList?.files!.length}");
        fileList?.files!.forEach((e) =>  { //For each file found in the FileList, download the actual file contents by providing the id and name
          print("[GOOGLE SERVICE] MEtadata for file: ${e.toJson()} "),
          print("splitting ${e.name!} into: ${e.name!.split(".")} }"),
          temp.add(ExperimentModel.fromGoogleDrive(e.id!, e.name!, workingDirectory.name))
        });
        pageToken = fileList?.nextPageToken;
        experimentList.addAll(temp);
      }
   } while (pageToken != null);
    return experimentList;
} 
Future<bool> createParentFolder(String queryFolderName) async {
        print("[GOOGLE SERVICE] Query Folder $queryFolderName not found, creating..");
        File fileMetadata = new File();
        fileMetadata.name = queryFolderName;
        fileMetadata.mimeType = "application/vnd.google-apps.folder";
        
        File? file = await googleDrive?.files.create(fileMetadata);
        if(file == null){
          throw Exception("Failed to create $queryFolderName"); //@TODO: Link to Error System
        }
        return true;
}
Future<FileList>? getFileList(String query){
  return googleDrive?.files.list(q: query, includeItemsFromAllDrives: true, supportsAllDrives: true);
}
/* Services Protocol API with a raw string value of the stored XML file. */
Future<String> getProtocols(ExperimentModel model) async {
   
  var dataStore = await  _downloadGoogleDriveFile(model.name, model.studyID);
  var file = writeFile(dataStore, model.name);
  var str = file.readAsString();
  return str;
}
dartIO.File writeFile(List<int> dataStore, String fileName)
{
   var absPath = '${dir?.path}/${fileName}';
  dartIO.File saveFile = dartIO.File(absPath);
    if(saveFile.existsSync()){ 
      print("[GOOGLE SERVICE] [DOWNLOAD] FILE ALREADY EXISTS..DELETING FOR RE-DOWNLOAD");
      saveFile.deleteSync();
    }print("[GOOGLE SERVICE] Writing bytes to file []..");
    saveFile.writeAsBytesSync(dataStore);
    print("[GOOGLE SERVICE] Reading file as string..");
    return saveFile;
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

/* Downloads experiment file, parses the experiment-name, renames the file and returns the new filename */
Future<List<int>> _downloadGoogleDriveFile(String fName, String gdID) async {  
    drive.Media file;
    List<int> dataStore = [];

    //Get files content
    await googleDrive?.files.get(gdID, downloadOptions: drive.DownloadOptions.fullMedia).then((value) async => {
          file = (value as drive.Media),
          
          print(file.stream),
          file.stream.listen((data) {   //Recieve the content as a STREAM of binary data
            print("DataReceived: ${data.length}");  
            dataStore.insertAll(dataStore.length, data);  
          }, onDone: () async {  
            print("Data Store saved. ");  
          }, onError: (error) {  
            print("Some Error");
            dir = "error";
        })
    }).onError((error, stackTrace) => {
        print("[GOOGLE SERVICE] [ERROR] Error during API Request ${error} ${stackTrace}!"),
        dir = "Error"
    });
    return dataStore;
     
}  
Future<dartIO.File> changeFileNameOnly(dartIO.File file, String newFileName) {
  var path = file.path;
  var lastSeparator = path.lastIndexOf(Platform.pathSeparator);
  var newPath = path.substring(0, lastSeparator + 1) + newFileName;
  return file.rename(newPath);
}
Future<bool> saveNotes(List<NoteModel> notes, String experimentFileName) async {
  String experimentName = experimentFileName.substring(0, experimentFileName.indexOf('.'));
  print("[Google Service] Saving notes to filename: ${experimentName}_Notes_${DateTime.now().day}-${DateTime.now().month}-${DateTime.now().hour}-${DateTime.now().minute}.txt");
     var absPath = '${dir?.path}/${experimentName}';
      dartIO.File experiment_NotesFile = dartIO.File(absPath);
  //Check if a dirty copy still remains on disk, remove if so
  if(experiment_NotesFile.existsSync()){
    print("[Google Service] Notes file for this experiment already exists. Deleting..");
    experiment_NotesFile.deleteSync();
  }
  //Search for file on google drive
  var fileList = await googleDrive?.files.list(q: "name contains '${experimentName}_Notes}'", includeItemsFromAllDrives: true, supportsAllDrives: true);
  print("[GOOGLE SERVICE] FileList recieved : ${fileList?.toJson()} length: ${fileList?.files!.length}");
  var len = fileList?.files?.length;
  if(len != null && len > 0) {
    //Download from Google Drive
    var id = fileList?.files?[0].id!;
    await _downloadGoogleDriveFile("${experimentName}_Notes", id!);
    print("[GOOGLE SERVICE] Downloading file ");
  }
  //Append raw notes at the end of the file
  String rawString = "";
  notes.forEach((note) {
    rawString += "Note: ${note.description} \n";
    if(note.isStepNote){
      rawString += "Associated Step Number: ${note.stepNumber} \n";
    }
  });
  print("Writing to file: $rawString");
  experiment_NotesFile.writeAsStringSync(rawString, mode: FileMode.append);
  //Close and Upload to Drive
  await uploadFile(experiment_NotesFile, "${experimentName}_Notes.txt");

  return true;
}
dynamic uploadFile(dartIO.File file, String fileName) async {  
   drive.File fileToUpload = drive.File();  
   //fileToUpload.parents = ["appDataFolder"];  //@TODO: We should put everything into our elementa appdataFolder
   fileToUpload.name = fileName;  
   print("[Google Service] Uploading file $fileName ...");
   var response = await googleDrive?.files.create(  
     fileToUpload,  
     uploadMedia: drive.Media(file.openRead(), file.lengthSync()),  
   );  
   print(response);  
   return response;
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
