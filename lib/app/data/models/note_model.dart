import 'package:elementa/app/app_enum.dart';

class NoteModel {
  String description = "intial";
  String audioFile = "initial";
  String confidence = "initial";
  String id = "initial";
  bool isSelected = false;
  bool isStepNote = false;
  int stepNumber = 0;
  String stepDescription = "";
  NoteModelTranscriptState transcriptState = NoteModelTranscriptState.done;
  NoteModelServerState serverState = NoteModelServerState.unsent;
  NoteModel(
      {required this.audioFile,
      required this.description,
        this.confidence: "",
      this.stepNumber = 0,
      this.isSelected: false,
      this.isStepNote: false,
      this.stepDescription: "",
      this.transcriptState: NoteModelTranscriptState.waiting,
      this.serverState: NoteModelServerState.unsent}) {
    id = DateTime.now().millisecondsSinceEpoch.toString();
  }

  NoteModel.fromJson(Map<String, dynamic> json) {
    audioFile = json['audioFile'];
    description = json['description'];
    confidence = json['confidence'];
    stepNumber = json['stepNumber'];
    isSelected = json['isSelected'];
    isStepNote = json['isStepNote'];
    stepDescription = json['stepDescription'];
    transcriptState = (json['transcriptState'] != null
        ? NoteModelTranscriptState.values.elementAt(json['transcriptState'])
        : null)!;
    serverState = (json['serverState'] != null
        ? NoteModelServerState.values.elementAt(json['serverState'])
        : null)!;
    id = json['id'];
  }

  Map<String, dynamic> toJson() {
    return {
      "audioFile": this.audioFile,
      "description": description,
      "confidence": confidence,
      "stepNumber": stepNumber,
      "isSelected": isSelected,
      "isStepNote": isStepNote,
      "stepDescription": stepDescription,
      "transcriptState": transcriptState.index,
      "serverState": serverState.index,
      "id": id
    };
  }

  toServer() {
    String noteDescription = "";
    if (isStepNote) {
      noteDescription += "Original step ${stepNumber + 1}\n";
      noteDescription += "$stepDescription\n\n";
    }
    noteDescription += "Note:\n";
    noteDescription += description;

    return {"contents": noteDescription};
  }
}
