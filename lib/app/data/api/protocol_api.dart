import 'dart:convert';
import 'dart:io';

import 'package:elementa/app/app_api_url.dart';
import 'package:elementa/app/app_config.dart';
import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/converters/XMLParser.dart';
import 'package:elementa/app/data/converters/protocol_html_to_list_converter.dart';
import 'package:elementa/app/data/models/experiment_model.dart';
import 'package:elementa/app/data/models/protocol_model.dart';
import 'package:elementa/app/services/google_service.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:get/get.dart';
import 'package:googleapis/appengine/v1.dart';
import 'package:googleapis/calendar/v3.dart';
import 'package:sprintf/sprintf.dart';
/*============================================ PROTOCOL API SWITCH ROUTER ==========================================================*/
/* This router serves Experiment Controllers request to retrieve an Experiment protocol list. The active API determines where the ProtocolModel list is retrieved from.
ElabJournal ==> NetworkService => API GET 
GoogleDrive ==> GoogleService =>  */
class ProtocolApi extends GetxService {
  XMLParser xmlParser = XMLParser();

  /* Called by Experiment Controller to retrieve */
  Future<List<ProtocolModel>> getAll(ExperimentModel experimentModel) async {
   SettingsService settingsService = Get.find<SettingsService>();
   var api = await settingsService.getAPI();
    print("[PROTOCOL API] Switch Router operating on $api");
    try { 
    switch (api) {
      case "ElabJournal":
        return getProtocolsElabJournal(experimentModel.experimentID);
      case "Google":
        return getProtocolsGoogleDrive(experimentModel);
      case "RSpace":
        return getProtocolsRSpace(experimentModel.experimentID);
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
     print("[PROTOCOL API] Querying Google Services ");
    GoogleService googleService = Get.find<GoogleService>();
    List<ProtocolModel> protocols = [];
    var text;
    try { 
       text = await googleService.getProtocols(model);
    } on SocketException catch (e){
       throw e;
    } catch (e) {
      throw Exception("Generic error: $e");
    }
    var json;
    try { 
       json = jsonDecode(text);
    } on FormatException catch(_) {
      throw Exception("Your protocol was not in a valid syntax. Refer to <LINK> ");
    } catch(e) {
      throw Exception("Generic error: $e");
    }
    List<String> descriptions = json != null ? List.from(json['Protocols']) : [];
    descriptions.forEach((e) => {
      protocols.add(ProtocolModel(description: e))
    });
    print("TOTOAL PROTOCOL LENGTH ${protocols.length}");
    return protocols;
  }

  //RSPACE
  //Only documents with a 'method' field are loaded as protocols
   Future<List<ProtocolModel>> getProtocolsRSpace(experimentID) async {
    NetworkService networkService = Get.find<NetworkService>();
    print("[PROTOCOL API] Getting all RSpace protocols/methods/contents for experiment");
    List<ProtocolModel> protocols = [];
    var x = await networkService.get(sprintf(RSpaceApi.protocols, [experimentID]));
    print("[PROTOCOL API] Found Protocol in RSpace, mapping each field as Protocol Description.");
    print(x.data['fields'][2]['content'].toString().split("||"));
    // Go to "method" section in protocol, split steps by delimiter and put in to protocol steps for Elementa

    x.data['fields'][2]['content'].toString().split("||").forEach( (value) => {
      print(value),
        if(value != " "){
      protocols.add(new ProtocolModel.fromRawtext(value.replaceAll(RegExp(r'<[^>]*>|&[^;]+;'), '')))
    }}
        );
    return protocols;
  }
}
