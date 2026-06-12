import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'controllers/app_controller.dart';
import 'models/enums.dart';
import 'services/game_service.dart';
import 'services/hive_storage_service.dart';
import 'services/music_service.dart';
import 'services/preferences_service.dart';
import 'ui/screens/login_screen.dart';
import 'ui/screens/main_screen.dart';
import 'ui/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  runApp(
    MyApp(
      controller: AppController(
        storageService: HiveStorageService(),
        preferencesService: PreferencesService(),
        gameService: GameService(),
      ),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key, required this.controller});

  final AppController controller;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  late final Future<void> _initialize;
  final _musicService = MusicService.instance;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initialize = widget.controller.initialize();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _musicService.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      widget.controller.saveOnLifecyclePause();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        _musicService.setEnabled(
          widget.controller.currentUser != null &&
              (widget.controller.settings?.musicEnabled ?? false),
        );
        return MaterialApp(
          title: 'Сапер',
          theme: AppTheme.byType(
            widget.controller.settings?.themeType ?? AppThemeType.light,
          ),
          home: FutureBuilder<void>(
            future: _initialize,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }
              if (widget.controller.currentUser == null) {
                return LoginScreen(controller: widget.controller);
              }
              return MainScreen(controller: widget.controller);
            },
          ),
        );
      },
    );
  }
}
