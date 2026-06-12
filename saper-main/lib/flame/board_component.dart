import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';

import '../models/game_session.dart';
import 'board_palette.dart';
import 'cell_component.dart';

class BoardComponent extends PositionComponent with TapCallbacks {
  BoardComponent({
    required this.session,
    required this.cellSize,
    required this.onCellTap,
    required this.palette,
  }) : super(
         size: Vector2(
           session.minefield.columns * cellSize,
           session.minefield.rows * cellSize,
         ),
       );

  GameSession session;
  double cellSize;
  final void Function(int row, int column) onCellTap;
  BoardPalette palette;
  final Map<String, CellComponent> _cells = {};

  @override
  Future<void> onLoad() async {
    _rebuildCells();
  }

  void _rebuildCells() {
    removeAll(children);
    _cells.clear();
    final style = TextStyle(
      color: palette.textColor,
      fontSize: cellSize * 0.55,
      fontWeight: FontWeight.w700,
    );
    for (final cell in session.minefield.allCells) {
      final component = CellComponent(
        cell: cell,
        position: Vector2(cell.column * cellSize, cell.row * cellSize),
        size: cellSize,
        textStyle: style,
        palette: palette,
      );
      _cells[_key(cell.row, cell.column)] = component;
      add(component);
    }
  }

  void updateBoard(
    GameSession nextSession,
    double nextCellSize,
    BoardPalette nextPalette,
  ) {
    final dimensionsChanged =
        nextSession.minefield.rows != session.minefield.rows ||
        nextSession.minefield.columns != session.minefield.columns;
    final cellSizeChanged = nextCellSize != cellSize;
    session = nextSession;
    cellSize = nextCellSize;
    palette = nextPalette;
    size = Vector2(
      session.minefield.columns * cellSize,
      session.minefield.rows * cellSize,
    );
    if (dimensionsChanged || cellSizeChanged || _cells.isEmpty) {
      _rebuildCells();
      return;
    }

    final style = TextStyle(
      color: palette.textColor,
      fontSize: cellSize * 0.55,
      fontWeight: FontWeight.w700,
    );
    for (final cell in session.minefield.allCells) {
      final component = _cells[_key(cell.row, cell.column)];
      component?.updateCell(
        nextCell: cell,
        nextSize: cellSize,
        nextTextStyle: style,
        nextPalette: palette,
      );
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    final column = (event.localPosition.x / cellSize).floor();
    final row = (event.localPosition.y / cellSize).floor();
    if (session.minefield.contains(row, column)) {
      onCellTap(row, column);
    }
  }

  String _key(int row, int column) => '$row:$column';
}
