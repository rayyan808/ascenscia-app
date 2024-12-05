import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/models/table_model.dart';

class ProtocolStepModel {
  String textContent;
  TableModel? tableData;
  String action;

  ProtocolStepModel({
    required this.textContent,
    this.tableData,
    this.action = "",
  });

  Map<String, dynamic> toJson() {
    return {
      'textContent': textContent,
      'tableData': tableData?.toJson(),
      'action': action,
    };
  }

  factory ProtocolStepModel.fromJson(Map<String, dynamic> json) {
    return ProtocolStepModel(
      textContent: json['textContent'] ?? "",
      tableData: json['tableData'] != null
          ? TableModel.fromJson(json['tableData'])
          : null,
      action: json['action'] ?? "",
    );
  }
}
