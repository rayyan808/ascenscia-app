import 'package:elementa/app/app_enum.dart';
import 'package:image_picker/image_picker.dart';

class NoteModel {
  //@TODO: Refactor attributes, Rami has alot of useless bullshit/repetition in here
  String description = "intial";
  String translation = "";
  String audioFile = "initial";
  dynamic id = "initial";
  String timeStamp = "";
  bool isSelected = false;
  bool isImage = false;
  bool isMultiSelected = false;
  bool isStepNote = false;
  List<dynamic> wordTimestamps = [];
  int stepNumber = 0;
  String stepDescription = "";
  String audioLength = "unmeasured";
  NoteModelTranscriptState transcriptState = NoteModelTranscriptState.waiting;
  NoteModelServerState serverState = NoteModelServerState.unsent;
  NoteModel(
      {required this.audioFile,
      required this.description,
      this.stepNumber = 0,
      this.translation = "",
      this.isSelected: false,
      this.isStepNote: false,
      this.isMultiSelected: false,
      this.stepDescription: "",
      this.transcriptState: NoteModelTranscriptState.waiting,
      this.serverState: NoteModelServerState.unsent}) {
    this.id = DateTime.now().millisecondsSinceEpoch.toString();
    this.timeStamp = "?";
    this.isImage;
    this.wordTimestamps = [];
  }
  NoteModel.fromXML(
      String description, bool isStep, int number, String? stepDescription);
  NoteModel.fromJson(Map<String, dynamic> json) {
    audioFile = json['audioFile'];
    description = json['description'];
    translation = json['translation'];
    isImage = json['isImage'];
    stepNumber = json['stepNumber'];
    audioLength = json['audioLength'];
    isSelected = json['isSelected'];
    isStepNote = json['isStepNote'];
    wordTimestamps = json['wordTimestamps'];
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
  /* {"audioFile":"/storage/emulated/0/Android/data/com.elementa.elementaapp/files/recording_1638490941.wav","confidence":0.8,"description":"Just a normal note, nothing special.","id":-1,"isStep":false},*/
  NoteModel.fromNativeJson(Map<String, dynamic> json) {
    audioFile = json['audioFile'];
    description = json['description'];
    translation = json['translation'];
    stepNumber = json['stepNumber'];
    audioLength = json['audioLength'];
    isSelected = false; //@TODO: add isSelected to native object
    isStepNote = json['isStepNote'];
    stepDescription = description;
    id = json['id'];
    timeStamp = json['timeStamp'];
    wordTimestamps = json['wordTimestamps'];
  }
  NoteModel.fromImage(String imgPath) {
    audioFile = imgPath;
    description = "This is an Image Note.";
    isImage = true;
    transcriptState = NoteModelTranscriptState.done;
    timeStamp = DateTime.now().toString().substring(0, 16).replaceAll("T", " ");
  }
  Map<String, dynamic> toJson() {
    return {
      "audioFile": this.audioFile,
      "audioLength": this.audioLength,
      "description": description,
      "translation": translation,
      "stepNumber": stepNumber,
      "isSelected": isSelected,
      "isStepNote": isStepNote,
      "isImage": isImage,
      "wordTimestamps": wordTimestamps,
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
      "isSelected": isSelected,
      "isImage": isImage,
      "wordTimestamps": wordTimestamps,
      "isStepNote": isStepNote,
      "id": id,
      "timeStamp": timeStamp,
    };
  }

  toServer(descriptions) {
    String noteDescription = descriptions.toString();
    return {"contents": noteDescription};
  }

  elabFormatting() {
    String noteDescription = "";
    if (isStepNote) {
      noteDescription += "Step note taken for step  ${stepNumber + 1}\n";
      noteDescription += "$stepDescription\n\n";
    }
    noteDescription +=
        "Taken at: ${timeStamp.substring(0, 16).replaceAll("T", " ")}\n";
    noteDescription += "Note:\n";
    noteDescription += description;
    noteDescription += translation;
    noteDescription += "\n";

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
      rspaceResult += "<p> Elementa Note ";
      rspaceResult += noteNr;
      rspaceResult += " : ";
      rspaceResult += descriptions[i];
      rspaceResult += " ||</p> ";
    }

    return rspaceResult;
  }
}
