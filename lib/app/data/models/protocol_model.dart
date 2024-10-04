
import 'package:ascenscia/app/data/models/protocol_step_model.dart';

class ProtocolModel {
  List<ProtocolStepModel> descriptions = [];
  String name = "Unnamed Protocol";
  dynamic containerID =
      null; //Used by LabFolder to identify data element within entryID==expJournalID
  dynamic expJournalID = "";
  dynamic id = "";
  int selectedProtocolStep = -1;
  List<dynamic> stepIDs = [];
  bool hasCorrectProtocolStructure = true;
  ProtocolModel({
    required this.descriptions
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['descriptions'] = descriptions.map((e) => e.toJson()).toList();
    return data;
  }
}
