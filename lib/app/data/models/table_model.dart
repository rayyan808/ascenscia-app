import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/app_errors.dart';
import 'package:ascenscia/app/data/converters/Matrix.dart';
import 'package:flutter/foundation.dart';

// Helper class to track merged cell information
class MergedCellInfo {
  final int row;
  final int col;
  final int rowspan;
  final int colspan;
  final String value;
  final bool isHeader;

  MergedCellInfo({
    required this.row,
    required this.col,
    required this.rowspan,
    required this.colspan,
    required this.value,
    required this.isHeader,
  });

  Map<String, dynamic> toJson() {
    return {
      'row': row,
      'col': col,
      'rowspan': rowspan,
      'colspan': colspan,
      'value': value,
      'isHeader': isHeader,
    };
  }

  factory MergedCellInfo.fromJson(Map<String, dynamic> json) {
    return MergedCellInfo(
      row: json['row'] ?? 0,
      col: json['col'] ?? 0,
      rowspan: json['rowspan'] ?? 1,
      colspan: json['colspan'] ?? 1,
      value: json['value'] ?? '',
      isHeader: json['isHeader'] ?? false,
    );
  }
}

class TableModel {
  String name;
  bool isReadOnly;
  int matrixPointer;
  int numberOfColumns;
  int numberOfRows;
  dynamic elnReference;
  dynamic elnStepReference;
  List<List<dynamic>> matrix;
  List<List<dynamic>>? cellTypes;
  List<int> activeIndices; // Selected cells for fill mode
  List<int> changedCells;
  int indexPointer;
  String currentRowName;
  String currentColumnName;
  Direction movementDirection;
  TableModelServerState serverState;
  bool? isExcel;
  int? protocolNumber;
  List<MergedCellInfo>? mergedCells; // Store merged cell information

  TableModel({
    this.name = "Unnamed table",
    this.isReadOnly = false,
    this.matrixPointer = 0,
    required this.numberOfColumns,
    required this.numberOfRows,
    required this.matrix,
    this.elnReference,
    this.cellTypes,
    this.elnStepReference,
    this.activeIndices = const [],
    this.changedCells = const [],
    this.indexPointer = 0,
    this.currentRowName = "Unassigned Row",
    this.currentColumnName = "Unassigned Column",
    this.movementDirection = Direction.downwards,
    this.serverState = TableModelServerState.unsent,
    this.isExcel,
    this.protocolNumber,
    this.mergedCells,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'isReadOnly': isReadOnly,
      'matrixPointer': matrixPointer,
      'numberOfColumns': numberOfColumns,
      'numberOfRows': numberOfRows,
      'elnReference': elnReference,
      'elnStepReference': elnStepReference,
      'matrix': matrix,
      'activeIndices': activeIndices,
      'changedCells': changedCells,
      'indexPointer': indexPointer,
      'currentRowName': currentRowName,
      'currentColumnName': currentColumnName,
      'movementDirection': movementDirection.toString(),
      'serverState': serverState.toString(),
      'isExcel': isExcel,
      'protocolNumber': protocolNumber,
      'mergedCells': mergedCells?.map((cell) => cell.toJson()).toList(),
    };
  }

  factory TableModel.fromJson(Map<String, dynamic> json) {
    return TableModel(
        name: json['name'] ?? "Unnamed table",
        isReadOnly: json['isReadOnly'] ?? false,
        matrixPointer: json['matrixPointer'] ?? 0,
        numberOfColumns: json['numberOfColumns'] ?? 1,
        numberOfRows: json['numberOfRows'] ?? 1,
        elnReference: json['elnReference'],
        protocolNumber: json['protocolNumber'],
        elnStepReference: json['elnStepReference'],
        matrix: List<List<dynamic>>.from(
            json['matrix'] ?? []), // Assumes a valid 2D list structure
        activeIndices: List<int>.from(json['activeIndices'] ?? []),
        changedCells: List<int>.from(json['changedCells'] ?? []),
        indexPointer: json['indexPointer'] ?? 0,
        currentRowName: json['currentRowName'] ?? "Unassigned Row",
        currentColumnName: json['currentColumnName'] ?? "Unassigned Column",
        movementDirection: Direction.values.firstWhere(
          (e) => e.toString() == json['movementDirection'],
          orElse: () => Direction.downwards,
        ),
        serverState: TableModelServerState.values.firstWhere(
          (e) => e.toString() == json['serverState'],
          orElse: () => TableModelServerState.unsent,
        ),
        isExcel: json['isExcel'] ?? false,
        mergedCells: (json['mergedCells'] as List<dynamic>?)
            ?.map((cell) => MergedCellInfo.fromJson(cell))
            .toList());
  }

  List<List<dynamic>> getRows() {
    List<List<dynamic>> rows = [];
    for (int i = 0; i < numberOfRows; i++) {
      rows.add(matrix[i].take(numberOfColumns).toList());
    }
    return rows;
  }

  void selectCells(List<Coordinate> coordinates) {
    activeIndices = coordinates
        .map((coord) => (coord.x * numberOfColumns) + coord.y)
        .toList();
    debugPrint("Selected Indices updated.");
  }

  void setMatrixValue(dynamic value) {
    if (matrixPointer >= 0 && matrixPointer < matrix.length) {
      matrix[matrixPointer] = value;
    }
  }

  void setMatrix(List<List<dynamic>> table) {
    matrix = table;
  }

  void traverseSelectedMatrix() {
    if (indexPointer + 1 >= activeIndices.length) {
      throw SelectedTableMovementException();
    }
    indexPointer++;
    matrixPointer = activeIndices[indexPointer];
  }

  void traverseMatrix() {
    var displacement;
    switch (movementDirection) {
      case Direction.upwards:
        displacement = matrixPointer - numberOfColumns;
        if (displacement < 0)
          throw MatrixMovementException("Reached top boundary.");
        break;
      case Direction.downwards:
        displacement = matrixPointer + numberOfColumns;
        if (displacement >= matrix.length)
          throw MatrixMovementException("Reached bottom boundary.");
        break;
      case Direction.left:
        displacement = matrixPointer - 1;
        if (displacement < 0 ||
            displacement % numberOfColumns == numberOfColumns - 1)
          throw MatrixMovementException("Reached left boundary.");
        break;
      case Direction.right:
        displacement = matrixPointer + 1;
        if (displacement % numberOfColumns == 0)
          throw MatrixMovementException("Reached right boundary.");
        break;
    }
    matrixPointer = displacement;
  }

  void traverseBackMatrix() {
    var displacement;
    switch (movementDirection) {
      case Direction.downwards:
        displacement = matrixPointer - numberOfColumns;
        if (displacement < 0)
          throw MatrixMovementException("Reached top boundary.");
        break;
      case Direction.upwards:
        displacement = matrixPointer + numberOfColumns;
        if (displacement >= matrix.length)
          throw MatrixMovementException("Reached bottom boundary.");
        break;
      case Direction.right:
        displacement = matrixPointer - 1;
        if (displacement < 0 ||
            displacement % numberOfColumns == numberOfColumns - 1)
          throw MatrixMovementException("Reached left boundary.");
        break;
      case Direction.left:
        displacement = matrixPointer + 1;
        if (displacement % numberOfColumns == 0)
          throw MatrixMovementException("Reached right boundary.");
        break;
    }
    matrixPointer = displacement;
  }
}
