import 'game_session.dart';

class GameMoveResult {
  const GameMoveResult({
    required this.session,
    this.openedCells = 0,
    this.message,
  });

  final GameSession session;
  final int openedCells;
  final String? message;
}
