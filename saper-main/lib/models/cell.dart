class Cell {
  const Cell({
    required this.row,
    required this.column,
    this.hasMine = false,
    this.isOpen = false,
    this.isFlagged = false,
    this.adjacentMines = 0,
  });

  factory Cell.fromJson(Map<String, dynamic> json) {
    return Cell(
      row: json['row'] as int,
      column: json['column'] as int,
      hasMine: json['hasMine'] as bool,
      isOpen: json['isOpen'] as bool,
      isFlagged: json['isFlagged'] as bool,
      adjacentMines: json['adjacentMines'] as int,
    );
  }

  final int row;
  final int column;
  final bool hasMine;
  final bool isOpen;
  final bool isFlagged;
  final int adjacentMines;

  Cell copyWith({
    bool? hasMine,
    bool? isOpen,
    bool? isFlagged,
    int? adjacentMines,
  }) {
    return Cell(
      row: row,
      column: column,
      hasMine: hasMine ?? this.hasMine,
      isOpen: isOpen ?? this.isOpen,
      isFlagged: isFlagged ?? this.isFlagged,
      adjacentMines: adjacentMines ?? this.adjacentMines,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'row': row,
      'column': column,
      'hasMine': hasMine,
      'isOpen': isOpen,
      'isFlagged': isFlagged,
      'adjacentMines': adjacentMines,
    };
  }
}
