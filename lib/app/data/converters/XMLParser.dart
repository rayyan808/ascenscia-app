import 'dart:io' as dartIO;

import 'package:elementa/app/data/models/protocol_model.dart';
import 'package:elementa/app/data/models/note_model.dart';
import 'package:elementa/app/services/notes_service.dart';
import 'package:get/get.dart';
import 'package:xml/xml.dart';
class XMLParser {
  NotesService notesService = Get.find<NotesService>();


  /* Called by Google Service onc3 */
  void parseXMLAsModels(String rawXML){
    final document = XmlDocument.parse(rawXML);
    var experimentName = document.getElement("elementa-experiment")?.attributes.first.value;
    print("Experiment found: $experimentName");

    List<ProtocolModel> protocols = []; 
    List<NoteModel> notes = [];

    document.findAllElements("step").map((e) => {
      
      print("STEP TEXT: $e.text"),
      protocols.add(ProtocolModel(description: e.text)),
      e.children.map((stepNote) => {
        print("STEP NOTE: $stepNote.text"),
        notes.add(NoteModel.fromXML(stepNote.text, true, stepNote.attributes.first.value as int, stepNote.text))
      })
    });

    document.findAllElements("note").map((e) => {
      notes.add(NoteModel.fromXML(e.text, false, e.attributes.first.value as int, null))
    });
  }


  /* Called by the Notes Service when an XML based API is active */
  Future<List<NoteModel>> getNotes(String rawXML) async {
    final document = XmlDocument.parse(rawXML);
    List<NoteModel> notes = [];
    print("[XML PARSER] Parsing XML for Note Extraction..");
    document.findAllElements("step-note").map((stepNote) => {
        print("[XML PARSER] Found Step-Note.."),
        print("[XML PARSER] STEP NOTE: $stepNote.text"),
        notes.add(NoteModel.fromXML(stepNote.text, true, stepNote.attributes.first.value as int, stepNote.text))
      });

    document.findAllElements("note").map((e) => {
      print("[XML PARSER] Found Note.."),
      notes.add(NoteModel.fromXML(e.text, false, e.attributes.first.value as int, null))
    });

    return notes;
  }


  /* Called by Protocol API Switch Router when an XML based API is active */
  Future<List<ProtocolModel>> getProtocols(String rawXML) async {
    print("[XML PARSER] Parsing XML..");
    List<ProtocolModel> protocols = []; 

    final document = XmlDocument.parse(rawXML);
    document.findAllElements("step").map((e) => {
      print("[XML PARSER] Found Protocol.."),
      print("[XML PARSER] TEXT: $e.text"),
      protocols.add(ProtocolModel(description: e.text)),
    });
    print("Protocols found: ${protocols.length}");
    return protocols;
  }


  /* Called by XML based API-services (such as GoogleService) when  to produce an Experiment Collection from a list of 
  Experiment Models that have unparsed XML filePaths attached */
 Future<String> getExperimentName(dartIO.File experimentDocument) async {
    final document = XmlDocument.parse(await experimentDocument.readAsString());
    var experimentName = document.getElement("elementa-experiment")?.attributes.first.value;

    if(experimentName == null){ 
        print("[XML PARSER] [ERROR] Experiment name NOT found");
        return experimentDocument.path;
    }
    print("[XML PARSER] Experiment name found: $experimentName");
    return experimentName;
  }
  Future<bool> createNote(NoteModel note, String experimentName) async {
    //@TODO: Make Custom XML Constructor and save to file manually
    return false;
  }
  void pushNoteData(List<NoteModel> notes){
    notes.map((e) => notesService.notes.add(e)); 
  }
}