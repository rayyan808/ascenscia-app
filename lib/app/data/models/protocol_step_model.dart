import 'package:ascenscia/app/data/models/table_model.dart';
import 'package:ascenscia/app/data/models/timer_model.dart';

class ProtocolStepModel {
  String textContent;
  TableModel? tableData;
  TimerModel? timerData;
  String action;

  ProtocolStepModel({
    required this.textContent,
    this.tableData,
    this.timerData,
    this.action = "",
  });

  Map<String, dynamic> toJson() {
    return {
      'textContent': textContent,
      'tableData': tableData?.toJson(),
      'timerData': timerData?.toJson(),
      'action': action,
    };
  }

  factory ProtocolStepModel.fromJson(Map<String, dynamic> json) {
    return ProtocolStepModel(
      textContent: json['textContent'] ?? "",
      tableData: json['tableData'] != null
          ? TableModel.fromJson(json['tableData'])
          : null,
      timerData: json['timerData'] != null
          ? TimerModel.fromJSON(json['timerData'])
          : null,
      action: json['action'] ?? "",
    );
  }
}
