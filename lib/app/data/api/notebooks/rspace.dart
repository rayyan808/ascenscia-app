import '../../models/protocol_model.dart';
import '/app/app_api_url.dart';
import 'package:elementa/app/data/api/notebooks/notebook_interface.dart';
import 'package:elementa/app/services/elementa_service.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:elementa/app/data/models/experiment_collection.dart';
import 'package:sprintf/sprintf.dart';

import '../../models/experiment_model.dart';
import '../../models/sample_model.dart';

class RSpace implements NotebookInterface {
  /*=================== NOTEBOOK OVERRIDES =================*/
  @override
  late dynamic token;
  @override
  ExperimentCollection? experimentCollection;
  @override
  int currentPage = 0;
  @override
  String experimentQuery = RSpaceApi.experiments;
  @override
  late NetworkService networkService;
  @override
  late ElementaService elementaService;
  late String rootUrl;
  Future<bool> authenticate() async {
    try {
      print("Requesting to ${rootUrl + 'status'}");
      var statusResponse =
          await networkService.get(sprintf(rootUrl + 'status', []));

      if (statusResponse.statusCode != 200) {
        reportEvent("AUTHORIZATION FAILED", {'api': 'RSpace'});
        return false;
      }
    } catch (_) {
      return false;
    }
    return true;
  }

  @override
  Future<ExperimentCollection> getExperiments([String? identifier]) async {
    print("Requesting to ${rootUrl + 'documents'}");
    var response = await networkService.get(sprintf(rootUrl + 'documents', []));
    if (experimentCollection == null) {
      experimentCollection = ExperimentCollection.fromRSpaceJson(response.data);
    } else {
      experimentCollection!
          .addPage(ExperimentCollection.fromRSpaceJson(response.data).data);
    }
    return experimentCollection!;
  }

  @override
  Future<void> getProtocols(ExperimentModel experimentModel) async {
    dynamic experimentID = experimentModel.experimentID;
    List<String> steps = [];
    List<String> htmlSteps = [];
    var x =
        await networkService.get(sprintf(rootUrl + 'documents/%s', [experimentID]));
    // Find the right fields that contain the 'protocol step' title, and convert them in to protocol steps
    // print('data from this experiment: ' + x.data.toString());
    var sections = x.data['fields'];
    // print('fields are: ' + sections.toString());
    var protocolSections = sections.where(
        (element) => element['name'].toString().contains('Protocol Step'));
    print('protocol sections are: ' + protocolSections.toString());
    var listedProcs = protocolSections.toList();
    if(listedProcs.length == 0) throw "No protocols found";
    // Convert the protocol steps, add to list of protocol steps. Additionally, add the raw html steps to another list to use as stepnotes
    for (int i = 0; i < protocolSections.length; i++) {
      var element = listedProcs[i];
      // Add clean step to list
      var step = element['content']
          .replaceAll("&amp;", "&")
          .replaceAll(RegExp(r'<[^>]*>|&[^;]+;'), '');
      steps.add(step);
    }
    //print(steps);
    print(htmlSteps);
    experimentModel.addProtocol(new ProtocolModel(descriptions: steps));
    return;
  }

  @override
  Future<List<SampleModel>> getSamples(ExperimentModel model) async {
    var experimentID = model.experimentID;
    print("the experiment id = $experimentID");
    var position = "";
    var result =
        await networkService.get(sprintf(rootUrl.substring(0, rootUrl.length-3) + 'inventory/v1/listOfMaterials/forDocument/%s', [experimentID]));
    List<SampleModel> samples = [];
    // CHECK IF THERE IS NO SAMPLE SECTION
    if (result.data.toString() == '[]') {
      print('No sample section found!');
      return [];
    } else {
      print('Sample section found, getting samples');
      // CHECK IF SAMPLE SECTION EXISTS BUT IS EMPTY
      if (result.data[0]['materials'] != null) {
        result.data[0]['materials'].forEach((sample) async {
          // CHECK IF THERE IS NESTED CONTAINERS
          if (sample['invRec']['parentContainers'][0]['parentContainers']
                  .toString() !=
              '[]') {
            print("This sample has a nested parent container");
            print(
                'Container is ${sample['invRec']['parentContainers'][0]['parentContainers']}');
            var name = sample['invRec']['name'];
            var location = sample['invRec']['parentContainers'][0]
                ['parentContainers'][0]['name'];
            var locationDrawer =
                sample['invRec']['parentContainers'][0]['name'];

            // CHECK IF THE CTYPE IS A GRID, SO WE CAN GET A POSITION
            print(sample['invRec']['parentContainers'][0]['cType']);
            if (sample['invRec']['parentContainers'][0]['cType'] == "GRID") {
              print('Found a grid in the nested container');
              print(sample['invRec']['parentLocation']);
              var columnPosition = sample['invRec']['parentLocation']['coordX'];
              var rowPosition = sample['invRec']['parentLocation']['coordY'];
              position = "Column $columnPosition, Row $rowPosition";
            }
            SampleModel sampleModel = new SampleModel(
                name: name,
                location: location,
                locationDrawer: locationDrawer,
                locationBox: position);
            samples.add(sampleModel);
          } else {
            print('this sample has no nested parent container');
            var name = sample['invRec']['name'];
            var location = sample['invRec']['parentContainers'][0]['name'];
            print(sample['invRec']['parentContainers'][0]['cType']);

            // CHECK IF THE CTYPE IS A GRID, SO WE CAN GET A POSITION
            if (sample['invRec']['parentContainers'][0]['cType'] == "GRID") {
              print('Found a grid in the single container');
              print(sample['invRec']['parentLocation']);
              var columnPosition = sample['invRec']['parentLocation']['coordX'];
              var rowPosition = sample['invRec']['parentLocation']['coordY'];
              position = "Column $columnPosition, Row $rowPosition";
            }
            SampleModel sampleModel = new SampleModel(
                name: name, location: location, locationBox: position);
            samples.add(sampleModel);
          }
        });
        return samples;
      }
      print('No samples found in sample section!');
      return [];
    }
  }

  @override
  void initialize(NetworkService x, ElementaService y, String root, [args]) {
    networkService = x;
    elementaService = y;
    rootUrl = root;
  }

  @override
  void reportEvent(String eventName, Map<String, dynamic> params) {
    params.addAll({'api': 'RSpace'});
    elementaService.createEvent(eventName, params);
  }

  @override
  Future<void> setQueryParameters(Map<dynamic, String> params) {
    throw ("UNIMPLEMENTED");
  }

  @override
  void resetPageData() {
    // TODO: implement resetPageData
  }
}
