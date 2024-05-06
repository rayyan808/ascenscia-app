//enum VerticalDirection { upwards, downwards }
//These enums are incase of independent axis movement
//enum HorizontalDirection { left, right }

enum Direction { upwards, downwards, left, right }

class TableModel {
  String name = "Unnamed table";
  bool isReadOnly = false;
  int matrixPointer = 0;
  int numberOfColumns;
  int numberOfRows;
  List<dynamic> matrix;
  List<dynamic> activeMatrix =
      []; //sub-matrix used for selected cells i.e Fill in Mode
  Direction movementDirection = Direction.downwards; //Default to downwards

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

  List<List<dynamic>> getRows() {
    List<List<dynamic>> rows = [];
    for (int i = 0; i < numberOfRows; i++) {
      rows.add(matrix.take(numberOfColumns).toList());
    }
    return rows;
  }

  /* Moves the Pointer based off the directional settings. */
  //@TODO: Should throw Table Specific Errors when out of bounds
  movePointer() {
    switch (movementDirection) {
      case Direction.upwards:
        var displacement = matrixPointer - numberOfRows;
        matrixPointer = displacement >= 0 ? displacement : matrixPointer;
        //How should we notify user in case of restricted movement
        break;
      case Direction.downwards:
        matrixPointer = (matrixPointer + numberOfRows) % numberOfColumns;
        break;
      case Direction.left:
        matrixPointer = (matrixPointer + 1) % matrix.length;
        break;
      case Direction.right:
        var displacement = (matrixPointer - 1);
        matrixPointer = displacement >= 0 ? displacement : matrixPointer;
        break;
      default:
    }
  }
}
