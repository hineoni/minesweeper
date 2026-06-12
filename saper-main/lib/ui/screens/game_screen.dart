import 'dart:async';
import 'dart:math' as math;

import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../../controllers/app_controller.dart';
import '../../flame/board_palette.dart';
import '../../flame/minesweeper_game.dart';
import '../../models/enums.dart';
import '../../services/music_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_surface.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  Timer? _timer;
  GameStatus? _lastDialogStatus;
  MinesweeperGame? _game;
  String? _gameKey;
  String? _renderedBoardVersion;
  final _horizontalController = ScrollController();
  final _verticalController = ScrollController();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => widget.controller.tickDuration(),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _horizontalController.dispose();
    _verticalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.controller.activeSession;
    final settings = widget.controller.settings;
    if (session == null || settings == null) {
      return const SizedBox.shrink();
    }

    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _showFinishDialog(session.status),
    );

    final theme = Theme.of(context);
    final tokens = theme.extension<AppThemeTokens>()!;
    final palette = BoardPalette(
      closedStartColor: tokens.closedCellStart,
      closedEndColor: tokens.closedCellEnd,
      openColor: tokens.openCellColor,
      borderColor: tokens.gridLineColor,
      textColor: theme.colorScheme.onSurface,
      flagColor: tokens.flagColor,
      mineColor: tokens.mineColor,
    );
    const scrollTrackSize = 18.0;
    const controlsHeight = 136.0;
    const minCellSize = 16.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Игра'),
        actions: [
          IconButton(
            tooltip: 'Новая игра',
            onPressed: _confirmNewGame,
            icon: const Icon(Icons.add_box_outlined),
          ),
        ],
      ),
      body: AppBackground(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final horizontalPadding = constraints.maxWidth >= 900 ? 24.0 : 12.0;
            final boardOuterPadding = constraints.maxWidth >= 900 ? 28.0 : 16.0;
            final availableScreenHeight = math.max(
              minCellSize * session.difficulty.rows + scrollTrackSize,
              constraints.maxHeight - controlsHeight,
            );
            final viewportHeight = math.min(
              settings.platform.boardViewportHeight,
              availableScreenHeight,
            );
            final availableBoardWidth = math.min(
              settings.platform.maxBoardExtent,
              constraints.maxWidth -
                  (horizontalPadding * 2) -
                  boardOuterPadding,
            );
            final availableBoardHeight = viewportHeight - scrollTrackSize;
            final preferredCellSize = settings.platform.cellSizeFor(
              session.difficulty,
            );
            final fitCellSize = math.min(
              availableBoardWidth / session.difficulty.columns,
              availableBoardHeight / session.difficulty.rows,
            );
            final cellSize = math.max(
              minCellSize,
              math.min(preferredCellSize, fitCellSize),
            );
            final width = session.minefield.columns * cellSize;
            final height = session.minefield.rows * cellSize;
            final nextGameKey = '${session.id}-${settings.platform.id}';
            final boardVersion =
                '${session.id}-${settings.platform.id}-${cellSize.toStringAsFixed(3)}-${palette.key}-${session.minefield.isGenerated}-${session.openedSafeCells}-${session.flaggedCells}-${session.status}';
            if (_game == null || _gameKey != nextGameKey) {
              _gameKey = nextGameKey;
              _renderedBoardVersion = boardVersion;
              _game = MinesweeperGame(
                session: session,
                cellSize: cellSize,
                onCellTap: _handleCellTap,
                palette: palette,
              );
            } else if (_renderedBoardVersion != boardVersion) {
              _renderedBoardVersion = boardVersion;
              _game!.updateBoard(session, cellSize, palette);
            }

            return ListView(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                8,
                horizontalPadding,
                18,
              ),
              children: [
                CenteredContent(
                  maxWidth: 1120,
                  padding: EdgeInsets.zero,
                  child: AppPanel(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            _InfoChip(label: 'Счет', value: '${session.score}'),
                            _InfoChip(
                              label: 'Время',
                              value: '${session.durationSeconds} c',
                            ),
                            _InfoChip(
                              label: 'Сложность',
                              value: session.difficulty.title,
                            ),
                            _InfoChip(
                              label: 'Открыто',
                              value: '${session.openedSafeCells}',
                            ),
                            _InfoChip(
                              label: 'Флаги',
                              value: '${session.flaggedCells}',
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SegmentedButton<ActionMode>(
                          segments: [
                            const ButtonSegment(
                              value: ActionMode.open,
                              label: Text('Открыть'),
                              icon: Icon(Icons.touch_app),
                            ),
                            ButtonSegment(
                              value: ActionMode.flag,
                              label: const Text('Флаг'),
                              icon: const Icon(Icons.flag),
                              enabled: session.minefield.isGenerated,
                            ),
                          ],
                          selected: {session.actionMode},
                          onSelectionChanged: (value) =>
                              widget.controller.setActionMode(value.first),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                CenteredContent(
                  maxWidth: settings.platform.maxBoardExtent + 96,
                  padding: EdgeInsets.zero,
                  child: AppPanel(
                    padding: EdgeInsets.all(boardOuterPadding / 2),
                    child: SizedBox(
                      height: viewportHeight,
                      child: Column(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(16),
                                    child: ColoredBox(
                                      color: theme.colorScheme.surface
                                          .withValues(alpha: 0.5),
                                      child: LayoutBuilder(
                                        builder: (context, boardConstraints) {
                                          return SingleChildScrollView(
                                            controller: _verticalController,
                                            child: SingleChildScrollView(
                                              controller: _horizontalController,
                                              scrollDirection: Axis.horizontal,
                                              child: SizedBox(
                                                width: math.max(
                                                  width,
                                                  boardConstraints.maxWidth,
                                                ),
                                                height: math.max(
                                                  height,
                                                  boardConstraints.maxHeight,
                                                ),
                                                child: Center(
                                                  child: SizedBox(
                                                    width: width,
                                                    height: height,
                                                    child: GameWidget(
                                                      game: _game!,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: scrollTrackSize,
                                  child: Scrollbar(
                                    controller: _verticalController,
                                    thumbVisibility: true,
                                    interactive: true,
                                    child: const SizedBox.expand(),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: scrollTrackSize,
                            child: Row(
                              children: [
                                Expanded(
                                  child: Scrollbar(
                                    controller: _horizontalController,
                                    thumbVisibility: true,
                                    interactive: true,
                                    child: const SizedBox.expand(),
                                  ),
                                ),
                                const SizedBox(width: scrollTrackSize),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    'Профиль: ${settings.platform.title}',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _showFinishDialog(GameStatus status) async {
    if (_lastDialogStatus == status ||
        (status != GameStatus.won && status != GameStatus.lost)) {
      return;
    }
    _lastDialogStatus = status;
    if (status == GameStatus.lost) {
      MusicService.instance.playLoss();
    } else {
      MusicService.instance.playWin();
    }
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(status == GameStatus.won ? 'Победа' : 'Поражение'),
        content: Text(
          status == GameStatus.won
              ? 'Вы открыли все безопасные клетки. Счет: ${widget.controller.activeSession?.score ?? 0}.'
              : 'Вы открыли мину. Счет: ${widget.controller.activeSession?.score ?? 0}.',
        ),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await widget.controller.discardActiveSession();
            },
            child: const Text('Начать новую игру'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmNewGame() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Начать новую игру?'),
        content: const Text(
          'Вы точно хотите начать новую игру без сохранения результата?',
        ),
        actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.secondary,
                  ),
                  child: const Text('Отмена'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Начать'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await widget.controller.discardActiveSession();
    }
  }

  void _handleCellTap(int row, int column) {
    final session = widget.controller.activeSession;
    if (session == null || session.isFinished) {
      return;
    }
    if (session.actionMode == ActionMode.flag) {
      widget.controller.toggleFlag(row, column);
    } else {
      final cell = session.minefield.cellAt(row, column);
      if (!cell.isOpen && !cell.isFlagged && !cell.hasMine) {
        MusicService.instance.playOpenCell();
      }
      widget.controller.openCell(row, column);
    }
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: const Icon(Icons.hexagon_outlined, size: 16),
      label: Text('$label: $value'),
    );
  }
}
