import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:saper/models/cell.dart';
import 'package:saper/models/difficulty.dart';
import 'package:saper/models/enums.dart';
import 'package:saper/models/game_session.dart';
import 'package:saper/models/minefield.dart';
import 'package:saper/models/save_state.dart';
import 'package:saper/models/statistics.dart';
import 'package:saper/models/user.dart';
import 'package:saper/services/game_service.dart';

void main() {
  group('User nickname validation', () {
    test('accepts letters with at least three symbols', () {
      expect(User.validateNickname('Анна').isValid, isTrue);
    });

    test('rejects short nicknames and digits', () {
      expect(User.validateNickname('Ян').isValid, isFalse);
      expect(User.validateNickname('Player1').isValid, isFalse);
    });
  });

  group('GameService', () {
    test('creates sessions with the required standard difficulty sizes', () {
      final service = GameService(random: Random(1));

      for (final difficulty in Difficulty.standard) {
        final session = service.createSession(
          userNickname: 'Anna',
          difficulty: difficulty,
        );

        expect(session.minefield.rows, difficulty.rows);
        expect(session.minefield.columns, difficulty.columns);
        expect(session.minefield.allCells.length, difficulty.cellCount);
        expect(session.minefield.isGenerated, isFalse);
      }
    });

    test('generates the required mine count for every difficulty', () {
      final service = GameService(random: Random(1));

      for (final difficulty in Difficulty.standard) {
        final session = service.createSession(
          userNickname: 'Anna',
          difficulty: difficulty,
        );

        final generated = service.openCell(session, 0, 0).session;

        expect(generated.minefield.isGenerated, isTrue);
        expect(
          generated.minefield.allCells.where((cell) => cell.hasMine).length,
          difficulty.mineCount,
        );
        expect(generated.minefield.cellAt(0, 0).hasMine, isFalse);
      }
    });

    test('keeps the first click and its neighbors safe when possible', () {
      final service = GameService(random: Random(1));
      final session = service.createSession(
        userNickname: 'Anna',
        difficulty: Difficulty.high,
      );

      final generated = service.openCell(session, 10, 10).session;
      final protectedCells = [
        generated.minefield.cellAt(10, 10),
        ...generated.minefield.neighborsOf(10, 10),
      ];

      expect(protectedCells, everyElement((Cell cell) => !cell.hasMine));
    });

    test('calculates adjacent mine counts for every generated cell', () {
      final service = GameService(random: Random(1));
      final session = service.createSession(
        userNickname: 'Anna',
        difficulty: Difficulty.medium,
      );

      final generated = service.openCell(session, 5, 5).session;

      for (final cell in generated.minefield.allCells) {
        final expected = generated.minefield
            .neighborsOf(cell.row, cell.column)
            .where((neighbor) => neighbor.hasMine)
            .length;
        expect(
          cell.adjacentMines,
          expected,
          reason: 'cell ${cell.row}:${cell.column}',
        );
      }
    });

    test('keeps first click safe and generates mines afterwards', () {
      final service = GameService(random: Random(1));
      final session = service.createSession(
        userNickname: 'Anna',
        difficulty: Difficulty.low,
      );

      final result = service.openCell(session, 4, 4).session;

      expect(result.status, isNot(GameStatus.lost));
      expect(result.minefield.isGenerated, isTrue);
      expect(result.minefield.cellAt(4, 4).hasMine, isFalse);
      expect(
        result.minefield.allCells.where((cell) => cell.hasMine).length,
        Difficulty.low.mineCount,
      );
    });

    test('allows flags only after the first open cell', () {
      final service = GameService(random: Random(1));
      var session = service.createSession(
        userNickname: 'Anna',
        difficulty: Difficulty.low,
      );

      session = service.toggleFlag(session, 0, 0);
      expect(session.flaggedCells, 0);

      session = service.openCell(session, 1, 1).session;
      session = service.setActionMode(session, ActionMode.flag);
      final closedCell = session.minefield.allCells.firstWhere(
        (cell) => !cell.isOpen && !cell.hasMine,
      );
      session = service.toggleFlag(session, closedCell.row, closedCell.column);

      expect(session.flaggedCells, 1);
      expect(session.actionMode, ActionMode.flag);
    });

    test('does not open flagged cells or flag opened cells', () {
      final service = GameService(random: Random(1));
      var session = service.createSession(
        userNickname: 'Anna',
        difficulty: Difficulty.low,
      );
      session = service.openCell(session, 1, 1).session;
      final closedCell = session.minefield.allCells.firstWhere(
        (cell) => !cell.isOpen && !cell.hasMine,
      );

      session = service.toggleFlag(session, closedCell.row, closedCell.column);
      final afterOpeningFlag = service
          .openCell(session, closedCell.row, closedCell.column)
          .session;

      expect(
        afterOpeningFlag.minefield
            .cellAt(closedCell.row, closedCell.column)
            .isOpen,
        isFalse,
      );
      expect(afterOpeningFlag.flaggedCells, 1);

      final openCell = afterOpeningFlag.minefield.allCells.firstWhere(
        (cell) => cell.isOpen && !cell.hasMine,
      );
      final afterFlaggingOpen = service.toggleFlag(
        afterOpeningFlag,
        openCell.row,
        openCell.column,
      );

      expect(afterFlaggingOpen.flaggedCells, 1);
      expect(
        afterFlaggingOpen.minefield
            .cellAt(openCell.row, openCell.column)
            .isFlagged,
        isFalse,
      );
    });

    test('ignores touches outside the minefield', () {
      final service = GameService(random: Random(1));
      final session = service.createSession(
        userNickname: 'Anna',
        difficulty: Difficulty.low,
      );

      final afterOpen = service.openCell(session, -1, 0).session;
      final afterFlag = service.toggleFlag(session, 0, Difficulty.low.columns);

      expect(afterOpen, same(session));
      expect(afterFlag, same(session));
    });

    test('automatically opens connected empty area without opening mines', () {
      final service = GameService(random: Random(1));
      final session = _sessionWithSingleMine();

      final result = service.openCell(session, 0, 0).session;

      expect(result.minefield.cellAt(2, 2).isOpen, isFalse);
      expect(result.minefield.allCells.where((cell) => cell.isOpen).length, 8);
      expect(result.status, GameStatus.won);
    });

    test('records loss when a mine is opened', () {
      final service = GameService(random: Random(1));
      var session = service.createSession(
        userNickname: 'Anna',
        difficulty: Difficulty.low,
      );
      session = service.openCell(session, 0, 0).session;
      final mine = session.minefield.allCells.firstWhere(
        (cell) => cell.hasMine,
      );

      final result = service.openCell(session, mine.row, mine.column).session;

      expect(result.status, GameStatus.lost);
    });

    test('records victory when all safe cells are open', () {
      final service = GameService(random: Random(1));
      var session = service.createSession(
        userNickname: 'Anna',
        difficulty: Difficulty.low,
      );
      session = service.openCell(session, 0, 0).session;

      for (final cell in session.minefield.allCells.toList()) {
        if (!cell.hasMine && !cell.isOpen) {
          session = service.openCell(session, cell.row, cell.column).session;
        }
      }

      expect(session.status, GameStatus.won);
    });

    test('does not change finished sessions', () {
      final service = GameService(random: Random(1));
      var session = service.createSession(
        userNickname: 'Anna',
        difficulty: Difficulty.low,
      );
      session = service.openCell(session, 0, 0).session;
      final mine = session.minefield.allCells.firstWhere(
        (cell) => cell.hasMine,
      );
      final lost = service.openCell(session, mine.row, mine.column).session;

      expect(service.openCell(lost, 1, 1).session, same(lost));
      expect(service.toggleFlag(lost, 1, 1), same(lost));
    });
  });

  group('Performance requirements', () {
    test('generates a 30x30 minefield within the response limit', () {
      final service = GameService(random: Random(1));
      final session = service.createSession(
        userNickname: 'Anna',
        difficulty: Difficulty.high,
      );

      final elapsed = _measure(() {
        final result = service.openCell(session, 15, 15).session;
        expect(result.minefield.isGenerated, isTrue);
        expect(result.minefield.rows, 30);
        expect(result.minefield.columns, 30);
      });

      expect(
        elapsed,
        lessThanOrEqualTo(const Duration(milliseconds: 100)),
        reason: 'ТЗ требует генерацию/отклик для поля 30x30 не дольше 100 мс.',
      );
    });

    test('handles a tap on an already generated 30x30 field within 100 ms', () {
      final service = GameService(random: Random(1));
      var session = service.createSession(
        userNickname: 'Anna',
        difficulty: Difficulty.high,
      );
      session = service.openCell(session, 15, 15).session;
      final closedSafeCell = session.minefield.allCells.firstWhere(
        (cell) => !cell.isOpen && !cell.hasMine,
      );

      final elapsed = _measure(() {
        final result = service
            .openCell(session, closedSafeCell.row, closedSafeCell.column)
            .session;
        expect(result.openedSafeCells, greaterThan(session.openedSafeCells));
      });

      expect(
        elapsed,
        lessThanOrEqualTo(const Duration(milliseconds: 100)),
        reason:
            'ТЗ требует отклик интерфейса на касание клетки не дольше 100 мс.',
      );
    });
  });

  test('score and statistics follow the project rules', () {
    final service = GameService(random: Random(1));
    var session = service.createSession(
      userNickname: 'Anna',
      difficulty: Difficulty.low,
    );
    expect(session.score, 100);
    session = service.openCell(session, 0, 0).session;
    session = service.updateDuration(session, 5);

    final won = GameSession.fromJson({
      ...session.toJson(),
      'status': GameStatus.won.name,
    });
    final statistics = Statistics.empty(
      'Anna',
      Difficulty.low.id,
    ).recordWin(won);

    expect(won.score, greaterThanOrEqualTo(0));
    expect(won.score, greaterThan(100));
    expect(statistics.gamesPlayed, 1);
    expect(statistics.wins, 1);
    expect(statistics.bestTimeSeconds, 5);
  });

  test('statistics keep best time and score across wins and losses', () {
    final service = GameService(random: Random(1));
    final baseSession = service.createSession(
      userNickname: 'Anna',
      difficulty: Difficulty.low,
    );
    final slowWin = GameSession.fromJson({
      ...baseSession.toJson(),
      'status': GameStatus.won.name,
      'durationSeconds': 20,
    });
    final fastWin = GameSession.fromJson({
      ...baseSession.toJson(),
      'status': GameStatus.won.name,
      'durationSeconds': 5,
    });

    final statistics = Statistics.empty(
      'Anna',
      Difficulty.low.id,
    ).recordWin(slowWin).recordLoss().recordWin(fastWin);

    expect(statistics.gamesPlayed, 3);
    expect(statistics.wins, 2);
    expect(statistics.losses, 1);
    expect(statistics.bestTimeSeconds, 5);
    expect(statistics.bestScore, greaterThanOrEqualTo(fastWin.score));
    expect(statistics.winRate, closeTo(100 * 2 / 3, 0.001));
  });

  test('save state serialization preserves the current game session', () {
    final service = GameService(random: Random(1));
    var session = service.createSession(
      userNickname: 'Anna',
      difficulty: Difficulty.low,
    );
    session = service.openCell(session, 0, 0).session;
    session = service.setActionMode(session, ActionMode.flag);
    final closedCell = session.minefield.allCells.firstWhere(
      (cell) => !cell.isOpen && !cell.hasMine,
    );
    session = service.toggleFlag(session, closedCell.row, closedCell.column);
    final state = SaveState(
      userNickname: session.userNickname,
      session: session,
      savedAt: DateTime(2025),
    );

    final restored = SaveState.fromJson(state.toJson());

    expect(restored.userNickname, 'Anna');
    expect(restored.session.difficulty.id, Difficulty.low.id);
    expect(restored.session.minefield.isGenerated, isTrue);
    expect(restored.session.openedSafeCells, session.openedSafeCells);
    expect(restored.session.flaggedCells, 1);
    expect(restored.session.actionMode, ActionMode.flag);
    expect(restored.savedAt, DateTime(2025));
  });
}

GameSession _sessionWithSingleMine() {
  const difficulty = Difficulty(
    id: 'test',
    title: 'Тестовая',
    rows: 3,
    columns: 3,
    mineCount: 1,
    timeLimitMinutes: 1,
  );
  final minefield = _minefieldWithMines(difficulty, const {'2:2'});
  return GameSession(
    id: 'test-session',
    userNickname: 'Anna',
    difficulty: difficulty,
    minefield: minefield,
    startedAt: DateTime(2025),
    durationSeconds: 0,
    status: GameStatus.active,
    actionMode: ActionMode.open,
  );
}

Duration _measure(void Function() action) {
  final stopwatch = Stopwatch()..start();
  action();
  stopwatch.stop();
  return stopwatch.elapsed;
}

Minefield _minefieldWithMines(Difficulty difficulty, Set<String> mines) {
  final cells = [
    for (var row = 0; row < difficulty.rows; row++)
      [
        for (var column = 0; column < difficulty.columns; column++)
          Cell(
            row: row,
            column: column,
            hasMine: mines.contains('$row:$column'),
          ),
      ],
  ];
  final minefield = Minefield(
    rows: difficulty.rows,
    columns: difficulty.columns,
    cells: cells,
    isGenerated: true,
  );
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
