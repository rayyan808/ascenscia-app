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
    print("[SAMPLES API] Switch Router operating on $api");
    try {
      switch (api) {
        case "ElabJournal":
          return getSamplesElabJournal(experimentModel.experimentID);
        default:
          print("[SAMPLES API] [ERROR] No valid API selected.");
          return [];
      }
    } on SocketException catch (e){
      throw e;
    } catch (e) {
      throw e;
    }
  }


  Future<List<SampleModel>> getSamplesElabJournal(experimentID) async {

    NetworkService networkService = Get.find<NetworkService>();
    print("[SAMPLES API] Getting all samples for experiment $experimentID");

    var response =
    await networkService.get(sprintf(AppApiUrl.sections, [experimentID]));

    var sections = response.data["data"] as List;
    print('the sections are ${sections}');
    var section = sections.firstWhere(
            (element) => element["sectionType"] == "SAMPLESIN",
        orElse: () => null);
    if (section == null) return [];
    print('the section that was correct is ${section}');
    var expJournalID = section["expJournalID"];
    response = await networkService
        .get(sprintf(AppApiUrl.samples, [expJournalID]));
    print('the response was for the SAMPLES ${response}');
    List<SampleModel> samples = [];
    if (response.data != null) {
      response.data['data'].forEach((sample) async {
        print("[SAMPLES DATA] I found barcode ${sample['barcode']}");
          //USE BARCODE TO GENERATE MODEL
          var sampleResponse = await networkService
              .get(sprintf(AppApiUrl.samplesFromBarcodes, [sample['barcode']]));
          //print(sampleResponse.data['data']);
          SampleModel sampleModel = SampleModel.fromJson(sampleResponse.data['data'][0]);
          print(sampleModel);
          samples.add(sampleModel);
          print("these are the SAMPLE MODELS! $samples");

        //   // USE THIS FOR THE MODEL
        // // NAME
        //   print(sampleResponse.data['data'][0]['name']);
        //   // LOCATION
        // print(sampleResponse.data['data'][0]['location']['parent']['parent']['name']);
        // // LOCATION DRAWER
        // print(sampleResponse.data['data'][0]['location']['parent']['name']);
        // // LOCATION BOX
        // print(sampleResponse.data['data'][0]['location']['name']);
        // // LOCATION POSITION
        // print(sampleResponse.data['data'][0]['location']['position']);

        });

      return samples;
    }
    print('No samples found for this experiment!');
    return [];
  }

}
