import 'dart:convert';
import 'dart:io';

import 'package:elementa/app/app_api_url.dart';
import 'package:elementa/app/app_config.dart';
import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/data/converters/XMLParser.dart';
import 'package:elementa/app/data/converters/protocol_html_to_list_converter.dart';
import 'package:elementa/app/data/models/experiment_model.dart';
import 'package:elementa/app/data/models/protocol_model.dart';
import 'package:elementa/app/data/models/sample_model.dart';
import 'package:elementa/app/services/google_service.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:excel/excel.dart';
import 'package:get/get.dart';
import 'package:googleapis/appengine/v1.dart';
import 'package:googleapis/calendar/v3.dart';
import 'package:sprintf/sprintf.dart';
/*============================================ PROTOCOL API SWITCH ROUTER ==========================================================*/
/* This router serves Experiment Controllers request to retrieve an Experiment protocol list. The active API determines where the ProtocolModel list is retrieved from.
ElabJournal ==> NetworkService => API GET
GoogleDrive ==> GoogleService =>  */
class SamplesApi extends GetxService {
  XMLParser xmlParser = XMLParser();

  /* Called by Experiment Controller to retrieve */
  Future<List<SampleModel>> getAll(ExperimentModel experimentModel) async {
    SettingsService settingsService = Get.find<SettingsService>();
    var api = await settingsService.getAPI();
    try {
      switch (api) {
        case "ElabJournal":
          return getSamplesElabJournal(experimentModel.experimentID);
        case "Google":
          return getSamplesGoogleDrive(experimentModel);
        default:
          print("[SAMPLES API] [ERROR] No valid API selected.");
          return [];
      }
    } on SocketException catch (e){
      throw e;
    } on FormatException catch (e) {
      throw e;
    } catch (e){
      throw e;
    }
  }


  Future<List<SampleModel>> getSamplesElabJournal(experimentID) async {

    NetworkService networkService = Get.find<NetworkService>();
    var response =
    await networkService.get(sprintf(AppApiUrl.sections, [experimentID]));

    var sections = response.data["data"] as List;
    var section = sections.firstWhere(
            (element) => element["sectionType"] == "SAMPLESIN",
        orElse: () => null);
    if (section == null) return [];
    var expJournalID = section["expJournalID"];
    response = await networkService
        .get(sprintf(AppApiUrl.samples, [expJournalID]));
    List<SampleModel> samples = [];
    if (response.data != null) {
      response.data['data'].forEach((sample) async {
          //USE BARCODE TO GENERATE MODEL
          var sampleResponse = await networkService
              .get(sprintf(AppApiUrl.samplesFromBarcodes, [sample['barcode']]));
          SampleModel sampleModel = SampleModel.fromJson(sampleResponse.data['data'][0]);
          samples.add(sampleModel);
        });
      return samples;
    }
    print('No samples found for this experiment!');
    return [];
  }


  Future<List<SampleModel>> getSamplesGoogleDrive(ExperimentModel model) async {
    GoogleService googleService = Get.find<GoogleService>();
    List<SampleModel> materials = [];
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
        if(currRow.isEmpty) throw Exception("Your spreadsheet contains empty row values.");
        currRow.forEach((element) { if(element == null) { throw FormatException("Invalid syntax"); }});
        print("Current Row: $currRow \n Current Cell: ${currRow[1]?.value}");
        if(currRow[0] == null) { throw FormatException("Invalid value at row($i)"); }
        if(currRow[1]?.value != "-"){
          materials.add(new SampleModel(name: currRow[1]?.value));
        }
      }
    } on FormatException catch(f) {
      throw FormatException("Your protocol was not in a valid syntax.");
    } catch(e) {
      throw Exception("$e");
    }
    return materials;
  }

}
