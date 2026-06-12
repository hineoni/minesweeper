import 'package:flutter/material.dart';

import '../../controllers/app_controller.dart';
import 'game_start_screen.dart';
import 'records_screen.dart';
import 'rules_screen.dart';
import 'settings_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      GameStartScreen(controller: widget.controller),
      const RulesScreen(),
      RecordsScreen(controller: widget.controller),
      SettingsScreen(controller: widget.controller),
    ];

    return Scaffold(
      body: screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.grid_on), label: 'Игра'),
          NavigationDestination(icon: Icon(Icons.menu_book), label: 'Правила'),
          NavigationDestination(
            icon: Icon(Icons.emoji_events),
            label: 'Рекорды',
          ),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Настройки'),
        ],
      ),
    );
  }
}
