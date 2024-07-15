import 'package:ascenscia/app/data/models/table_model.dart';

class ProtocolStepModel {
  String textContent = "";
  TableModel tableData = TableModel(name: '', isReadOnly: false, matrix: [], numberOfColumns: 0, numberOfRows: 0);
  String action = "";

  ProtocolStepModel({
    required this.textContent,
  });

  Map<String, dynamic> toJson() {
    // Assuming you don't need to include `table` and `action` in JSON
    return {
      'textContent': textContent,
    };
  }
}