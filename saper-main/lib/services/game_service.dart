import 'dart:math';

import '../models/cell.dart';
import '../models/difficulty.dart';
import '../models/enums.dart';
import '../models/game_move_result.dart';
import '../models/game_session.dart';
import '../models/minefield.dart';

class GameService {
  GameService({Random? random}) : _random = random ?? Random();

  final Random _random;

  GameSession createSession({
    required String userNickname,
    required Difficulty difficulty,
  }) {
    return GameSession.newGame(
      userNickname: userNickname,
      difficulty: difficulty,
    );
  }

  GameMoveResult openCell(GameSession session, int row, int column) {
    if (session.isFinished || !session.minefield.contains(row, column)) {
      return GameMoveResult(session: session);
    }

    var nextSession = session.status == GameStatus.notStarted
        ? session.copyWith(
            status: GameStatus.active,
            minefield: _generateMinefield(
              session.minefield,
              session.difficulty,
              row,
              column,
            ),
          )
        : session;

    final target = nextSession.minefield.cellAt(row, column);
    if (target.isOpen || target.isFlagged) {
      return GameMoveResult(session: nextSession);
    }

    if (target.hasMine) {
      final openedMinefield = nextSession.minefield.updateCell(
        target.copyWith(isOpen: true),
      );
      return GameMoveResult(
        session: nextSession.copyWith(
          minefield: openedMinefield,
          status: GameStatus.lost,
        ),
        message: 'Поражение',
      );
    }

    final opened = <String, Cell>{};
    final minefield = _openSafeArea(nextSession.minefield, row, column, opened);
    nextSession = nextSession.copyWith(minefield: minefield);

    if (_hasWon(nextSession)) {
      nextSession = nextSession.copyWith(status: GameStatus.won);
    }

    return GameMoveResult(
      session: nextSession,
      openedCells: opened.length,
      message: nextSession.status == GameStatus.won ? 'Победа' : null,
    );
  }

  GameSession toggleFlag(GameSession session, int row, int column) {
    if (session.status == GameStatus.notStarted ||
        session.isFinished ||
        !session.minefield.contains(row, column)) {
      return session;
    }
    final cell = session.minefield.cellAt(row, column);
    if (cell.isOpen) {
      return session;
    }
    return session.copyWith(
      minefield: session.minefield.updateCell(
        cell.copyWith(isFlagged: !cell.isFlagged),
      ),
    );
  }

  GameSession setActionMode(GameSession session, ActionMode mode) {
    return session.copyWith(actionMode: mode);
  }

  GameSession updateDuration(GameSession session, int durationSeconds) {
    return session.copyWith(durationSeconds: durationSeconds);
  }

  Minefield _generateMinefield(
    Minefield minefield,
    Difficulty difficulty,
    int firstRow,
    int firstColumn,
  ) {
    final protected = <String>{_key(firstRow, firstColumn)};
    for (final neighbor in minefield.neighborsOf(firstRow, firstColumn)) {
      protected.add(_key(neighbor.row, neighbor.column));
    }

    var candidates = [
      for (final cell in minefield.allCells)
        if (!protected.contains(_key(cell.row, cell.column))) cell,
    ];
    if (candidates.length < difficulty.mineCount) {
      candidates = [
        for (final cell in minefield.allCells)
          if (cell.row != firstRow || cell.column != firstColumn) cell,
      ];
    }
    candidates.shuffle(_random);
    final mineKeys = candidates
        .take(difficulty.mineCount)
        .map((cell) => _key(cell.row, cell.column))
        .toSet();

    final cells = [
      for (var row = 0; row < minefield.rows; row++)
        [
          for (var column = 0; column < minefield.columns; column++)
            minefield
                .cellAt(row, column)
                .copyWith(hasMine: mineKeys.contains(_key(row, column))),
        ],
    ];

    var generated = minefield.copyWith(cells: cells, isGenerated: true);
    generated = _withAdjacentCounts(generated);
    return generated;
  }

  Minefield _withAdjacentCounts(Minefield minefield) {
    return minefield.copyWith(
      cells: [
        for (final row in minefield.cells)
          [
            for (final cell in row)
              cell.copyWith(
                adjacentMines: minefield
                    .neighborsOf(cell.row, cell.column)
                    .where((neighbor) => neighbor.hasMine)
                    .length,
              ),
          ],
      ],
    );
  }

  Minefield _openSafeArea(
    Minefield minefield,
    int row,
    int column,
    Map<String, Cell> opened,
  ) {
    var nextMinefield = minefield;
    final cell = nextMinefield.cellAt(row, column);
    if (cell.isOpen || cell.isFlagged || cell.hasMine) {
      return nextMinefield;
    }

    final openedCell = cell.copyWith(isOpen: true);
    opened[_key(row, column)] = openedCell;
    nextMinefield = nextMinefield.updateCell(openedCell);

    if (cell.adjacentMines != 0) {
      return nextMinefield;
    }

    for (final neighbor in nextMinefield.neighborsOf(row, column)) {
      if (!opened.containsKey(_key(neighbor.row, neighbor.column))) {
        nextMinefield = _openSafeArea(
          nextMinefield,
          neighbor.row,
          neighbor.column,
          opened,
        );
      }
    }
    return nextMinefield;
  }

  bool _hasWon(GameSession session) {
    return session.minefield.allCells.every(
      (cell) => cell.hasMine || cell.isOpen,
    );
  }

  String _key(int row, int column) => '$row:$column';
}
