class Coordinate {
  final int x;
  final int y;

  Coordinate(this.x, this.y);
}

//enum VerticalDirection { upwards, downwards }
//These enums are incase of independent axis movement
//enum HorizontalDirection { left, right }
enum Direction { upwards, downwards, left, right }
