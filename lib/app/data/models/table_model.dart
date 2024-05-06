import 'package:ascenscia/app/app_errors.dart';
import 'package:ascenscia/app/data/converters/Matrix.dart';
import 'package:flutter/foundation.dart';

class TableModel {
  String name = "Unnamed table";
  bool isReadOnly = false;
  int matrixPointer = 0;
  int numberOfColumns;
  int numberOfRows;
  List<dynamic> matrix;
  List<int> activeIndices = []; //used for selected cells i.e Fill in Mode
  int indexPointer = 0;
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

  selectCells(List<Coordinate> coordinates) {
    activeIndices =
        coordinates.map((coord) => (coord.x + numberOfRows) + coord.y).toList();
    debugPrint("Selected Indices updated.");
  }

  setCurrentCellValue(dynamic value) {
    matrix[matrixPointer] = value;
  }

  traverseSelectedMatrix() {
    if (indexPointer + 1 > activeIndices.length) {
      throw SelectedTableMovementException();
    }
    indexPointer++;
    matrixPointer = activeIndices[indexPointer];
  }

  /* Moves the Pointer based off the directional settings.
  If there are active indices,  */
  //@TODO: Should throw Table Specific Errors when out of bounds
  traverseMatrix() {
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
