import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/models/table_model.dart';

class ProtocolStepModel {
  String textContent = "";
  TableModel tableData = TableModel(
      name: '',
      isReadOnly: false,
      matrix: [],
      numberOfColumns: 0,
      numberOfRows: 0,
      serverState: TableModelServerState.unsent);
  ProtocolStepTimer? protocolStepTimer;
  String action = "";

  ProtocolStepModel({
    required this.textContent,
    this.protocolStepTimer,
  });

  Map<String, dynamic> toJson() {
    // Assuming you don't need to include `table` and `action` in JSON
    return {
      'textContent': textContent,
    };
  }
}

class ProtocolStepTimer {
  String? hours;
  String? minutes;
  String? seconds;

  ProtocolStepTimer({this.hours, this.minutes, this.seconds});
}
