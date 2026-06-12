import 'package:flutter/material.dart';

import '../../controllers/app_controller.dart';
import '../../models/enums.dart';
import '../../models/platform.dart' as display;
import '../widgets/app_surface.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final settings = controller.settings;
    if (settings == null) {
      return const SizedBox.shrink();
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Настройки')),
      body: AppBackground(
        child: CenteredContent(
          maxWidth: 720,
          padding: const EdgeInsets.all(16),
          child: ListView(
            children: [
              AppPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<AppThemeType>(
                      initialValue: settings.themeType,
                      decoration: const InputDecoration(labelText: 'Тема'),
                      items: const [
                        DropdownMenuItem(
                          value: AppThemeType.light,
                          child: Text('Светлая'),
                        ),
                        DropdownMenuItem(
                          value: AppThemeType.dark,
                          child: Text('Темная'),
                        ),
                        DropdownMenuItem(
                          value: AppThemeType.purple,
                          child: Text('Фиолетовая'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          controller.saveSettings(
                            settings.copyWith(themeType: value),
                          );
                        }
                      },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Музыкальные эффекты'),
                      value: settings.musicEnabled,
                      onChanged: (value) => controller.saveSettings(
                        settings.copyWith(musicEnabled: value),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              AppPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Профиль отображения',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SegmentedButton<String>(
                      showSelectedIcon: false,
                      segments: [
                        for (final platform in display.Platform.standard)
                          ButtonSegment(
                            value: platform.id,
                            icon: Icon(_iconFor(platform.id)),
                            tooltip: platform.title,
                          ),
                      ],
                      selected: {settings.platform.id},
                      onSelectionChanged: (value) => controller.saveSettings(
                        settings.copyWith(
                          platform: display.Platform.byId(value.first),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: () => _confirmLogout(context),
                icon: const Icon(Icons.logout),
                label: const Text('Выйти из аккаунта'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconFor(String platformId) {
    return switch (platformId) {
      'tablet' => Icons.tablet_mac,
      'computer' => Icons.desktop_windows,
      _ => Icons.phone_android,
    };
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Выйти из аккаунта?'),
        content: const Text(
          'Незавершенная последняя игра будет удалена. Настройки и рекорды сохранятся.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Выйти'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await controller.logoutConfirmed();
    }
  }
}
