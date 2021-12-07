import 'package:elementa/app/app_enum.dart';

class NoteModel {
  //@TODO: Refactor attributes, Rami has alot of useless bullshit/repetition in here
  String description = "intial";
  String audioFile = "initial";
  double confidence = 0;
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
      required this.confidence,
      this.stepNumber = 0,
      this.isSelected: false,
      this.isStepNote: false,
      this.stepDescription: "",
      this.transcriptState: NoteModelTranscriptState.waiting,
      this.serverState: NoteModelServerState.unsent}) {
    id = DateTime.now().millisecondsSinceEpoch.toString();
  }
  NoteModel.fromXML(String description, bool isStep, int number, String? stepDescription);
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
  /* {"audioFile":"/storage/emulated/0/Android/data/com.elementa.elementaapp/files/recording_1638490941.wav","confidence":0.8,"description":"Just a normal note, nothing special.","id":-1,"isStep":false},*/
  NoteModel.fromNativeJson(Map<String, dynamic> json) {
    //TODO: Lirry check this out, everything is fine uptil here. It wont read this json properly
    print("[NOTE MODEL] GOT: $json");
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
  Map<String, dynamic> toNativeJson() {
     return {
      "audioFile": this.audioFile,
      "description": description,
      "confidence": confidence,
      "stepNumber": stepNumber,
      "isSelected": isSelected,
      "isStepNote": isStepNote,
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
