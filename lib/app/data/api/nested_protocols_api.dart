import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';
import 'package:elementa/app/app_api_url.dart';
import 'package:elementa/app/data/converters/protocol_html_to_list_converter.dart';
import 'package:elementa/app/data/models/experiment_model.dart';
import 'package:elementa/app/data/models/nested_protocols_model.dart';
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
class NestedProtocolsApi extends GetxService {
  /* Called by Experiment Controller to retrieve */
  Future<List<NestedProtocolsModel>> getAll(ExperimentModel experimentModel) async {
   SettingsService settingsService = Get.find<SettingsService>();
   var api = await settingsService.getAPI();
    try { 
    switch (api) {
      case "ElabJournal":
        return getNestedProtocolsElabJournal(experimentModel.experimentID);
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

  Future<List<NestedProtocolsModel>> getNestedProtocolsElabJournal(experimentID) async {
    NetworkService networkService = Get.find<NetworkService>();
    print("[PROTOCOL API] Getting all protocols for experiment $experimentID");
    List<NestedProtocolsModel> nestedProtocols = [];
    var response =
    await networkService.get(sprintf(AppApiUrl.sections, [experimentID]));
    print(response);
    var sections = response.data["data"] as List;
    var protocolSections = sections.where((element) => element['sectionType'] == "PROCEDURE");
    print('protocol sections are: ' + protocolSections.length.toString());
    protocolSections.forEach((element) {
      print(element['sectionHeader']);
      var expJournalID = element["expJournalID"];
      print('expJournalID of element: '+ expJournalID.toString());
      nestedProtocols.add(NestedProtocolsModel(name: element['sectionHeader'], expJournalID: element['expJournalID'].toString()));
    });
    print(nestedProtocols);
    return nestedProtocols;
  }
}
