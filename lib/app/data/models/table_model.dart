import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/app_errors.dart';
import 'package:ascenscia/app/data/converters/Matrix.dart';
import 'package:flutter/foundation.dart';

class TableModel {
  String name = "Unnamed table";
  bool isReadOnly = false;
  int matrixPointer = 0;
  int numberOfColumns;
  int numberOfRows;
  dynamic elnReference;
  List<List<dynamic>> matrix;
  List<int> activeIndices = []; //used for selected cells i.e Fill in Mode
  List<int> changedCells = [];
  int indexPointer = 0;
  String currentRowName = "Unassigned Row";
  String currentColumnName = "Unassigned Column";
  Direction movementDirection = Direction.downwards; //Default to downwards
  TableModelServerState serverState = TableModelServerState.unsent;
  dynamic elnStepReference;

  TableModel(
      {required this.name,
      required this.isReadOnly,
      required this.matrix,
      required this.numberOfColumns,
      required this.numberOfRows,
      required this.serverState,
      this.elnReference,
      this.elnStepReference});

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'isReadOnly': isReadOnly,
      'matrixPointer': matrixPointer,
      'numberOfColumns': numberOfColumns,
      'numberOfRows': numberOfRows,
      'matrix': matrix,
      'activeIndices': activeIndices,
      'indexPointer': indexPointer,
      'currentRowName': currentRowName,
      'currentColumnName': currentColumnName,
      'movementDirection': movementDirection.index,
      'serverState': serverState
    };
  }

  static TableModel fromJson(Map<String, dynamic> json) {
    return TableModel(
      name: json['name'],
      isReadOnly: json['isReadOnly'],
      matrix: List<List<dynamic>>.from(json['matrix']),
      numberOfColumns: json['numberOfColumns'],
      numberOfRows: json['numberOfRows'],
      serverState: json['serverState'],
    )
      ..matrixPointer = json['matrixPointer']
      ..activeIndices = List<int>.from(json['activeIndices'])
      ..indexPointer = json['indexPointer']
      ..currentRowName = json['currentRowName']
      ..currentColumnName = json['currentColumnName']
      ..movementDirection = Direction.values[json['movementDirection']];
  }

  selectCells(List<Coordinate> coordinates) {
    activeIndices =
        coordinates.map((coord) => (coord.x + numberOfRows) + coord.y).toList();
    debugPrint("Selected Indices updated.");
  }

  setMatrixValue(dynamic value) {
    matrix[matrixPointer] = value;
  }

  setMatrix(List<List<dynamic>> table) {
    this.matrix = table;
  }

  traverseSelectedMatrix() {
    if (indexPointer + 1 > activeIndices.length) {
      throw SelectedTableMovementException();
    }
    indexPointer++;
    matrixPointer = activeIndices[indexPointer];
  }

  /* Moves the Pointer based off the directional settings.
  If there are active indices */
  traverseMatrix() {
    var displacement;
    //Update the Row name and Column Name after each movement
    //M = Rows
    //N = Columns
    //(i * Rows) + j
    /**
     * If we want to move down a row in the matrix, we add M
     * If we want to move UP a row in the matrix, we minus M
     * If we want to move LEFT, we 
     */
    switch (movementDirection) {
      case Direction.upwards:
        displacement = matrixPointer - numberOfRows;
        if (displacement < 0)
          throw MatrixMovementException(
              "No more cells in the upward direction");
        break;
      case Direction.downwards:
        displacement = matrixPointer + numberOfRows;
        if (displacement > numberOfColumns)
          throw MatrixMovementException(
              "No more cells in the downwards direction");
        break;
      case Direction.left:
        displacement = matrixPointer + 1;
        if (displacement > matrix.length - 1)
          throw MatrixMovementException("No more cells in the left direction");
        break;
      case Direction.right:
        displacement = (matrixPointer - 1);
        if (displacement < 0)
          throw MatrixMovementException("No more cells in the right direction");
        break;
    }
    matrixPointer = displacement;
  }

  //Opposite of traverseMatrix
  traverseBackMatrix() {
    var displacement;
    switch (movementDirection) {
      case Direction.downwards:
        displacement = matrixPointer - numberOfRows;
        if (displacement < 0)
          throw MatrixMovementException(
              "No more cells in the upward direction");
        break;
      case Direction.upwards:
        displacement = matrixPointer + numberOfRows;
        if (displacement > numberOfColumns)
          throw MatrixMovementException(
              "No more cells in the downwards direction");
        break;
      case Direction.right:
        displacement = matrixPointer + 1;
        if (displacement > matrix.length - 1)
          throw MatrixMovementException("No more cells in the left direction");
        break;
      case Direction.left:
        displacement = (matrixPointer - 1);
        if (displacement < 0)
          throw MatrixMovementException("No more cells in the right direction");
        break;
    }
    matrixPointer = displacement;
  }
}
