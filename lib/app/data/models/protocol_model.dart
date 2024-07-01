class ProtocolModel {
  List<String> descriptions = [""];
  String name = "Unnamed Protocol";
  dynamic containerID =
      null; //Used by LabFolder to identify data element within entryID==expJournalID
  dynamic expJournalID = "";
  dynamic id = "";
  int selectedProtocolStep = -1;
  List<dynamic> stepIDs = [];
  ProtocolModel({
    required this.descriptions
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['descriptions'] = this.descriptions;
    return data;
  }
}
