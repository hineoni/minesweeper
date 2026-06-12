import 'package:flutter/material.dart';

import '../widgets/app_surface.dart';

class RulesScreen extends StatelessWidget {
  const RulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const rules = [
      'Цель игры: открыть все клетки без мин.',
      'Число на клетке показывает количество мин рядом.',
      'Флажки помогают отметить предполагаемые мины.',
      'Поражение наступает при открытии клетки с миной.',
      'Победа наступает после открытия всех безопасных клеток.',
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Правила')),
      body: AppBackground(
        child: CenteredContent(
          maxWidth: 760,
          padding: const EdgeInsets.all(16),
          child: AppPanel(
            child: ListView.separated(
              shrinkWrap: true,
              itemBuilder: (context, index) => ListTile(
                leading: CircleAvatar(child: Text('${index + 1}')),
                title: Text(rules[index]),
              ),
              separatorBuilder: (context, index) => const Divider(),
              itemCount: rules.length,
            ),
          ),
        ),
      ),
    );
  }
}
