import 'dart:html';

import 'package:elementa/app/data/models/protocol_model.dart';

import 'package:elementa/app/data/models/note_model.dart';
import 'package:xml/xml.dart';
class XMLParser {
  void parseXMLAsModels(String rawXML){
    //@TODO: Convert String to XMLDocument, Recursively Construct an Experiment Model object for each encountered node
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
}