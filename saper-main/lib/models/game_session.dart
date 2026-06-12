import 'difficulty.dart';
import 'enums.dart';
import 'minefield.dart';

class GameSession {
  const GameSession({
    required this.id,
    required this.userNickname,
    required this.difficulty,
    required this.minefield,
    required this.startedAt,
    required this.durationSeconds,
    required this.status,
    required this.actionMode,
  });

  factory GameSession.newGame({
    required String userNickname,
    required Difficulty difficulty,
  }) {
    return GameSession(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      userNickname: userNickname,
      difficulty: difficulty,
      minefield: Minefield.empty(difficulty),
      startedAt: DateTime.now(),
      durationSeconds: 0,
      status: GameStatus.notStarted,
      actionMode: ActionMode.open,
    );
  }

  factory GameSession.fromJson(Map<String, dynamic> json) {
    return GameSession(
      id: json['id'] as String,
      userNickname: json['userNickname'] as String,
      difficulty: Difficulty.fromJson(
        Map<String, dynamic>.from(json['difficulty'] as Map),
      ),
      minefield: Minefield.fromJson(
        Map<String, dynamic>.from(json['minefield'] as Map),
      ),
      startedAt: DateTime.parse(json['startedAt'] as String),
      durationSeconds: json['durationSeconds'] as int,
      status: GameStatus.values.byName(json['status'] as String),
      actionMode: ActionMode.values.byName(json['actionMode'] as String),
    );
  }

  final String id;
  final String userNickname;
  final Difficulty difficulty;
  final Minefield minefield;
  final DateTime startedAt;
  final int durationSeconds;
  final GameStatus status;
  final ActionMode actionMode;

  int get openedSafeCells {
    return minefield.allCells
        .where((cell) => cell.isOpen && !cell.hasMine)
        .length;
  }

  int get flaggedCells {
    return minefield.allCells.where((cell) => cell.isFlagged).length;
  }

  int get correctlyFlaggedMines {
    return minefield.allCells
        .where((cell) => cell.isFlagged && cell.hasMine)
        .length;
  }

  int get wrongFlags {
    return minefield.allCells
        .where((cell) => cell.isFlagged && !cell.hasMine)
        .length;
  }

  int get score {
    const initialScore = 100;
    final timePenalty = durationSeconds ~/ 5;
    final value =
        initialScore +
        openedSafeCells * 10 +
        correctlyFlaggedMines * 5 -
        wrongFlags * 3 -
        timePenalty;
    return value < 0 ? 0 : value;
  }

  bool get isFinished => status == GameStatus.won || status == GameStatus.lost;

  GameSession copyWith({
    Minefield? minefield,
    int? durationSeconds,
    GameStatus? status,
    ActionMode? actionMode,
  }) {
    return GameSession(
      id: id,
      userNickname: userNickname,
      difficulty: difficulty,
      minefield: minefield ?? this.minefield,
      startedAt: startedAt,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      status: status ?? this.status,
      actionMode: actionMode ?? this.actionMode,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userNickname': userNickname,
      'difficulty': difficulty.toJson(),
      'minefield': minefield.toJson(),
      'startedAt': startedAt.toIso8601String(),
      'durationSeconds': durationSeconds,
      'status': status.name,
      'actionMode': actionMode.name,
    };
  }
}
