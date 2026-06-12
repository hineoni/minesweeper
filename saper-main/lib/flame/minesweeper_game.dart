import 'package:flame/game.dart';

import '../models/game_session.dart';
import 'board_component.dart';
import 'board_palette.dart';

class MinesweeperGame extends FlameGame {
  MinesweeperGame({
    required this.session,
    required this.cellSize,
    required this.onCellTap,
    required this.palette,
  });

  GameSession session;
  double cellSize;
  BoardPalette palette;
  final void Function(int row, int column) onCellTap;
  BoardComponent? _board;

  @override
  Future<void> onLoad() async {
    _board = BoardComponent(
      session: session,
      cellSize: cellSize,
      onCellTap: onCellTap,
      palette: palette,
    );
    await add(_board!);
  }

  void updateBoard(
    GameSession nextSession,
    double nextCellSize,
    BoardPalette nextPalette,
  ) {
    session = nextSession;
    cellSize = nextCellSize;
    palette = nextPalette;
    final board = _board;
    if (board == null) {
      _board = BoardComponent(
        session: session,
        cellSize: cellSize,
        onCellTap: onCellTap,
        palette: palette,
      );
      add(_board!);
      return;
    }
    board.updateBoard(session, cellSize, palette);
  }
}
