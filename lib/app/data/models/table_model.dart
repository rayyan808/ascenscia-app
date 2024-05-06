class TableModel {
  String name = "Unnamed table";
  bool isReadOnly = false;
  int matrixPointer = 0;
  int numberOfColumns;
  int numberOfRows;
  List<dynamic> matrix;
  TableModel(
      {required this.name,
      required this.isReadOnly,
      required this.matrix,
      required this.numberOfColumns,
      required this.numberOfRows});

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['matrixPointer'] = this.matrixPointer;
    data['isReadOnly'] = this.isReadOnly;
    data['name'] = this.name;
    data['matrix'] = this.matrix;
    return data;
  }
}
