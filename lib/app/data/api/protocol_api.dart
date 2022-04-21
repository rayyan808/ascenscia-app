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
  Future<List<ProtocolModel>> getAll(ExperimentModel experimentModel) async {
   SettingsService settingsService = Get.find<SettingsService>();
   var api = await settingsService.getAPI();
    try { 
    switch (api) {
      case "ElabJournal":
        return getProtocolsElabJournal(experimentModel.experimentID);
      case "Google":
        return getProtocolsGoogleDrive(experimentModel);
      case "RSpace":
        return getProtocolsRSpace(experimentModel.experimentID);
      case "LabFolder":
        return getProtocolsLabFolder(experimentModel);
      default:
        print("[PROTOCOL API] [ERROR] No valid API selected.");
        return [];
    }
    } on SocketException catch (e){
      throw e;
    } catch (e) {
      throw e;
    }
  }
  /* //@TODO: Verify hash checksum */

  Future<List<ProtocolModel>> getProtocolsLabFolder(ExperimentModel experimentModel) async {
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
    print('The actual protocol data: ${response.data}'); //@TODO: Highly inefficient, you can store all entries in the first pull.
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
        print("Table found! The data is:${response2.data}");
        var dump = response2.data['content']['sheets']['Sheet1']['data']['dataTable'];
        Map<String, dynamic> dump2 = dump;
        var dataTable = dump2;
        Map<String, dynamic> x; 
        Map<String, dynamic> y; 
        dataTable.forEach((key, value) => {
            //Each value is in turn a Mapping
            x = value,
            y = x.entries.first.value,
            print("The direct value key: ${y.entries.first.value}"),
            protocols.add(new ProtocolModel.fromRawtext(y.entries.first.value))
        });
    
    return protocols.sublist(1);
  }

  Future<List<ProtocolModel>> getProtocolsElabJournal(experimentID) async {

    NetworkService networkService = Get.find<NetworkService>();
    print("[PROTOCOL API] Getting all protocols for experiment $experimentID");
     
    var response =
        await networkService.get(sprintf(AppApiUrl.sections, [experimentID]));

    var sections = response.data["data"] as List;
    var section = sections.firstWhere(
        (element) => element["sectionType"] == "PROCEDURE",
        orElse: () => null);
    if (section == null) return [];
    var expJournalID = section["expJournalID"];
    response = await networkService
        .get(sprintf(AppApiUrl.sectionContent, [expJournalID]));
    if (response.data["contents"] != null) {
      List<ProtocolModel> protocols =
          ProtcolHtmlToListConverter.convert(response.data["contents"]);
      return protocols;
    }
    return [];
  }
  /* Called by Experiment Controller when Google Drive API is active. 
  Input: Experiment tag name
  Process: Retrieve Protocol list from XML Parser */
  Future<List<ProtocolModel>> getProtocolsGoogleDrive(ExperimentModel model) async {
    GoogleService googleService = Get.find<GoogleService>();
    List<ProtocolModel> protocols = [];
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
       print("DECODED EXCEL FILE [${decoded.sheets.entries.first}]");
       Sheet experimentSheet = decoded.sheets.entries.first.value;
       print("Valid user columns: ${experimentSheet.maxCols}");
       print("Valid user rows: ${experimentSheet.maxRows}");
       print(experimentSheet.toString());
        /// Iterating and changing values to desired type
        for (int i = 1; i < experimentSheet.maxRows; i++) {
            var currRow = experimentSheet.row(i);
            print("Current Row: $currRow \n Current Cell: ${currRow[0]}");
            if(currRow[0] == null) { throw FormatException("Invalid value at row($i)"); }
            protocols.add(ProtocolModel.fromRawtext(currRow[0]?.value));
       }
    } on FormatException catch(f) {
      throw Exception("Your protocol was not in a valid syntax. <{$f}>");
    } catch(e) {
      throw Exception("Generic error: $e");
    }
    return protocols;
  }

  //RSPACE
  //Only documents with a 'method' field are loaded as protocols
   Future<List<ProtocolModel>> getProtocolsRSpace(experimentID) async {
    NetworkService networkService = Get.find<NetworkService>();
    List<ProtocolModel> protocols = [];
    var x = await networkService.get(sprintf(RSpaceApi.protocols, [experimentID]));
    // Go to "method" section in protocol, split steps by delimiter and put in to protocol steps for Elementa
    x.data['fields'][2]['content'].toString().split("||").forEach( (value) => {
        if(value != " "){
      protocols.add(new ProtocolModel.fromRawtext(value.replaceAll(RegExp(r'<[^>]*>|&[^;]+;'), '')))
    }}
        );
    return protocols;
  }
}
