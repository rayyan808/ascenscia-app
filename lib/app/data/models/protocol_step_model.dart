import 'package:ascenscia/app/data/models/protocol_sub_step_model.dart';
import 'package:ascenscia/app/data/models/table_model.dart';

class ProtocolStepModel {
  String textContent;
  List<ProtocolSubStepModel>? substeps;
  TableModel? tableData;
  List<int>? timer;
  String? changeValue;
  String action;

  ProtocolStepModel({
    required this.textContent,
    this.tableData,
    this.substeps,
    this.timer,
    this.changeValue,
    this.action = "",
  });

  Map<String, dynamic> toJson() {
    return {
      'substeps': substeps?.map((s) => s.toJson()).toList(),
      'textContent': textContent,
      'tableData': tableData?.toJson(),
      'timer' : timer,
      'changeValue': changeValue,
      'action': action,
    };
  }

  factory ProtocolStepModel.fromJson(Map<String, dynamic> json) {
    return ProtocolStepModel(
      textContent: json['textContent'] ?? "",
      tableData: json['tableData'] != null
          ? TableModel.fromJson(json['tableData'])
          : null,
      substeps: (json['substeps'] as List<dynamic>?)
          ?.map((e) =>
              ProtocolSubStepModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [],
      action: json['action'] ?? "",
      changeValue: json['changeValue'] ?? null,
     timer: json['timer'] != null
        ? List<int>.from(json['timer'] as List)
        : [],
    );
  }
}
