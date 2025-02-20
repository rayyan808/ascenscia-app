import 'dart:async';
import 'dart:convert';

import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/app_errors.dart';
import 'package:ascenscia/app/data/api/notebooks/elabftw/constants.dart';
import 'package:ascenscia/app/data/api/notebooks/notebook_interface.dart';
import 'package:ascenscia/app/data/models/experiment_collection.dart';
import 'package:ascenscia/app/data/models/note_model.dart';
import 'package:ascenscia/app/data/models/protocol_step_model.dart';
import 'package:ascenscia/app/data/models/table_model.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/services/notification_service.dart';
import 'package:ascenscia/app/services/timeline_service.dart';
import 'package:ascenscia/app/utilities/regex_parsers.dart';
import 'package:ascenscia/main.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:html/dom.dart';
import 'package:html/parser.dart' show parse;
import 'package:html/parser.dart';
import 'package:sprintf/sprintf.dart';

import '../../../models/experiment_model.dart';
import '../../../models/protocol_model.dart';
import '../../../models/sample_model.dart';

class ElabFTW implements NotebookInterface {
  NotificationService notificationService = getIt<NotificationService>();
  /*=================== NOTEBOOK OVERRIDES =================*/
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
  /*============= ELN Specific Parameters ==========*/
  @override
  late String rootURL;
  int tableCount = 0;
  @override
  Future<bool> authenticate() async {
    try {
      var statusResponse = await networkService.get(
          sprintf(rootURL + ElabFTWAPI.status, []),
          headers: {'Authorization': token});
      if (statusResponse.statusCode != 200) {
        reportEvent("AUTHORIZATION FAILED", {'api': 'ElabFTW'});
        return false;
      }
    } catch (_) {
      return false;
    }
    return true;
  }

  @override
  Future<ExperimentCollection> getExperiments([String? identifier]) async {
    var skip = currentPage * 20;
    var response = await networkService.get(
        sprintf(rootURL + ElabFTWAPI.experiments, [skip]),
        headers: {'Authorization': token});
    if (response.statusCode == 401) {
      return (await authenticate()
          ? getExperiments()
          : throw ELNSessionExpired());
    }
    List<dynamic> listOfProjects = response.data;
    if (experimentCollection == null) {
      experimentCollection =
          ExperimentCollection.fromElabftwJson(listOfProjects);
    } else {
      experimentCollection!
          .addPage(ExperimentCollection.fromElabftwJson(response.data).data);
    }
    return experimentCollection!;
  }

  @override
  Future<ExperimentCollection> searchExperiments(String query) async {
    var response = await networkService.get(
        sprintf(rootURL + ElabFTWAPI.experimentsSearch, [query]),
        headers: {'Authorization': token});

    if (response.statusCode == 401) {
      return (await authenticate()
          ? getExperiments()
          : throw ELNSessionExpired());
    }

    return ExperimentCollection.fromElabftwJson(response.data);
  }

  @override
  Future<List<ProtocolModel>> getProtocols(
      ExperimentModel experimentModel) async {
    dynamic experimentID = experimentModel.experimentID;
    List<ProtocolModel> protocolList = [];
    tableCount = 0;
    bool containsArrows = false;
    bool containsExit = false;

    var x = await networkService.get(
        sprintf(rootURL + ElabFTWAPI.experiment, [experimentID]),
        headers: {'Authorization': token});

    // Parse the HTML content
    Document document = parse(x.data['body']);

    List<String> sections = [];
    StringBuffer currentSection = StringBuffer();
    bool collecting = false;

    // Function to add the current section to the list if it's not empty
    void addCurrentSection() {
      if (currentSection.isNotEmpty) {
        sections.add(currentSection.toString());
        currentSection = StringBuffer();
      }
    }

    // Traverse the document and process elements
    for (Element element in document.body!.children) {
      if (element.text.contains('⇒')) {
        if (collecting) {
          addCurrentSection(); // Start a new section
          containsArrows = true;
        }
        collecting = true; // Start collecting elements
      }
      if (element.text.contains('⊗')) {
        containsExit = true;
        addCurrentSection(); // End the current section
        collecting = false; // Stop collecting elements
      }
      if (collecting) {
        currentSection
            .write(element.outerHtml); // Add element to the current section
      }
    }
    List<ProtocolStepModel> protocolSteps;

    if (containsExit && containsArrows) {
      print("properly formatted");
      protocolSteps = analyzeSections(sections);
    } else {
      print("not properly formatted");
      protocolSteps = [
        ProtocolStepModel(textContent: document.body!.text.toString())
      ];
    }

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

  List<ProtocolStepModel> analyzeSections(List<String> sections) {
    List<ProtocolStepModel> protocolSteps = [];
    for (String section in sections) {
      Document sectionDocument = parse(section);
      StringBuffer step = StringBuffer();
      ProtocolStepModel protocolStep = new ProtocolStepModel(textContent: "");
      // Extract text content
      for (Element element in sectionDocument.body!.children) {
        if (element.localName == 'table') {
          tableCount++;
          var rawTableMatrix = getTableData(element);
          protocolStep.tableData = new TableModel(
              matrix: rawTableMatrix,
              name: 'Protocol Step Table $tableCount',
              isReadOnly: false,
              numberOfColumns: rawTableMatrix[0].length,
              numberOfRows: rawTableMatrix.length,
              serverState: TableModelServerState.unsent);
          print("CURRENT TABLE ${protocolStep.tableData!.name}");
        } else {
          if (element.innerHtml.contains('Ascenscia step note') || element.innerHtml.contains('Ascenscia General')) {
            continue;
          }
          // If it's a paragraph or any other content, process it
          if (element.text.isNotEmpty) {
            // Clean up any unwanted symbols and trim whitespace
            String cleanedText =
                element.text.replaceAll('⇒', '').replaceAll('⊗', '').trim();
            if (cleanedText.isNotEmpty) {
              protocolStep.textContent += cleanedText.toString().trim();
            }
          }
        }
      }
      // Check for timers
      var timerList = RegexParsers().extractTimerStrings(protocolStep.toString());
      if(timerList.isNotEmpty){
        print(timerList[0]);
        List<int>? timerTimes = RegexParsers().parseTimeStringToList(timerList[0]);
        protocolStep.timer = timerTimes;
      }
      protocolSteps.add(protocolStep);
    }
    return protocolSteps;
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
    return [];
  }

  @override
  Future<List<TableModel>> getTables(ExperimentModel experimentModel) async {
    return [];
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

  int checkLengthNotesElabftw() {
    var count = 0;
    for (var note in notes) {
      if (note.isUnsentTextNote()) {
        count++;
      }
    }
    return count;
  }

  Future<bool> sendTableToServer(
      ExperimentModel experimentModel, TableModel tableModel) async {
    try {
      // Get the complete HTML
      var response = await networkService.get(
        sprintf(
            rootURL + ElabFTWAPI.experiment, [experimentModel.experimentID]),
        headers: {'Authorization': token},
      );
      if (response.statusCode != 200) {
        return false;
      }

      // Extract and print table number
      int tableNumber = _getTableNumber(tableModel);

      // Parse the document and update the table
      Document document = parse(response.data['body']);
      _updateTableInDocument(document, tableModel, tableNumber);

      // Convert the updated document back to HTML
      String updatedHtml = document.outerHtml;

      // Send the updated HTML back to the server
      var updateResponse = await networkService.patch(
        sprintf(
            rootURL + ElabFTWAPI.experiment, [experimentModel.experimentID]),
        body: {"body": updatedHtml},
        headers: {'Authorization': token},
      );

      if (updateResponse.statusCode != 200) {
        debugPrint("Something went wrong with syncing");
        return false;
      }

      return true;
    } catch (e) {
      print('Error: $e');
      return false;
    }
  }

  int _getTableNumber(TableModel tableModel) {
    print(tableModel.name);
    return int.parse(tableModel.name[tableModel.name.length - 1]);
  }

  void _updateTableInDocument(
      Document document, TableModel tableModel, int tableNumber) {
    int tableIndex = 0;
    for (Element element in document.body!.children) {
      if (element.localName == 'table') {
        if (tableIndex == tableNumber - 1) {
          print("Updating table number $tableIndex");
          // Update the table as needed
          Element newTable = generateHtmlTable(
              tableModel.matrix.expand((element) => element).toList(),
              tableModel.numberOfColumns,
              tableModel.changedCells);
          element.replaceWith(newTable);
        }
        tableIndex++;
      }
    }
  }

  Element generateHtmlTable(
      List<dynamic> data, int columns, List<int> highlightIndexes) {
    Element table = Element.tag('table');
    Element row = Element.tag('tr');
    for (int i = 0; i < data.length; i++) {
      Element cell;
      // Determine if the element is in the header row or data row
      if (i < columns) {
        cell = Element.tag('th')..text = data[i].toString();
      } else {
        cell = Element.tag('td')..text = data[i].toString();
      }
      if (highlightIndexes.contains(i)) {
        cell.attributes['style'] = 'background-color: yellow;';
      }

      row.append(cell);
      // If the current row is complete, append it to the table and start a new row
      if ((i + 1) % columns == 0) {
        table.append(row);
        row = Element.tag('tr');
      }
    }
    // Append the last row if it's not already appended
    if (row.children.isNotEmpty) {
      table.append(row);
    }
    return table;
  }

  List<List<String>> createListOfLists(List<dynamic> singleList, int columns) {
    if (columns <= 0) {
      throw ArgumentError("Number of columns must be greater than zero");
    }
    List<List<String>> listOfLists = [];
    int rows = (singleList.length ~/ columns);

    for (int i = 0; i < rows; i++) {
      List<String> row = [];
      for (int j = 0; j < columns; j++) {
        int index = i * columns + j;
        if (index < singleList.length) {
          row.add(singleList[index].toString());
        }
      }
      listOfLists.add(row);
    }
    return listOfLists;
  }

    Future<bool> syncProtocolsWithServer(ExperimentModel experimentModel) async {
    throw "UNIMPLEMENTED";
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
            await createImageNote(note, experimentID).then((value) {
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
    if (checkLengthNotesElabftw() > 0) {
      // GET ORIRIGNAL SECTIONS
      var x;
      try {
        x = await networkService.get(
            sprintf(rootURL + ElabFTWAPI.experiment, [experimentID]),
            headers: {'Authorization': token});
      } catch (e) {
        throw ELNProtocolException(e.toString());
      }
      // Find the right fields that contain the 'protocol step' title, and convert them in to protocol steps

      Document document = parse(x.data['body']);
      List<String> sections = [];
      String contentBeforeArrow = getContentBeforeFirstArrow(document);
      String contentAfterExitIcon = getContentAfterExitIcon(document);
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
      for (var note in notes) {
        if (note.isUnsentTextNote()) {
          if (note.isStepNote) {
            // CHANGE THE SECTION WITH THE CORRESPODING NUMBER
            localSections[note.stepNumber] = localSections[note.stepNumber] +
                ''' \n <p style='color: #e03e2d;'><strong> Ascenscia step note taken at ${note.timeStamp.substring(0, 17).replaceAll("T", " ")} ${note.description} ${note.translation}</strong> </p>''';
          } else {
            // ADD TOGETHER, SEND LATER
            generalNotesContent = generalNotesContent +
                ''' \n <p style='color: #e03e2d;'><strong> Ascenscia General Note taken at ${note.timeStamp.substring(0, 17).replaceAll("T", " ")} ${note.description} ${note.translation} </strong></p>''';
          }
        }
      }
      // ADD LAST SECTION WITH STEP AND GENERAL NOTES
      localSections[localSections.length - 1] =
          localSections[localSections.length - 1] + generalNotesContent;
      // ADD EVERYTHING INCLUDING OTHER STUFF IN HTML
      var finalContent = contentBeforeArrow +
          localSections.join() +
          "<p>⊗</p>" +
          contentAfterExitIcon;
      try {
        // Await the note creation
        var response = await createStepNote(experimentID, finalContent);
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
          controller
              .add(note); // Add the note to the controller even if it failed
        }
        // Optionally, you can throw a new exception if needed
        throw Exception('Failed to create note: $onError');
      }
    } else {
      debugPrint("No text notes");
    }
    return false;
  }

  String getContentBeforeFirstArrow(Document htmlContent) {
    StringBuffer contentBeforeArrow =
        StringBuffer(); // Buffer to store the content before the arrow
    bool arrowEncountered =
        false; // Flag to mark when the first arrow is encountered
    // Traverse through all elements in the body of the document
    for (Element element in htmlContent.body!.children) {
      if (element.text.contains('⇒')) {
        arrowEncountered = true; // Mark that we've hit the first arrow
        break; // Stop collecting content once the first arrow is encountered
      }
      if (!arrowEncountered) {
        // Accumulate the content before the arrow
        contentBeforeArrow.write(element.outerHtml);
      }
    }
    return contentBeforeArrow.toString();
  }

  String getContentAfterExitIcon(Document htmlContent) {
    StringBuffer contentAfterExitIcon =
        StringBuffer(); // Buffer to store the content after the exit icon
    bool exitIconEncountered =
        false; // Flag to mark when the exit icon is encountered
    // Traverse through all elements in the body of the document
    for (Element element in htmlContent.body!.children) {
      if (element.text.contains('⊗')) {
        exitIconEncountered = true; // Mark that we've hit the exit icon
        continue; // Skip this element and start collecting content from the next element
      }
      if (exitIconEncountered) {
        // Accumulate the content after the exit icon
        contentAfterExitIcon.write(element.outerHtml);
      }
    }
    return contentAfterExitIcon.toString();
  }

  Future<bool> createNote(NoteModel note, experimentID, descriptions) async {
    var body = {"comment": descriptions};
    print(sprintf(rootURL + ElabFTWAPI.notes, [experimentID]));
    var response = await networkService.post(
        sprintf(rootURL + ElabFTWAPI.notes, [experimentID]),
        body: body,
        headers: {'Authorization': token, "Content-Type": "application/json"});
    if (response.statusCode != 201) {
      return false;
    }
    return true;
  }

  Future<bool> createStepNote(experimentID, updateNotes) async {
    print(updateNotes);
    // Send the updated HTML back to the server
    var response = await networkService.patch(
      sprintf(rootURL + ElabFTWAPI.experiment, [experimentID]),
      body: json.encode({"body": updateNotes}),
      headers: {'Authorization': token, "Content-Type": "application/json"},
    );
    if (response.statusCode != 200) {
      return false;
    }
    return true;
  }

  Future<bool> createImageNote(NoteModel note, experimentID) async {
    var response = await networkService.postMultiPart(
        sprintf(rootURL + ElabFTWAPI.images, [experimentID]),
        note.audioFile,
        note.imageCaption,
        headers: {
          'Authorization': token,
          "Content-Type": "multipart/form-data"
        });
    if (response.statusCode != 201) {
      return false;
    }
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
    params.addAll({'api': 'ElabFTW'});
    elementaService.createEvent(eventName, params);
  }

  @override
  Future<void> setQueryParameters(Map<dynamic, String> params) {
    throw ("UNIMPLEMENTED");
  }

  @override
  void resetPageData() {
    currentPage = 0;
    experimentCollection?.data = [];
  }

  Future<List<Map<dynamic, dynamic>>> getOriginalHtmlSteps(experimentID) async {
    return [];
  }

  @override
  void refreshPageData() {
    return;
  }
}
