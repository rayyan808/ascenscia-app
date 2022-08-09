import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';
import 'package:elementa/app/app_api_url.dart';
import 'package:elementa/app/data/converters/protocol_html_to_list_converter.dart';
import 'package:elementa/app/data/models/experiment_model.dart';
import 'package:elementa/app/data/models/protocol_model.dart';
import 'package:elementa/app/services/google_service.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:get/get.dart';
import 'package:sprintf/sprintf.dart';
import 'package:excel/excel.dart';
/*============================================ PROTOCOL API SWITCH ROUTER ==========================================================*/
/* This router serves Experiment Controllers request to retrieve an Experiment protocol list. The active API determines where the ProtocolModel list is retrieved from.
ElabJournal ==> NetworkService => API GET 
GoogleDrive ==> GoogleService =>  */
class ProtocolApi extends GetxService {
  /* Called by Experiment Controller to retrieve */
  Future<ProtocolModel> getAll(ExperimentModel experimentModel, [dynamic expJournalID]) async {
   SettingsService settingsService = Get.find<SettingsService>();
   var api = settingsService.getAPI();
    try { 
    switch (api) {
      case "ElabJournal":
        return getProtocolsElabJournal(experimentModel, expJournalID);
      case "Google":
        return getProtocolsGoogleDrive(experimentModel);
      case "RSpace":
        return getProtocolsRSpace(experimentModel.experimentID);
      case "LabFolder":
        return getProtocolsLabFolder(experimentModel);
      default:
        print("[PROTOCOL API] [ERROR] No valid API selected.");
        return ProtocolModel(descriptions: []);
    }
    } on SocketException catch (e){
      throw e;
    } catch (e) {
      throw e;
    }
  }
  /* //@TODO: Verify hash checksum */

  Future<ProtocolModel> getProtocolsLabFolder(ExperimentModel experimentModel) async {
    NetworkService networkService = Get.find<NetworkService>();
        List<ProtocolModel> protocols = [];
    var experimentID = experimentModel.studyID;
    var entryTitle = experimentModel.labFolderMap[experimentID];
    //To obtain protocol data, refer to entryID stored inside the relevant experimentModel
    print("[PROTOCOL API] Parsing experiment model $experimentID for $entryTitle");
    String id = "";
    //GET THE ENTRY USING TITLE
    var response =
    await networkService.get(sprintf(LabFolderApi.protocols, [entryTitle])); //Get a specific protocol 
        // LOOK ELEMENTA ENTRY
        List<dynamic> listOfProtocol = response.data;
        Map<String, dynamic> protocolData = listOfProtocol[0];
        List<dynamic> elementList = protocolData['elements'];
        elementList.forEach((value) => {
            if(value['type'] == "TABLE"){
              id = value['id']
            }
        });
        var response2 =
        await networkService.get(sprintf(LabFolderApi.table, [id]));
        var dump = response2.data['content']['sheets']['Sheet1']['data']['dataTable'];
        Map<String, dynamic> dump2 = dump;
        var dataTable = dump2;
        Map<String, dynamic> x; 
        Map<String, dynamic> y; 
        List<String> steps = [];
        dataTable.forEach((key, value) => {
            //Each value is in turn a Mapping
            x = value,
            y = x.entries.first.value,
            steps.add(y.entries.first.value)
        });
        
    return new ProtocolModel(descriptions: steps);
  }

  Future<ProtocolModel> getProtocolsElabJournal(ExperimentModel experimentModel, [dynamic expJournalID]) async {

    NetworkService networkService = Get.find<NetworkService>();
    print("[PROTOCOL API] Getting all protocols for experiment ${experimentModel.experimentID}");
    //Reset the experiment models protocols
    experimentModel.protocols = [];
    var response = await networkService.get(sprintf(AppApiUrl.sections, [experimentModel.experimentID]));
    var sections = response.data["data"] as List;
    var protocolSections = sections.where((element) => element['sectionType'] == "PROCEDURE");
    protocolSections.forEach((element) async {
      var expJournalID = element["expJournalID"];
      var response = await networkService.get(sprintf(AppApiUrl.sectionContent, [expJournalID]));
      if (response.data["contents"] != null) {
        List<String> steps  = await ProtcolHtmlToListConverter.convert(response.data["contents"]);
        ProtocolModel y = ProtocolModel(descriptions: steps);
        y.name = element['sectionHeader'];
        y.expJournalID = element['expJournalID'].toString();
        experimentModel.addProtocol(y);
      }
    });
    return new ProtocolModel(descriptions: []);
  }
  /* Called by Experiment Controller when Google Drive API is active. 
  Input: Experiment tag name
  Process: Retrieve Protocol list from XML Parser */
  Future<ProtocolModel> getProtocolsGoogleDrive(ExperimentModel model) async {
    GoogleService googleService = Get.find<GoogleService>();
    List<String> steps = [];
    List<int> excelBytes;
    Future<File> file;
    try { 
       file = googleService.getProtocols(model);
    } on SocketException catch (e){
       throw e;
    } catch (e) {
      throw Exception("Generic error: $e");
    }
    try { 
       Excel decoded = Excel.decodeBytes((await file).readAsBytesSync()); //@TODO: Change to excel
       Sheet experimentSheet = decoded.sheets.entries.first.value;
       print(experimentSheet.toString());
        /// Iterating and changing values to desired type
        for (int i = 1; i < experimentSheet.maxRows; i++) {
            var currRow = experimentSheet.row(i);
            if(currRow[0] == null) { throw FormatException("Invalid value at row($i)"); }
            steps.add(currRow[0]?.value);
       }
    } on FormatException catch(f) {
      throw Exception("Your protocol was not in a valid syntax. <{$f}>");
    } catch(e) {
      throw Exception("Generic error: $e");
    }
    return new ProtocolModel(descriptions: steps);
  }

  //RSPACE
  //Only documents with a 'method' field are loaded as protocols
   Future<ProtocolModel> getProtocolsRSpace(experimentID) async {
    NetworkService networkService = Get.find<NetworkService>();
    List<String> steps = [];
    var x = await networkService.get(sprintf(RSpaceApi.protocols, [experimentID]));
    // Go to "method" section in protocol, split steps by delimiter and put in to protocol steps for Elementa
    x.data['fields'][2]['content'].toString().split("||").forEach( (value) => {
        if(value != " "){
      steps.add(value.replaceAll(RegExp(r'<[^>]*>|&[^;]+;'), ''))
    }}
        );
    return new ProtocolModel(descriptions: steps);
  }
}
