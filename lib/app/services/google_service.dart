import 'dart:ffi';
import 'dart:io' as dartIO;
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:ascenscia/app/data/models/note_model.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/app_api_url.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/google_auth_client.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:google_sign_in/google_sign_in.dart' as signIn;
import 'package:ascenscia/app/data/models/experiment_model.dart';
import 'package:googleapis/drive/v3.dart';
import 'package:path_provider/path_provider.dart';
import 'package:excel/excel.dart';

/*============================================ HOW IT WORKS //@TODO: Lirry start here ========================================*/
/* tHE EXPERIMENT API class invokes Google Services when Google is the current API. The entry point is getExperiments.
ISSUE: The sequence of async operations isn't always correct which breaks some shit*/
class GoogleService extends GetxService {
  static const STEPNOTE_INDEX = 2;
  static const NOTES_INDEX = 3;
/*================= QUERY PARAMS ==============*/
  var queryFolderName =
      "Elementa Experiments"; //@TODO: Allow user changing of working directory
  var queryFolderID;
  var notesFolder = "Notes";
  String? notesFolderID;
  var experimentNotesFolder;
  var experimentNotesFolderID;
  var experimentsFolder = "Experiments";
  var experimentsFolderID;
  var currentExperimentFolder;
  var currentExperimentFolderID;
  File? workingDirectory;
/*===================================================*/
  String driveID = "1337";
  ElementaService elementaService = Get.find<ElementaService>();
  NotificationService notificationService = Get.find<NotificationService>();
  SettingsService settingsService = Get.find<SettingsService>();
  DriveApi? googleDrive;
  String? elementaDriveID;
  Drive elementaDrive = Drive(id: "1337", name: "elementa-experiments");
  GoogleSignInAccount? userAccount;
  List<drive.File> experimentFiles = [];
  FilesResource? fileManager;
  String experimentsPath = "/";
  var dir;
  /*========================== Google Authentication ===============================*/

  var googleSignIn =
      signIn.GoogleSignIn.standard(scopes: [drive.DriveApi.driveScope]);
  Future<void> signOut() async {
    releaseGoogle();
    await googleSignIn.signOut();
    return;
  }

  void releaseGoogle() {
    elementaDriveID = null;
    currentExperimentFolder = null;
    currentExperimentFolderID = null;
    experimentNotesFolder = null;
    experimentNotesFolderID = null;
    notesFolderID = null;
    return;
  }

  Future<bool> signInWithGoogle() async {
    dir = await getApplicationDocumentsDirectory();
    experimentsPath = dir.path;
    debugPrint("[GOOGLE SERVICE] Triggering Google Sign-In..");

    signIn.GoogleSignInAccount? account = await googleSignIn.signInSilently();
    if (account == null) {
      debugPrint("[GOOGLE SERVICE] Silent login failed, Performing Manual..");
      account = await googleSignIn.signIn();
    }
    if (account != null) {
      debugPrint("[GOOGLE SERVICE] Received defined account");
      userAccount = account;
      Map<String, String>? authHeaders = await account.authHeaders;
      var authenticateClient = GoogleAuthClient(authHeaders);
      googleDrive = drive.DriveApi(authenticateClient);
      GoogleSignInAuthentication signInAuthentication =
          await userAccount!.authentication;

      var accessToken = "none";
      if (signInAuthentication.accessToken != null) {
        accessToken = signInAuthentication.accessToken as String;
        debugPrint("[GOOGLE SERVICE] Access Token receieved: $accessToken");
      } else {
        debugPrint(
            "[GOOGLE SERVICE] Server AuthCode was null, assigning 'none'..");
        elementaService.analytics?.logEvent(
            name: "API ERROR: account.serverAuthCode",
            parameters: {
              'function': 'signInWithGoogle',
              'response': 'Server Auth Code is null'
            });
        return false;
      }

      settingsService.setCredentials("Google", accessToken, GoogleApi.rootUrl);
      notificationService.notifyClientSuccess("Google Sign-In success!");
      await setupSharedDrive();
      return true;
    } else {
      debugPrint("[GOOGLE SERVICE] Manual and Silent login failed!");
      settingsService.setAPI("empty");
      settingsService.saveSettings();
      debugPrint("[GOOGLE SERVICE] User credentials not verified.");
      notificationService.notifyClientError("Login failed");
      return false;
    }
  }
  /*========================== Google Drive Experiment Request ===============================*/

  Future<void> setupSharedDrive() async {
    DriveList? list = await googleDrive?.drives.list();
    if (list == null || list.drives == null) {
      elementaService.analytics?.logEvent(
          name: "API ERROR: google.drives.list",
          parameters: {
            'function': 'setupSharedDrive',
            'response': 'Drive list obtained was null'
          });
      throw Exception("Could not obtain a list of your drives.");
    }
    print(list.drives
        ?.fold("", (previousValue, element) => "$previousValue" + "$element"));
    try {
      list.drives?.forEach((element) {
        if (element.name == "elementa-experiments") {
          elementaDriveID = element.id;
          debugPrint("elementa drive found @ $elementaDriveID");
          throw "";
        }
      });
    } catch (e) {
      notificationService.notifyClient("Shared/Workspace Drive found!");
      return;
    }
    if (elementaDriveID == null) {
      //No shared Drive found
      notificationService.notifyClient(
          "Shared Drive could not be found, storing in root drive!");
      elementaDriveID = 'root';
      return;
    }
  }

  Future<void> setupParameters() async {
    var folderQuery = await getFileList(
        "'$elementaDriveID' in parents and mimeType='application/vnd.google-apps.folder' and trashed=false");
    if (folderQuery == null) {
      elementaService.analytics?.logEvent(
          name: "API ERROR: google.files.list",
          parameters: {
            'function': 'setupParameter',
            'response': 'Folder Query was empty'
          });
    }
    queryFolderID = folderQuery?.files![0].id;
    folderQuery?.files?.forEach((element) {
      if (element.name == experimentsFolder) {
        debugPrint("EXPERIMENTS FOLDER FOUND..");
        experimentsFolderID = element.id;
        workingDirectory = element;
      } else if (element.name == notesFolder) {
        notesFolderID = element.id;
        debugPrint("NOTES FOLDER FOUND.. $notesFolderID");
      }
    });
    if (notesFolderID == null) {
      debugPrint("NOTES FOLDER DOESNT EXIST, CREATING...");
      var x = await googleDrive?.files.create(File(
          name: "Notes",
          mimeType: "application/vnd.google-apps.folder",
          parents: [elementaDriveID!]));
      notesFolderID = x!.id;
    }
  }

  List<ExperimentModel> tempExperimentList = [];
  /* */

  Future<List<ExperimentModel>> getExperiments() async {
    List<ExperimentModel> experimentList = [];
    //@TODO: Hook API call to get 'elementa' folder, Download all xml files, arrange into a Map<String, dynamic> (FileName, XMLData), Send to XMLParserToModels
    var pageToken;
    var queryFolderName = "Experiments";
    do {
      List<ExperimentModel> temp = [];
      await setupParameters();
      //If Folder doesn't exist, create and recursively call function again.
      if (workingDirectory == null) {
        debugPrint("EXPERIMENTS DIR WAS NULL!!");
        elementaService.analytics?.logEvent(
            name: "Folder Hierarchy Error",
            parameters: {
              'function': 'getExperiments',
              'response': 'Working Directory was null'
            });
        await createParentFolder(queryFolderName);
        return getExperiments();
      } else {
        var fileList = await getFileList(
            "'${workingDirectory?.id}' in parents and not name contains '_Notes' and mimeType='application/vnd.openxmlformats-officedocument.spreadsheetml.sheet' and trashed=false");
        //var fileList = await googleDrive?.files.list(q: "'${workingDirectory.id}' in parents and not name contains '_Notes' and mimeType='text/plain' and trashed=false", includeItemsFromAllDrives: true, supportsAllDrives: true);
        if (fileList == null) {
          elementaService.analytics?.logEvent(
              name: "API ERROR: google.files.list",
              parameters: {
                'function': 'getExperiments',
                'response': 'File List was null'
              });
          throw Exception("Could not locate your experiments folder..");
        }
        fileList.files!.forEach((e) => {
              //For each file found in the FileList, download the actual file contents by providing the id and name
              temp.add(ExperimentModel.fromGoogleDrive(
                  e.id!, e.name!, workingDirectory?.name))
            });
        pageToken = fileList.nextPageToken;
        experimentList.addAll(temp);
      }
    } while (pageToken != null);
    return experimentList;
  }

  Future<bool> createParentFolder(String queryFolderName) async {
    print(
        "[GOOGLE SERVICE] Query Folder $queryFolderName not found, creating..");
    File fileMetadata = new File();
    fileMetadata.name = queryFolderName;
    fileMetadata.mimeType = "application/vnd.google-apps.folder";

    File? file = await googleDrive?.files.create(fileMetadata);
    if (file == null) {
      throw Exception(
          "Failed to create $queryFolderName"); //@TODO: Link to Error System
    }
    return true;
  }

  Future<FileList>? getFileList(String query) {
    return googleDrive?.files.list(
        q: query, includeItemsFromAllDrives: true, supportsAllDrives: true);
  }

/* Services Protocol API with a raw string value of the stored XML file. */
  Future<dartIO.File> getProtocols(ExperimentModel model) async {
    // Future<Uint8List> byt;
    Future<dartIO.File> f;
    try {
      debugPrint(
          "Getting protocol info for ${model.name} ID: ${model.studyID} ");
      var dataStore = await _downloadGoogleDriveFile(model.name, model.studyID);
      debugPrint("length of dataStore: ${dataStore.length}");
      f = writeFile(dataStore, model.name);
      //  byt = file.readAsBytes();
    } catch (e) {
      //debugPrint("ERROORRR: $e");
      // byt = Uint8List.fromList([]) as Future<Uint8List>;
      elementaService.analytics?.logEvent(
          name: "API ERROR: google.files.get",
          parameters: {'function': 'getProtocols', 'response': e.toString()});
      throw Exception("Error whilst obtaining your experiment file");
    }
    //var dataStore = await _downloadGoogleDriveFile_Excel(model.name, model.studyID);
    return f;
  }

  Future<dartIO.File> writeFile(List<int> dataStore, String fileName) async {
    if (dataStore == []) {
      throw "Attempted to write empty buffer lol";
    }
    var absPath = '${dir?.path}/${fileName}';
    print(absPath);
    dartIO.File saveFile = dartIO.File(absPath);
    if (saveFile.existsSync()) {
      debugPrint("[GOOGLE SERVICE] File exists, overwriting");
      //saveFile.deleteSync();
    }
    //saveFile.writeAsBytesSync(dataStore);
    return saveFile.writeAsBytes(dataStore);
  }

/* Verifies existence of elementa folder, creates and throws error if non-existent. 
  Future<bool> doesDriveExist() async {
    bool val = false;
    googleDrive?.drives.get(driveID).then((value) => {val = true},
        onError: (e) => {
              throwAPIError(e), //401 ERROR means folder exists
              googleDrive?.drives
                  .create(elementaDrive, "elementa-create-experiments-folder")
                  .then((drive) => {
                        notificationService.notifyClient(
                            "Your 'elementa-experiments' folder did not exit. Created for you.")
                      })
            });
    return val;
  }*/

  /*========================== not used ===============================*/
/* Matches the registery file list against current directory file names. Only reads files when it is new, 
   otherwise the filename has previously been parsed and assigned the experiment name. */
  Future<List<ExperimentModel>> loadExperimentNames(
      Map<String, String> experimentRegister) async {
    List<ExperimentModel> experimentList = [];
    return experimentList;
  }

  void throwAPIError(ApiRequestError error) {
    print(
        "[GOOGLE SERVICE] [ERROR] Error during API Request ${error.message}!");
  }

/* Downloads experiment file, parses the experiment-name, renames the file and returns the new filename */
  Future<List<int>> _downloadGoogleDriveFile(String fName, String gdID) async {
    List<int> dump = [];
    // List<int> dataStore;
    //Get files content
    try {
      drive.Media response = (await googleDrive?.files.get(gdID,
          downloadOptions: drive.DownloadOptions.fullMedia)) as drive.Media;
      print(response.stream);
      Future<void> waitStream = response.stream.listen((data) async {
        //Recieve the content as a STREAM of binary data
        debugPrint("New dump given: ${dump.length}");
        dump.insertAll(dump.length, data);
      }, onDone: () async {
        debugPrint("Data Store saved. ");
      }, onError: (error) {
        dir = "error";
        throw Exception("Failed to fill dump values");
      }).asFuture();
      await waitStream;
    } catch (e) {
      throw Exception("Failed to get waitStream for data dump");
    }
    return dump;
  }

/* Downloads experiment file, parses the experiment-name, renames the file and returns the new filename */
  Future<List<int>> _downloadGoogleDriveFile_Excel(
      String fName, String gdID) async {
    drive.Media file;
    List<int> dataStore = [];

    //Get files content

    googleDrive?.files
        .export(gdID,
            "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
            downloadOptions: drive.DownloadOptions.fullMedia)
        .then(
            (value) => {
                  file = (value as drive.Media),
                  file.stream.listen((data) {
                    //Recieve the content as a STREAM of binary data
                    dataStore.insertAll(dataStore.length, data);
                  }, onDone: () async {
                    debugPrint("Excel Data Store saved. ");
                  }, onError: (error) {
                    debugPrint("Some Error");
                    dir = "error";
                  })
                },
            onError: (error) => {throw error});
    return dataStore;
  }

  Future<dartIO.File> changeFileNameOnly(dartIO.File file, String newFileName) {
    var path = file.path;
    var lastSeparator = path.lastIndexOf(dartIO.Platform.pathSeparator);
    var newPath = path.substring(0, lastSeparator + 1) + newFileName;
    return file.rename(newPath);
  }

/* Append these notes into the column for Notes */
  Future<bool> saveNotes(List<NoteModel> notes, String experimentFileName,
      dynamic experimentID) async {
    String experimentName =
        experimentFileName.substring(0, experimentFileName.indexOf('.'));
    var absPath = '${dir?.path}/${experimentName}.xlsx';
    dartIO.File experimentFile = dartIO.File(absPath);
    //Check if a dirty copy still remains on disk, remove if so
    if (!experimentFile.existsSync()) {
      throw ("[Google Service] Tried to save notes without a valid .xlsx file!");
    }
    //Append Notes into Note column, Step-Notes overwrite relevant row numbersd
    Excel ex = Excel.decodeBytes(experimentFile.readAsBytesSync());
    Sheet sheet = ex.sheets.entries.first.value;

    for (var i = 0; i < notes.length; i++) {
      NoteModel note = notes[i];
      if (note.isImage) {
        var res = await uploadFile(
            dartIO.File(note.audioFile),
            "Image Note ${DateTime.now().toString().substring(0, 16).replaceAll("T", " ")}.jpeg",
            experimentName);
      } else if (note.isStepNote) {
        //Append description to Step-Notes
        print(
            "Adding ${note.description} to column $STEPNOTE_INDEX row ${note.stepNumber + 1}");
        ex.sheets.entries.first.value.updateCell(
            CellIndex.indexByColumnRow(
                columnIndex: STEPNOTE_INDEX, rowIndex: note.stepNumber + 1),
            note.description);
      } else {
        //Append description to Notes
        debugPrint("Adding ${note.description} as new row to ${i + 1}");
        ex.sheets.entries.first.value.updateCell(
            CellIndex.indexByColumnRow(
                columnIndex: NOTES_INDEX, rowIndex: i + 1),
            note.description);
      }
    }
    var savedBytes = ex.save(fileName: absPath);
    if (savedBytes == null) {
      debugPrint("Error during Excel Save.");
    }
    experimentFile.writeAsBytesSync(savedBytes!);
    //Close and Upload to Drive
    var res = await uploadFile(
        experimentFile,
        "Notes for ${experimentName}-${DateTime.now().toString().substring(0, 16).replaceAll("T", " ")}.xlsx",
        experimentName);
    //var res2 = await updateFile(experimentFile, experimentName + '.xlsx', experimentID);
    print(res.toString());
    return res != null ? true : false;
  }

  Future<File?> updateFile(
      dartIO.File file, String fileName, dynamic experimentID) async {
    drive.File fileToUpload = drive.File();
    fileToUpload.parents = [elementaDriveID!];
    fileToUpload.name = fileName;
    //fileToUpload.shared = true;

    googleDrive?.permissions.list(experimentID).then((val) => {
          val.permissions?.forEach((element) {
            debugPrint(" ${element.id} + ${element.type} + ${element.role}");
          })
        });
    debugPrint(
        "[Google Service] UPDATING file $fileName with ID $experimentID...");
    var response = googleDrive?.files.update(fileToUpload, experimentID,
        keepRevisionForever: true, includePermissionsForView: "published");
    return response;
  }

  dynamic uploadFile(
      dartIO.File file, String fileName, String experimentName) async {
    //Check if the notes folder exists or not
    if (experimentNotesFolderID == null) {
      var resultList = await getFileList(
          "name = '$experimentName' and '$notesFolderID' in parents and mimeType='application/vnd.google-apps.folder' and trashed=false");

      if (resultList != null &&
          resultList.files != null &&
          resultList.files?.length != 0) {
        debugPrint("Folder already exists for current experiment");
        experimentNotesFolder = resultList.files![0].name;
        experimentNotesFolderID = resultList.files![0].id;
      } else {
        debugPrint("CREATING FOLDER inside $notesFolderID..");
        //need to create
        Permission permission = Permission(
            role: "writer", type: "user", emailAddress: userAccount?.email);
        File x = File(
            parents: [notesFolderID!],
            name: experimentName,
            mimeType: "application/vnd.google-apps.folder");
        File? xF = await googleDrive?.files
            .create(x, supportsAllDrives: true, supportsTeamDrives: true);
        if (xF == null) {
          notificationService.notifyClientError(
              "Failure. Your folder structure is incorrect!");
        } else {
          debugPrint("Uploaded to DriveID: ${xF.driveId}");
          experimentNotesFolderID = xF.id;
          experimentNotesFolder = xF.name;
        }
      }
    }
    drive.File fileToUpload = drive.File();
    fileToUpload.parents = [experimentNotesFolderID!];
    fileToUpload.name = fileName;
    fileToUpload.isAppAuthorized = true;
    fileToUpload.driveId = elementaDriveID!;
    debugPrint("[Google Service] Uploading file $fileName ...");
    var response;
    try {
      response = await googleDrive?.files.create(fileToUpload,
          uploadMedia: drive.Media(file.openRead(), file.lengthSync()),
          supportsAllDrives: true,
          supportsTeamDrives: true);
    } catch (e) {
      debugPrint("ERROR DURING UPLOAD FILE \N $e");
      elementaService.analytics?.logEvent(
          name: "API ERROR: google.files.create",
          parameters: {'function': 'uploadFile', 'response': e.toString()});
    }
    // googleDrive?.permissions.create(permission, response!.id!);
    return response;
  }
  /*
    googleDrive?.files.export(id, "text/plain", downloadOptions: drive.DownloadOptions.fullMedia).then((file) => {
        debugPrint("FILE RECIEVED:  ${file?.stream}"),
        file?.stream.listen((intList) {
          debugPrint("[GOOGLE SERVICE] Getting int List Stream..");
          dataStore.insertAll(intList.length, intList);
      }, onDone: () async {
          await dump.writeAsBytes(dataStore);
          debugPrint("[GOOGLE SERVICE] Successfully saved JSON.");
          debugPrint("[GOOGLE SERVICE] Extracting Experiment name via XMLParser...");
          experimentList.add(ExperimentModel.fromGoogleDrive(id, await xmlParser.getExperimentName(dump)));
          debugPrint("[GOOGLE SERVICE] Experiment added.");
    }, onError: (error) {  
          debugPrint("[GOOGLE SERVICE] Error during XML Download ${error.toString()}");
    })
  }).onError((error, stackTrace) => {
          debugPrint("[GOOGLE SERVICE] ERROR During EXPORT ${error} ${stackTrace}")
  });*/
}
