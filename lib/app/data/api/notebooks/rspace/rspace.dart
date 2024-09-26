import 'dart:async';
import 'package:html/dom.dart';
import 'package:html/parser.dart' show parse;
import 'package:html/parser.dart';

import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/app_errors.dart';
import 'package:ascenscia/app/data/api/notebooks/notebook_interface.dart';
import 'package:ascenscia/app/data/api/notebooks/rspace/constants.dart';
import 'package:ascenscia/app/data/models/experiment_collection.dart';
import 'package:ascenscia/app/data/models/note_model.dart';
import 'package:ascenscia/app/data/models/protocol_step_model.dart';
import 'package:ascenscia/app/data/models/table_model.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/timeline_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sprintf/sprintf.dart';

import '../../../models/experiment_model.dart';
import '../../../models/protocol_model.dart';
import '../../../models/sample_model.dart';

class RSpace implements NotebookInterface {
  NotificationService notificationService = Get.find<NotificationService>();
  /*=================== NOTEBOOK OVERRIDES =================*/
  int tableCount = 0;
  @override
  late dynamic token;
  @override
  ExperimentCollection? experimentCollection;
  @override
  int currentPage = 0;
  @override
  late String experimentQuery = rootURL + 'documents';
  @override
  late NetworkService networkService;
  @override
  late ElementaService elementaService;
  @override
  late TimelineService timelineService;
  /*======== NOTE MANAGEMENT ======*/
  @override
  late NotesService notesService;
  List<NoteModel> get notes => notesService.notes;
  StreamController<NoteModel> controller =
      StreamController<NoteModel>.broadcast();
  /*==============================*/
  @override
  late String rootURL;
  Future<bool> authenticate() async {
    try {
      print("Requesting to ${rootURL} ${RSpaceAPI.whoAmI}");
      var statusResponse = await networkService.get(
          sprintf(rootURL + RSpaceAPI.whoAmI, []),
          headers: {'apiKey': token});
      if (statusResponse.statusCode != 200) {
        print(statusResponse.data);
        reportEvent("AUTHORIZATION FAILED", {'api': 'RSpace'});
        return false;
      }
    } catch (e) {
      return false;
    }
    return true;
  }

  @override
  Future<ExperimentCollection> getExperiments([String? identifier]) async {
    var endpoint = sprintf(rootURL + RSpaceAPI.experiments, [currentPage]);
    print("[RSpace Interface] Requesting to $endpoint");
    var response =
        await networkService.get(endpoint, headers: {'apiKey': token});
    if (response.statusCode == 401) {
      return (await authenticate()
          ? getExperiments()
          : throw ELNSessionExpired());
    }
    if (experimentCollection == null) {
      experimentCollection = ExperimentCollection.fromRSpaceJson(response.data);
    } else {
      experimentCollection!
          .addPage(ExperimentCollection.fromRSpaceJson(response.data).data);
    }
    return experimentCollection!;
  }

  @override
  Future<ExperimentCollection> searchExperiments(String query) async {
    var response = await networkService.get(
        sprintf(rootURL + RSpaceAPI.search, [query]),
        headers: {'apiKey': token});
    if (response.statusCode == 401) {
      return (await authenticate()
          ? getExperiments()
          : throw ELNSessionExpired());
    }
    experimentCollection = ExperimentCollection.fromRSpaceJson(response.data);
    return experimentCollection!;
  }

  @override
  Future<List<ProtocolModel>> getProtocols(
      ExperimentModel experimentModel) async {
    // Reset protocols
    experimentModel.protocols = [];
    dynamic experimentID = experimentModel.experimentID;
    List<ProtocolModel> protocolList = [];
    var processingList = [];
    var x;
    try {
      x = await networkService.get(
          sprintf(rootURL + RSpaceAPI.protocols, [experimentID]),
          headers: {'apiKey': token});
      print(x);
    } catch (e) {
      if (e is DioException) {
        String message = "Error getting this RSpace protocol";
        if (e.response!.data["message"] ==
            "failed to lazily initialize a collection of role: com.researchspace.model.inventory.Container.barcodes, could not initialize proxy - no Session") {
          message =
              "This error occurs when you load samples in to your experiment that are on your workbench. Currently we are working together with RSpace for a solution! In the meantime, please remove the samples from this experiment in order to load it.";
        }
        throw ELNProtocolException(message);
      } else {
        throw e;
      }
    }
    // Find the right fields that contain the 'protocol step' title, and convert them in to protocol steps
    var sections = x.data['fields'];
    if (sections[0]['name'] == 'Data') {
      debugPrint('only data section found!');
       // Parse the HTML content
    Document document = parse(sections[0]['content']);

    List<String> localSections = [];
    StringBuffer currentSection = StringBuffer();
    bool collecting = false;

    // Function to add the current section to the list if it's not empty
    void addCurrentSection() {
      if (currentSection.isNotEmpty) {
        localSections.add(currentSection.toString());
        currentSection = StringBuffer();
      }
    }

    // Traverse the document and process elements
    for (Element element in document.body!.children) {
      if (element.text.contains('⇒')) {
        if (collecting) {
          addCurrentSection(); // Start a new section
        }
        collecting = true; // Start collecting elements
      }
      if (element.text.contains('⊗')) {
        addCurrentSection(); // End the current section
        collecting = false; // Stop collecting elements
      }
      if (collecting) {
        currentSection
            .write(element.outerHtml); // Add element to the current section
      }
    }
    print(localSections);
    List<ProtocolStepModel> protocolSteps = analyzeSections(localSections);
    print('PROTOCOL STEPS');
    print(protocolSteps[0].textContent);

    if (protocolSteps.isNotEmpty) {
      var z = new ProtocolModel(descriptions: protocolSteps);
      protocolList.add(z);
    }

    if (protocolList.isEmpty) {
      var protocolModel = new ProtocolModel(descriptions: [
        new ProtocolStepModel(textContent: "NO PROTOCOL FOUND")
      ]);
      protocolList.add(protocolModel);
    }
      return protocolList;
    }

    // Get main protocol and add to processing list
    var mainProtocolSections = sections.where(
        (element) => element['name'].toString().contains('Protocol Step'));
    processingList.add(mainProtocolSections);

    // Get subprotocols and add to processing list
    var subProtocolRawSection1 = sections.where(
        (element) => element['name'].toString().contains("Subprotocol 1"));
    if (subProtocolRawSection1.isNotEmpty) {
      processingList.add(subProtocolRawSection1);
    }

    var subProtocolRawSection2 = sections.where(
        (element) => element['name'].toString().contains("Subprotocol 2"));
    if (subProtocolRawSection2.isNotEmpty) {
      processingList.add(subProtocolRawSection2);
    }

    // process list in to steps and add protocolmodels to experiment
    for (int i = 0; i < processingList.length; i++) {
      // convert the steps
      var steps = convertedSteps(processingList[i]);
      if (steps.length == 0) {
        protocolList.add(new ProtocolModel(descriptions: [
          ProtocolStepModel(textContent: "NO PROTOCOL FOUND")
        ]));
      } else {
        // make protocol model from steps
        List<ProtocolStepModel> protocolStepList = steps.map((step) {
          return ProtocolStepModel(
            textContent: step,
          );
        }).toList();
        ProtocolModel model = new ProtocolModel(descriptions: protocolStepList);
        i == 0 ? model.name = "Main protocol" : model.name = "Subprotocol ${i}";
        protocolList.add(model);
      }
    }
    ;
    return protocolList;
  }


List<ProtocolStepModel> analyzeSections(List<String> sections) {
  List<ProtocolStepModel> protocolSteps = [];
  int tableCount = 0; // Ensure this is initialized properly

  for (String section in sections) {
    Document sectionDocument = parse(section);
    StringBuffer stepText = StringBuffer(); // Accumulate text content
    ProtocolStepModel protocolStep = ProtocolStepModel(textContent: "");

    // Extract text content and handle tables
    for (Element element in sectionDocument.body!.children) {
      if (element.localName == 'table') {
        // Handle tables
        tableCount++;
        stepText.writeln("step includes a table"); // Log table presence
        var rawTableMatrix = getTableData(element);
        protocolStep.tableData = TableModel(
          matrix: rawTableMatrix,
          name: 'Protocol step table $tableCount',
          isReadOnly: false,
          numberOfColumns: rawTableMatrix[0].length,
          numberOfRows: rawTableMatrix.length,
          serverState: TableModelServerState.unsent,
        );
        print("CURRENT TABLE ${protocolStep.tableData?.name}");
      } else {
        // Accumulate text content
        String textContent = element.text.replaceAll('⇒', '').trim();
        if (textContent.isNotEmpty) {
          stepText.writeln(textContent); // Append text to StringBuffer
        }
      }
    }

    // Set the accumulated text to protocolStep.textContent
    protocolStep.textContent = stepText.toString().trim();

    // Safely print the table name if it exists
    if (protocolStep.tableData != null) {
      print("TABLE NAME: ${protocolStep.tableData?.name}");
    }

    // Add protocolStep to the list
    protocolSteps.add(protocolStep);
  }
  return protocolSteps;
}



  List<List<String>> getTableData(Element element) {
    if (element.localName == 'table') {
      final rows = element.querySelectorAll('tr');
      var tableData = rows.map((row) {
        final cells = row.querySelectorAll('th, td');
        return cells.map((cell) => cell.text).toList();
      }).toList();
      return tableData;
    } else {
      return [];
    }
  }

  // Categorize subprotocol stepnumbers
  List<List<String>> categorizeSteps(List<String> steps) {
    List<List<String>> subprotocolSteps = [];
    for (String step in steps) {
      RegExpMatch? match = RegExp(r"Subprotocol (\d+)").firstMatch(step);
      if (match != null && match.groupCount >= 1) {
        int subprotocolNumber = int.parse(match.group(1)!);
        if (subprotocolSteps.length < subprotocolNumber) {
          for (int i = subprotocolSteps.length; i < subprotocolNumber; i++) {
            subprotocolSteps.add([]);
          }
        }
        subprotocolSteps[subprotocolNumber - 1].add(step);
      }
    }
    return subprotocolSteps;
  }

// Convert protocolsections in to steps
  List<String> convertedSteps(dynamic protocolSections) {
    List<String> steps = [];
    var listedProcs = protocolSections.toList();
    if (listedProcs.length == 0) {
      debugPrint('no protocol found');
      notificationService
          .notifyClientError('This experiment is not formatted for Ascenscia');
      return [];
    }
    // Convert the protocol steps, add to list of protocol steps. Additionally, add the raw html steps to another list to use as stepnotes
    for (int i = 0; i < protocolSections.length; i++) {
      var element = listedProcs[i];
      if (element['content'] != "") {
        // Add clean step to list
        String step = element['content']
            .replaceAll("&amp;", "&")
            .replaceAll(RegExp(r'<[^>]*>|&[^;]+;'), '');
        if (step.contains("Ascenscia step")) {
          String result = step.substring(0, step.indexOf('Ascenscia'));
          step = result;
        }
        steps.add(step);
      }
    }
    return steps;
  }

  @override
  Future<String> getOriginalProtocol(ExperimentModel model) async {
    return "";
  }

  @override
  Future<List<String>> getCustomSections(ExperimentModel model) async {
    return [];
  }

  @override
  Future<List<SampleModel>> getSamples(ExperimentModel model) async {
    var experimentID = model.experimentID;
    var position = "";
    var result = await networkService.get(
        sprintf(rootURL.substring(0, rootURL.length - 3) + RSpaceAPI.samples,
            [experimentID]),
        headers: {
          'apiKey': token
        }); //@TODO: LIRRY: Magic number code smell, why is this here?
    List<SampleModel> samples = [];
    // CHECK IF THERE IS NO SAMPLE SECTION
    if (result.data.toString() == '[]') {
      debugPrint('No sample section found!');
      return [];
    } else {
      // CHECK IF SAMPLE SECTION EXISTS BUT IS EMPTY
      if (result.data[0]['materials'] != null) {
        result.data[0]['materials'].forEach((sample) async {
          // CHECK IF THERE IS NESTED CONTAINERS
          if (sample['invRec']['parentContainers'][0]['parentContainers']
                  .toString() !=
              '[]') {
            debugPrint("This sample has a nested parent container");
            var name = sample['invRec']['name'];
            var location = sample['invRec']['parentContainers'][0]
                ['parentContainers'][0]['name'];
            var locationDrawer =
                sample['invRec']['parentContainers'][0]['name'];

            // CHECK IF THE CTYPE IS A GRID, SO WE CAN GET A POSITION
            if (sample['invRec']['parentContainers'][0]['cType'] == "GRID") {
              debugPrint('Found a grid in the nested container');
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
            var name = sample['invRec']['name'];
            var location = sample['invRec']['parentContainers'][0]['name'];

            // CHECK IF THE CTYPE IS A GRID, SO WE CAN GET A POSITION
            if (sample['invRec']['parentContainers'][0]['cType'] == "GRID") {
              debugPrint('Found a grid in the single container');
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
      debugPrint('No samples found in sample section!');
      return [];
    }
  }

  @override
  Future<List<TableModel>> getTables(ExperimentModel model) async {
    return [];
  }

  int checkLengthNotesRSpace() {
    var count = 0;
    for (var note in notes) {
       if(note.isUnsentTextNote()){
          count++;
       }    
      }
    return count;
  }

  Future<bool> sendTableToServer(
      ExperimentModel experimentModel, TableModel tableModel) async {
    return false;
  }

  Future<bool> sendNotesToServer(ExperimentModel experimentModel) async {
    dynamic experimentID = experimentModel.experimentID;
    String generalNotesContent = "";
    var id;


    /// FIRST SEND THE IMAGE NOTES
    try {
      for (var note in notes) {
        if (note.serverState == NoteModelServerState.sent) {
          debugPrint('note that was sent found!');
        } else {
          if (note.isImage == true) {
            debugPrint("Image note found, throwing through notes api..");
            await createImageNote(note).then((value) {
              note.serverState = NoteModelServerState.sent;
              controller.add(note);
            }).catchError((onError) {
              note.serverState = NoteModelServerState.failed;
              controller.add(note);
              throw new Exception();
            });
          }
        }
      }
    } on PlatformException catch (ex) {
      print(ex.message);
    }

    // TEXT NOTES
    if(checkLengthNotesRSpace() > 0){
      // GET ORIRIGNAL SECTIONS
       var x;
      try {
        x = await networkService.get(
            sprintf(rootURL + RSpaceAPI.protocols, [experimentID]),
            headers: {'apiKey': token});
      } catch (e) {
        if (e is DioException) {
          String message = "Error getting this RSpace protocol";
          if (e.response!.data["message"] ==
              "failed to lazily initialize a collection of role: com.researchspace.model.inventory.Container.barcodes, could not initialize proxy - no Session") {
            message =
                "This error occurs when you load samples in to your experiment that are on your workbench. Currently we are working together with RSpace for a solution! In the meantime, please remove the samples from this experiment in order to load it.";
          }
          throw ELNProtocolException(message);
        } else {
          throw e;
        }
      }
      // Find the right fields that contain the 'protocol step' title, and convert them in to protocol steps
      var sections = x.data['fields'];
      id = x.data['fields'][0]['id'];
      if (sections[0]['name'] == 'Data') {
        debugPrint('only data section found!');
        // Parse the HTML content
      Document document = parse(sections[0]['content']);
      List<String> localSections = [];
      StringBuffer currentSection = StringBuffer();
      bool collecting = false;
      // Function to add the current section to the list if it's not empty
      void addCurrentSection() {
        if (currentSection.isNotEmpty) {
          localSections.add(currentSection.toString());
          currentSection = StringBuffer();
        }
      }
      // Traverse the document and process elements
      for (Element element in document.body!.children) {
        if (element.text.contains('⇒')) {
          if (collecting) {
            addCurrentSection(); // Start a new section
          }
          collecting = true; // Start collecting elements
        }
        if (element.text.contains('⊗')) {
          addCurrentSection(); // End the current section
          collecting = false; // Stop collecting elements
        }
        if (collecting) {
          currentSection
              .write(element.outerHtml); // Add element to the current section
        }
      }
      // GO OVER SECTIONS, COMPARE WITH STEPNOTES
      print(localSections.length);
      print(checkLengthNotesRSpace());
      for (var note in notes){
        if(!note.isImage){
          if(note.isStepNote){
            // CHANGE THE SECTION WITH THE CORRESPODING NUMBER
            print(localSections[note.stepNumber]);
            localSections[note.stepNumber] = localSections[note.stepNumber] + ''' \n <p><strong><span style="color: #e03e2d;"> Ascenscia step note taken at ${note.timeStamp.substring(0, 17).replaceAll("T", " ")} ${note.description} ${note.translation} </span></strong></p>''';
          }
          else {
            // ADD TOGETHER, SEND LATER
            generalNotesContent = generalNotesContent + ''' \n <p><strong><span style="color: #e03e2d;"> Ascenscia General Note taken at ${note.timeStamp.substring(0, 17).replaceAll("T", " ")} ${note.description} ${note.translation} </span></strong></p>''';
          } 
        }
      }
      localSections[localSections.length -1] = localSections[localSections.length -1] + generalNotesContent;
      print(localSections);
      // MAKE A NEW MAPPING
      var newSectionMapping = new Map();
      newSectionMapping['id'] = id.toString();
      newSectionMapping['content'] = localSections.join() + "⊗";
      print(newSectionMapping);
      
    try {
      // Await the note creation
      var response = await createNote(experimentID, newSectionMapping);
      print(response);

      // Loop through the notes
      for (var note in notes) {
        if (note.serverState == NoteModelServerState.editedNotSent) {
          note.serverState = NoteModelServerState.editedSent;
        } else {
          note.serverState = NoteModelServerState.sent;
        }
        
        // Assuming controller.add(note) is synchronous, no need for await
        controller.add(note);
      }
    } catch (onError) {
      // Handle the error for each note
      for (var note in notes) {
        note.serverState = NoteModelServerState.failed;
        controller.add(note); // Add the note to the controller even if it failed
      }
      // Optionally, you can throw a new exception if needed
      throw Exception('Failed to create note: $onError');
    }
    } else {
      debugPrint("No text notes");
      }
    }
    return false;
  }
  



  Future<bool> createNote(experimentID, updateNotes) async {
    await networkService
        .put(sprintf(rootURL + 'documents/%s', [experimentID]), body: {
      "fields": [
        {'id': updateNotes['id'], 'content': updateNotes['content']}
      ]
    }, headers: {
      'apiKey': token,
      'Content-type': 'application/json'
    });
    return true;
  }

  Future<bool> createImageNote(NoteModel note) async {
    await networkService.postMultiPart(sprintf(rootURL + RSpaceAPI.images, []),
        note.audioFile, note.imageCaption,
        headers: {'apiKey': token});
    return true;
  }

  @override
  void initialize(TimelineService t, NetworkService x, ElementaService y,
      NotesService z, String root, String accessToken,
      [args]) {
    timelineService = t;
    networkService = x;
    elementaService = y;
    notesService = z;
    rootURL = root;
    token = accessToken;
  }

  @override
  void reportEvent(String eventName, Map<String, dynamic> params) {
    params.addAll({'api': 'RSpace'});
    elementaService.createEvent(eventName, params);
  }

  @override
  Future<void> setQueryParameters(Map<dynamic, String> params) async {
    debugPrint("[RSPACE] setQueryParameters not implemented");
    return;
  }

  @override
  void resetPageData() {
    currentPage = 0;
    experimentCollection?.data = [];
  }

  int checkLengthGeneralNotes() {
    var count = 0;
    for (var note in notes) {
      if (note.isStepNote == false &&
          note.isUnsentTextNote()) {
        count++;
      }
    }
    return count;
  }
}
