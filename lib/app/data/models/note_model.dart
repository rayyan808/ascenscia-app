import 'package:ascenscia/app/app_enum.dart';

class NoteModel {
  //@TODO: Refactor attributes, Rami has alot of useless bullshit/repetition in here
  String description = "intial";
  String translation = "";
  String audioFile = "initial";
  dynamic id = "initial";
  String timeStamp = "";
  String imageCaption = "";
  String protocolName = "";
  String protocolID = "";
  bool isSelected = false;
  bool isImage = false;
  bool isMultiSelected = false;
  bool isStepNote = false;
  bool isTextOnly = false;
  bool isOcrNote = false;
  int stepNumber = 0;
  int protocolNumber = -1;
  int labOperatorStepID = 0;
  String stepDescription = "";
  String audioLength = "unmeasured";
  NoteModelTranscriptState transcriptState = NoteModelTranscriptState.waiting;
  NoteModelServerState serverState = NoteModelServerState.unsent;
  NoteModel(
      {required this.audioFile,
      required this.description,
      this.stepNumber = 0,
      this.protocolNumber = -1,
      this.protocolName = "",
      this.labOperatorStepID = 0,
      this.translation = "",
      this.isSelected = false,
      this.isStepNote = false,
      this.isOcrNote = false,
      this.protocolID = "",
      this.imageCaption = "",
      this.isMultiSelected = false,
      this.stepDescription = "",
      this.transcriptState = NoteModelTranscriptState.waiting,
      this.serverState = NoteModelServerState.unsent}) {
    this.id = DateTime.now().millisecondsSinceEpoch.toString();
    this.timeStamp = "?";
    this.isImage;
    this.isTextOnly;
  }
  NoteModel.fromXML(
      String description, bool isStep, int number, String? stepDescription);
  NoteModel.fromJson(Map<String, dynamic> json) {
    audioFile = json['audioFile'];
    description = json['description'];
    imageCaption = json['imageCaption'];
    translation = json['translation'];
    protocolNumber = json['protocolNumber'];
    isImage = json['isImage'];
    protocolID = json['protocolID'];
    protocolName = json['protocolName'];
    stepNumber = json['stepNumber'];
    labOperatorStepID = json['labOperatorStepID'];
    audioLength = json['audioLength'];
    isSelected = json['isSelected'];
    isStepNote = json['isStepNote'];
    isOcrNote = json['isOcrNote'] != null ? json['isOcrNote'] : false;
    stepDescription = json['stepDescription'];
    transcriptState = (json['transcriptState'] != null
        ? NoteModelTranscriptState.values.elementAt(json['transcriptState'])
        : null)!;
    serverState = (json['serverState'] != null
        ? NoteModelServerState.values.elementAt(json['serverState'])
        : null)!;
    id = json['id'];
    timeStamp = json['timeStamp'];
  }
  /* {"audioFile":"/storage/emulated/0/Android/data/com.ascenscia.ascenscia/files/recording_1638490941.wav","confidence":0.8,"description":"Just a normal note, nothing special.","id":-1,"isStep":false},*/
  NoteModel.fromNativeJson(Map<String, dynamic> json) {
    audioFile = json['audioFile'];
    description = json['description'];
    translation = json['translation'];
    imageCaption = json['imageCaption'];
    stepNumber = json['stepNumber'];
    protocolName = json['protocolName'];
    labOperatorStepID = json['labOperatorStepID'];
    audioLength = json['audioLength'];
    isSelected = false; //@TODO: add isSelected to native object
    isStepNote = json['isStepNote'];
    isOcrNote = json['isOcrNote'];
    stepDescription = description;
    id = json['id'];
    timeStamp = json['timeStamp'];
  }
  NoteModel.fromImage(List imgData) {
    audioFile = imgData[0];
    description = "This is an Image Note.";
    protocolID = "";
    imageCaption = imgData[1];
    isImage = true;
    transcriptState = NoteModelTranscriptState.done;
    serverState = NoteModelServerState.unsent;
    timeStamp = DateTime.now().toString().substring(0, 16).replaceAll("T", " ");
  }
  NoteModel.fromText(String text, [bool? isStepNoteGiven]) {
    audioFile = "";
    description = text;
    isTextOnly = true;
    if (isStepNoteGiven != null) {
      this.isStepNote = isStepNoteGiven;
    }
    transcriptState = NoteModelTranscriptState.done;
    serverState = NoteModelServerState.unsent;
    timeStamp = DateTime.now().toString();
  }
  Map<String, dynamic> toJson() {
    return {
      "audioFile": this.audioFile,
      "audioLength": this.audioLength,
      "description": description,
      "translation": translation,
      "stepNumber": stepNumber,
      "protocolNumber": protocolNumber,
      "protocolName": protocolName,
      "labOperatorStepID": labOperatorStepID,
      "isSelected": isSelected,
      "isStepNote": isStepNote,
      "isOcrNote" : isOcrNote,
      "protocolID" : protocolID,
      "imageCaption": imageCaption,
      "isImage": isImage,
      "isTextOnly": isTextOnly,
      "stepDescription": stepDescription,
      "transcriptState": transcriptState.index,
      "serverState": serverState.index,
      "id": id,
      "timeStamp": timeStamp,
    };
  }

  Map<String, dynamic> toNativeJson() {
    return {
      "audioFile": this.audioFile,
      "audioLength": this.audioLength,
      "description": description,
      "translation": translation,
      "stepNumber": stepNumber,
      "protocolNumer": protocolNumber,
      "labOperatorStepID": labOperatorStepID,
      "imageCaption": imageCaption,
      "protocolName": protocolName,
      "isSelected": isSelected,
      "protocolID" : protocolID,
      "isImage": isImage,
      "isTextOnly": isTextOnly,
      "isStepNote": isStepNote,
      "isOcrNote" : isOcrNote,
      "id": id,
      "timeStamp": timeStamp,
    };
  }

  toServer(descriptions) {
    String noteDescription = descriptions.toString();
    return {"contents": noteDescription};
  }

  bool isUnsentTextNote(){
    return(!isImage && serverState != NoteModelServerState.sent && serverState != NoteModelServerState.editedSent);
  }

  htmlFormatting([String? scinoteText]) {
    String noteDescription = "";
    if (isStepNote) {
      noteDescription += "<b>Step note taken for ";
      if(scinoteText != null){
        noteDescription += "Step: $protocolName </b>";
      } else {
        noteDescription += "step ";
        noteDescription += "${stepNumber + 1} in Protocol $protocolName </b>";
      }
      noteDescription += "$stepDescription<br>";
    }
    noteDescription +=
        "<b>Taken at: </b> ${timeStamp.substring(0, 16).replaceAll("T", " ")}<br>";
    noteDescription += "<b>Note: </b> ";
    noteDescription += "$description <br>";
    translation != ""
        ? noteDescription += "$translation<br>"
        : noteDescription += "";
    noteDescription += "<br>";

    return noteDescription;
  }

    noteformattingClickUp([String? scinoteText]) {
    String noteDescription = "";
    noteDescription +=
        "Taken at: ${timeStamp.substring(0, 16).replaceAll("T", " ")}";
    noteDescription += " Note:";
    noteDescription += "$description ";
    translation != ""
        ? noteDescription += "$translation"
        : noteDescription += "";

    return noteDescription;
  }


   htmlSciNoteFormatting() {
    String noteDescription = "";
    if (isStepNote) {
      noteDescription += "<b>Ascenscia Stepnote</b>";
      noteDescription += "$stepDescription<br>";
    }
    noteDescription +=
        "<b>Taken at: </b> ${timeStamp.substring(0, 16).replaceAll("T", " ")}<br>";
    noteDescription += "<b>Note: </b> ";
    noteDescription += "$description <br>";
    translation != ""
        ? noteDescription += "$translation<br>"
        : noteDescription += "";
    noteDescription += "<br>";

    return noteDescription;
  }

  htmlElabJournalArrowsFormatting() {
    String noteDescription = "";
    noteDescription += "<div class=\"note\" style=\"color: #e03e2d;\">";
    if (isStepNote) {
      noteDescription += "<b>Step note taken for ";
      noteDescription += "step ";
      noteDescription += "${stepNumber + 1}";
      noteDescription += "$stepDescription<br>";
    }
    noteDescription +=
        "<b>Taken at: </b> ${timeStamp.substring(0, 16).replaceAll("T", " ")}<br>";
    noteDescription += "<b>Note: </b> ";
    noteDescription += "$description <br>";
    translation != ""
        ? noteDescription += "$translation<br>"
        : noteDescription += "";
    noteDescription += "<br>";
    noteDescription += "</div>";

    print(noteDescription);

    return noteDescription;
  }

  elabFTWFormatting() {
    String noteDescription = "";
    noteDescription +=
        "Taken at: ${timeStamp.substring(0, 16).replaceAll("T", " ")}";
    noteDescription += " Note: ";
    noteDescription += "$description";
    translation != ""
        ? noteDescription += " $translation"
        : noteDescription += "";

    return noteDescription;
  }

  toServerLabOperator() {
    String noteDescription = "";
    noteDescription +=
        "Taken at: ${timeStamp.substring(0, 16).replaceAll("T", " ")}\n";
    noteDescription += "Note:\n";
    noteDescription += description;
    noteDescription += translation;
    return noteDescription;
  }

  toServerLabFolder() {
    String noteDescription = "";
    if (isStepNote) {
      noteDescription += "Original step ${stepNumber + 1}\n";
      noteDescription += "$stepDescription\n\n";
    }
    noteDescription +=
        "Taken at: ${timeStamp.substring(0, 16).replaceAll("T", " ")}\n";
    noteDescription += "Note:\n";
    noteDescription += description;
    noteDescription += translation;

    return noteDescription;
  }

  toServerPhoto() {
    return {"description:": "test"};
  }

  toServerRSpace(List descriptions) {
    String rspaceResult = "";
    for (var i = 0; i < descriptions.length; i++) {
      // TODO Step note for RSpace
      // String noteDescription = "";
      // if (isStepNote) {
      //   noteDescription += "Original step ${stepNumber + 1}\n";
      //   noteDescription += "$stepDescription\n\n";
      // }
      var noteNr = (i + 1).toString();
      rspaceResult += "<p> Ascenscia Note ";
      rspaceResult += noteNr;
      rspaceResult += " : ";
      rspaceResult += descriptions[i];
      rspaceResult += " ||</p> ";
    }

    return rspaceResult;
  }
}
