import 'package:flutter/material.dart';

import '../../controllers/app_controller.dart';
import '../../models/difficulty.dart';
import '../widgets/app_surface.dart';
import 'game_screen.dart';

class GameStartScreen extends StatefulWidget {
  const GameStartScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<GameStartScreen> createState() => _GameStartScreenState();
}

class _GameStartScreenState extends State<GameStartScreen> {
  Difficulty _difficulty = Difficulty.low;

  @override
  Widget build(BuildContext context) {
    final session = widget.controller.activeSession;
    if (session != null) {
      return GameScreen(controller: widget.controller);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Игра')),
      body: AppBackground(
        child: CenteredContent(
          maxWidth: 460,
          child: AppPanel(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  Icons.grid_4x4,
                  size: 44,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 18),
                DropdownButtonFormField<Difficulty>(
                  initialValue: _difficulty,
                  alignment: Alignment.center,
                  decoration: const InputDecoration(
                    label: Center(child: Text('Сложность')),
                  ),
                  selectedItemBuilder: (context) => [
                    for (final difficulty in Difficulty.standard)
                      Center(child: Text(difficulty.title)),
                  ],
                  items: [
                    for (final difficulty in Difficulty.standard)
                      DropdownMenuItem(
                        alignment: Alignment.center,
                        value: difficulty,
                        child: Text(difficulty.title),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _difficulty = value);
                    }
                  },
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => _startGame(context),
                  child: const Text('Начать игру'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _startGame(BuildContext context) async {
    if (widget.controller.activeSession != null) {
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
      if (!(confirmed ?? false)) {
        return;
      }
    }
    widget.controller.startGame(_difficulty);
  }
}
