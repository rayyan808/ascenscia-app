import 'package:ascenscia/app/data/models/protocol_step_model.dart';

class ProtocolModel {
  List<ProtocolStepModel> descriptions;
  String name;
  dynamic
      containerID; // Identifier for LabFolder data element within entryID==expJournalID
  dynamic expJournalID;
  dynamic id;
  int selectedProtocolStep;
  int selectedProtocolSubStep;
  List<dynamic> stepIDs;
  bool hasCorrectProtocolStructure;

  ProtocolModel({
    required this.descriptions,
    this.name = "Unnamed Protocol",
    this.containerID,
    this.expJournalID = "",
    this.id = "",
    this.selectedProtocolStep = -1,
    this.selectedProtocolSubStep = 0,
    this.stepIDs = const [],
    this.hasCorrectProtocolStructure = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'descriptions': descriptions.map((e) => e.toJson()).toList(),
      'name': name,
      'containerID': containerID,
      'expJournalID': expJournalID,
      'id': id,
      'selectedProtocolStep': selectedProtocolStep,
      'stepIDs': stepIDs,
      'hasCorrectProtocolStructure': hasCorrectProtocolStructure,
    };
  }

  factory ProtocolModel.fromJson(Map<String, dynamic> json) {
    return ProtocolModel(
      descriptions: (json['descriptions'] as List)
          .map((e) => ProtocolStepModel.fromJson(e))
          .toList(),
      name: json['name'] ?? "Unnamed Protocol",
      containerID: json['containerID'],
      expJournalID: json['expJournalID'] ?? "",
      id: json['id'] ?? "",
      selectedProtocolStep: json['selectedProtocolStep'] ?? -1,
      selectedProtocolSubStep: json['selectedProtocolSubStep'] ?? 0,
      stepIDs: List<dynamic>.from(json['stepIDs'] ?? []),
      hasCorrectProtocolStructure: json['hasCorrectProtocolStructure'] ?? true,
    );
  }
  /*static ProtocolModel fromJson(Map<String, dynamic> json) {
    return ProtocolModel(
      descriptions: List<ProtocolStepModel>.from(json['descriptions']),
    )
      ..name = json['name']
      ..containerID = json['containerID']
      ..expJournalID = json['expJournalID']
      ..id = json['id']
      ..selectedProtocolStep = json['selectedProtocolStep'];
  }*/
}
