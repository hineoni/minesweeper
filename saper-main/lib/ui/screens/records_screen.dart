import 'package:flutter/material.dart';

import '../../controllers/app_controller.dart';
import '../../models/difficulty.dart';
import '../widgets/app_surface.dart';

class RecordsScreen extends StatefulWidget {
  const RecordsScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<RecordsScreen> createState() => _RecordsScreenState();
}

class _RecordsScreenState extends State<RecordsScreen> {
  String _difficultyId = Difficulty.low.id;

  @override
  Widget build(BuildContext context) {
    final filtered = widget.controller.statistics
        .where((item) => item.difficultyId == _difficultyId)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Рекорды')),
      body: AppBackground(
        child: CenteredContent(
          maxWidth: 760,
          padding: const EdgeInsets.all(16),
          child: ListView(
            children: [
              AppPanel(
                child: DropdownButtonFormField<String>(
                  initialValue: _difficultyId,
                  decoration: const InputDecoration(labelText: 'Сложность'),
                  items: [
                    for (final difficulty in Difficulty.standard)
                      DropdownMenuItem(
                        value: difficulty.id,
                        child: Text(difficulty.title),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _difficultyId = value);
                    }
                  },
                ),
              ),
              const SizedBox(height: 14),
              for (final item in filtered)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      children: [
                        _RecordRow(
                          label: 'Лучшее время',
                          value: item.bestTimeSeconds?.toString() ?? '-',
                        ),
                        _RecordRow(
                          label: 'Лучший счет',
                          value: '${item.bestScore}',
                        ),
                        _RecordRow(label: 'Игр', value: '${item.gamesPlayed}'),
                        _RecordRow(label: 'Побед', value: '${item.wins}'),
                        _RecordRow(label: 'Поражений', value: '${item.losses}'),
                        _RecordRow(
                          label: 'Процент побед',
                          value: '${item.winRate.toStringAsFixed(1)}%',
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecordRow extends StatelessWidget {
  const _RecordRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 18),
          Text(
            value,
            textAlign: TextAlign.right,
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}
