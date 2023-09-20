import 'package:ascenscia/app/data/models/protocol_model.dart';

class NestedProtocolsModel {
  String name = "";
  String expJournalID = "";

  NestedProtocolsModel({
    required this.name,
    required this.expJournalID
  });

  NestedProtocolsModel.fromJson(Map<String, dynamic> json) {
    name = json['sectionHeader'];
    expJournalID = json['expJournalID'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['name'] = this.name;
    data['expJournalID'] = this.expJournalID;
    return data;
  }
}
