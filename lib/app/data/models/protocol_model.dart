class ProtocolModel {
  List<String> descriptions = [""];
  String name = "Unnamed Protocol";
  dynamic
      containerID; // Used by LabFolder to identify data element within entryID==expJournalID
  dynamic expJournalID = "";
  dynamic id = "";
  int selectedProtocolStep = -1;

  ProtocolModel({
    required this.descriptions,
  });

  Map<String, dynamic> toJson() {
    return {
      'descriptions': descriptions,
      'name': name,
      'containerID': containerID,
      'expJournalID': expJournalID,
      'id': id,
      'selectedProtocolStep': selectedProtocolStep,
    };
  }

  static ProtocolModel fromJson(Map<String, dynamic> json) {
    return ProtocolModel(
      descriptions: List<String>.from(json['descriptions']),
    )
      ..name = json['name']
      ..containerID = json['containerID']
      ..expJournalID = json['expJournalID']
      ..id = json['id']
      ..selectedProtocolStep = json['selectedProtocolStep'];
  }
}
