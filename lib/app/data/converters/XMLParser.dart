import 'dart:io' as dartIO;

import 'package:ascenscia/app/data/models/note_model.dart';
import 'package:ascenscia/app/data/models/protocol_model.dart';
import 'package:ascenscia/app/data/models/protocol_step_model.dart';
import 'package:flutter/foundation.dart';
import 'package:xml/xml.dart';

class XMLParser {
  //NotesService notesService = Get.find<NotesService>();

  /* Called by Google Service onc3 */
  void parseXMLAsModels(String rawXML) {
    final document = XmlDocument.parse(rawXML);
    List<String> protocols = [];
    List<NoteModel> notes = [];

    document.findAllElements("step").map((e) => {
          debugPrint("STEP TEXT: $e.text"),
          protocols.add(e.text),
          e.children.map((stepNote) => {
                debugPrint("STEP NOTE: $stepNote.text"),
                notes.add(NoteModel.fromXML(stepNote.text, true,
                    stepNote.attributes.first.value as int, stepNote.text))
              })
        });

    document.findAllElements("note").map((e) => {
          notes.add(NoteModel.fromXML(
              e.text, false, e.attributes.first.value as int, null))
        });
  }

  /* Called by the Notes Service when an XML based API is active */
  Future<List<NoteModel>> getNotes(String rawXML) async {
    final document = XmlDocument.parse(rawXML);
    List<NoteModel> notes = [];
    document.findAllElements("step-note").map((stepNote) => {
          debugPrint("[XML PARSER] Found Step-Note.."),
          debugPrint("[XML PARSER] STEP NOTE: $stepNote.text"),
          notes.add(NoteModel.fromXML(stepNote.text, true,
              stepNote.attributes.first.value as int, stepNote.text))
        });

    document.findAllElements("note").map((e) => {
          debugPrint("[XML PARSER] Found Note.."),
          notes.add(NoteModel.fromXML(
              e.text, false, e.attributes.first.value as int, null))
        });

    return notes;
  }

  /* Called by Protocol API Switch Router when an XML based API is active */
  Future<ProtocolModel> getProtocols(String rawXML) async {
    debugPrint("[XML PARSER] Parsing XML..");
    List<String> steps = [];

    final document = XmlDocument.parse(rawXML);
    document.findAllElements("step").map((e) => {
          debugPrint("[XML PARSER] Found Protocol.."),
          debugPrint("[XML PARSER] TEXT: $e.text"),
          steps.add(e.text),
        });
    debugPrint("Protocols found: ${steps.length}");
    List<ProtocolStepModel> protocolStepList = steps.map((step) {
          return ProtocolStepModel(
            textContent: step,
          );
        }).toList();
    return new ProtocolModel(descriptions: protocolStepList);
  }

  /* Called by XML based API-services (such as GoogleService) when  to produce an Experiment Collection from a list of 
  Experiment Models that have unparsed XML filePaths attached */
  Future<String> getExperimentName(dartIO.File experimentDocument) async {
    final document = XmlDocument.parse(await experimentDocument.readAsString());
    var experimentName =
        document.getElement("elementa-experiment")?.attributes.first.value;

    if (experimentName == null) {
      debugPrint("[XML PARSER] [ERROR] Experiment name NOT found");
      return experimentDocument.path;
    }
    debugPrint("[XML PARSER] Experiment name found: $experimentName");
    return experimentName;
  }

  /* Called by Notes Service when a User wishes to save a note. */
  Future<bool> createNote(NoteModel note, String experimentName) async {
    final document =
        XmlDocument.parse(await dartIO.File(experimentName).readAsString());
    document.children.first.children.first.children.add(buildNoteXML(note));
    debugPrint("[XML PARSER] New Note Added:-");
    debugPrint("[XML PARSER] ${document.toXmlString(pretty: true)}");
    return true; //@TODO: Find a better way to recurse a confirmation
  }

  /* Internal helper function */
  XmlNode buildNoteXML(NoteModel note) {
    String type = note.isStepNote ? "step-note" : "note";
    final builder = new XmlBuilder();
    builder.element(type, nest: () {
      builder.text(note.description);
      builder.attribute("id", note.id);
    });
    return builder.buildDocument();
  }

  // void pushNoteData(List<NoteModel> notes){
  //   notes.map((e) => notesService.notes.add(e));
  // }
}
