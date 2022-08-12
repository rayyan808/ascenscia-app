class ProtocolModel {
  List<String> descriptions = [""];
  String name = "Unnamed Protocol";
  dynamic expJournalID = "";
  ProtocolModel({
    required this.descriptions,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['description'] = this.descriptions;
    return data;
  }
}
