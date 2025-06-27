import 'package:ascenscia/app/data/models/table_model.dart';

class ProtocolSubStepModel {
  String textContent;
  TableModel? tableData;
  List<int>? timer;
  String? changeValue;
  String action;

  ProtocolSubStepModel({
    required this.textContent,
    this.tableData,
    this.timer,
    this.changeValue,
    this.action = "",
  });

  Map<String, dynamic> toJson() {
    return {
      'textContent': textContent,
      'tableData': tableData?.toJson(),
      'timer' : timer,
      'changeValue': changeValue,
      'action': action,
    };
  }

  factory ProtocolSubStepModel.fromJson(Map<String, dynamic> json) {
    return ProtocolSubStepModel(
      textContent: json['textContent'] ?? "",
      tableData: json['tableData'] != null
          ? TableModel.fromJson(json['tableData'])
          : null,
      action: json['action'] ?? "",
      changeValue: json['changeValue'] ?? null,
     timer: json['timer'] != null
        ? List<int>.from(json['timer'] as List)
        : [],
    );
  }
}
