class TableModel {
  String name = "Unnamed table";
  bool isReadOnly = false;
  List<int> selectedCell = [0,0];
  List<List> cellData = [];

  TableModel({
    required this.name,
    required this.isReadOnly,
    required this.cellData,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['selectedCell'] = this.selectedCell;
    data['isReadOnly'] = this.isReadOnly;
    data['name'] = this.name;
    data['cellData'] = this.cellData;
    return data;
  }
}
