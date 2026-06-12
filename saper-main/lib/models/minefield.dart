import 'cell.dart';
import 'difficulty.dart';

class Minefield {
  const Minefield({
    required this.rows,
    required this.columns,
    required this.cells,
    required this.isGenerated,
  });

  factory Minefield.empty(Difficulty difficulty) {
    return Minefield(
      rows: difficulty.rows,
      columns: difficulty.columns,
      isGenerated: false,
      cells: [
        for (var row = 0; row < difficulty.rows; row++)
          [
            for (var column = 0; column < difficulty.columns; column++)
              Cell(row: row, column: column),
          ],
      ],
    );
  }

  factory Minefield.fromJson(Map<String, dynamic> json) {
    return Minefield(
      rows: json['rows'] as int,
      columns: json['columns'] as int,
      isGenerated: json['isGenerated'] as bool,
      cells: (json['cells'] as List)
          .map(
            (row) => (row as List)
                .map(
                  (cell) =>
                      Cell.fromJson(Map<String, dynamic>.from(cell as Map)),
                )
                .toList(),
          )
          .toList(),
    );
  }

  final int rows;
  final int columns;
  final List<List<Cell>> cells;
  final bool isGenerated;

  Iterable<Cell> get allCells sync* {
    for (final row in cells) {
      yield* row;
    }
  }

  Cell cellAt(int row, int column) => cells[row][column];

  bool contains(int row, int column) {
    return row >= 0 && row < rows && column >= 0 && column < columns;
  }

  Iterable<Cell> neighborsOf(int row, int column) sync* {
    for (var rowOffset = -1; rowOffset <= 1; rowOffset++) {
      for (var columnOffset = -1; columnOffset <= 1; columnOffset++) {
        if (rowOffset == 0 && columnOffset == 0) {
          continue;
        }
        final nextRow = row + rowOffset;
        final nextColumn = column + columnOffset;
        if (contains(nextRow, nextColumn)) {
          yield cellAt(nextRow, nextColumn);
        }
      }
    }
  }

  Minefield updateCell(Cell updatedCell) {
    return copyWith(
      cells: [
        for (final row in cells)
          [
            for (final cell in row)
              if (cell.row == updatedCell.row &&
                  cell.column == updatedCell.column)
                updatedCell
              else
                cell,
          ],
      ],
    );
  }

  Minefield copyWith({List<List<Cell>>? cells, bool? isGenerated}) {
    return Minefield(
      rows: rows,
      columns: columns,
      cells: cells ?? this.cells,
      isGenerated: isGenerated ?? this.isGenerated,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rows': rows,
      'columns': columns,
      'isGenerated': isGenerated,
      'cells': [
        for (final row in cells) [for (final cell in row) cell.toJson()],
      ],
    };
  }
}
