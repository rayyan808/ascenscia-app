import 'dart:io';
import 'package:elementa/app/app_api_url.dart';
import 'package:elementa/app/data/converters/protocol_html_to_list_converter.dart';
import 'package:elementa/app/data/models/experiment_model.dart';
import 'package:elementa/app/data/models/protocol_model.dart';
import 'package:elementa/app/services/google_service.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:get/get.dart';
import 'package:html/parser.dart';
import 'package:sprintf/sprintf.dart';
import 'package:excel/excel.dart';
/*============================================ PROTOCOL API SWITCH ROUTER ==========================================================*/
/* This router serves Experiment Controllers request to retrieve an Experiment protocol list. The active API determines where the ProtocolModel list is retrieved from.
ElabJournal ==> NetworkService => API GET 
GoogleDrive ==> GoogleService =>  */
class ProtocolApi extends GetxService {
  /* Called by Experiment Controller to retrieve */
  Future<void> getAll(ExperimentModel experimentModel) async {
   SettingsService settingsService = Get.find<SettingsService>();
   var api = settingsService.getAPI();
    try { 
    switch (api) {
      case "ElabJournal":
         await getProtocolsElabJournal(experimentModel);
         break;
      case "Google":
         await getProtocolsGoogleDrive(experimentModel);
         break;
      case "RSpace":
         await getProtocolsRSpace(experimentModel);
         break;
      case "LabFolder":
        await getProtocolsLabFolder(experimentModel);
        break;
      default:
        print("[PROTOCOL API] [ERROR] No valid API selected.");
        throw "NO API";
    }
    } on SocketException catch (e){
      throw e;
    } catch (e) {
      throw e;
    }
    return;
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

  Future<void> getProtocolsElabJournal(ExperimentModel experimentModel) async {

    NetworkService networkService = Get.find<NetworkService>();
    print("[PROTOCOL API] Getting all protocols for experiment ${experimentModel.experimentID}");
    //Reset the experiment models protocols
    experimentModel.protocols = [];
    var response = await networkService.get(sprintf(AppApiUrl.sections, [experimentModel.experimentID]));
    var sections = response.data["data"] as List;
    var protocolSections = sections.where((element) => element['sectionType'] == "PROCEDURE");
    var listedProcs = protocolSections.toList();
    for(int i=0; i< protocolSections.length; i++){
      var element = listedProcs[i];
      var expJournalID = element["expJournalID"];
      var response = await networkService.get(sprintf(AppApiUrl.sectionContent, [expJournalID]));
      if (response.data["contents"] != null) {
        print("PARSING PROTOCOL");
        List<String> steps  = await convert(response.data["contents"]);
        ProtocolModel y = ProtocolModel(descriptions: steps);
        y.name = element['sectionHeader'];
        y.expJournalID = element['expJournalID'].toString();
        print('adding protocol');
        experimentModel.addProtocol(y);
      }
    }
    print("RETURNING HERE");
    return;
  }
  /* Called by Experiment Controller when Google Drive API is active. 
  Input: Experiment tag name
  Process: Retrieve Protocol list from XML Parser */
  Future<void> getProtocolsGoogleDrive(ExperimentModel model) async {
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
    model.addProtocol(new ProtocolModel(descriptions: steps));
    return;
  }

  //RSPACE
  //Only documents with the Elementa Template are loaded as protocols
   Future<void> getProtocolsRSpace(ExperimentModel experimentModel) async {
    dynamic experimentID = experimentModel.experimentID;
    NetworkService networkService = Get.find<NetworkService>();
    List<String> steps = [];
    List<String> htmlSteps = [];
    var x = await networkService.get(sprintf(RSpaceApi.protocols, [experimentID]));
    // Find the right fields that contain the 'protocol step' title, and convert them in to protocol steps
    // print('data from this experiment: ' + x.data.toString());
    var sections = x.data['fields'];
    // print('fields are: ' + sections.toString());
    var protocolSections = sections.where((element) => element['name'].toString().contains('Protocol Step'));
    print('protocol sections are: ' + protocolSections.toString());
    var listedProcs = protocolSections.toList();
    // Convert the protocol steps, add to list of protocol steps. Additionally, add the raw html steps to another list to use as stepnotes
    for(int i=0; i< protocolSections.length; i++) {
      var element = listedProcs[i];
      // Add clean step to list
      var step = element['content'].replaceAll("&amp;", "&").replaceAll(RegExp(r'<[^>]*>|&[^;]+;'), '');
      steps.add(step);
    }
    //print(steps);
    print(htmlSteps);
    experimentModel.addProtocol(new ProtocolModel(descriptions: steps));
    return;
  }


  Future<List<String>> convert(contents) async {
    print('contents: '+ contents);
    var document = parse(contents);
    var steps = document.getElementsByClassName("step");
    print(steps);
    List<String> protocols = [];
    steps.forEach((element) {
       // IF THE STEP IS AN ATTACHMENT, IT DOES NOT HAVE A STEP TITLE
        var checkIfNotAttachement = element.getElementsByClassName(
            'stepTitle'
        ).length > 0;
        if(checkIfNotAttachement == true){
          var string = element.getElementsByClassName("stepTitle")[0].innerHtml;
          var stepName = element.getElementsByClassName("stepName")[0].innerHtml;
          if(stepName.toString().contains('Step')){
            print('stepname' + stepName.toString());
            print(string);
            string +=
                " " + element.getElementsByClassName("stepContents")[0].innerHtml;
            string = string.replaceAll(RegExp("\<(.*?)\>"), "");
            string = string.replaceAll("\n", "");
            string = string.replaceAll("&nbsp;", " ");
            string = string.replaceAll("&amp;", "&");
            string = string.replaceAll("&gt;", ">");
            string = string.replaceAll("&lt;", "<");
            protocols.add(string);
          }
        }
      });
    return protocols;   
  }
}
